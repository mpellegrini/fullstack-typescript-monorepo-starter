# Builds a single app (APP_NAME) from the monorepo. Works for any workspace that
# produces its production bundle from a "build" script, whatever bundler that script
# uses. The runtime runs `node .`, so the app's package.json must declare:
#   "build": the script that emits the production bundle
#   "main":  pointing at its built server entry (e.g. "build/index.js")
#   "files": including the build output directory (e.g. "files": ["build"]),
#            otherwise `pnpm deploy` won't copy the bundle into the runtime image
#
# Node.js is not baked into any image here: pnpm installs the runtime the root
# package.json declares in devEngines.runtime, at the exact version and checksum
# pinned in pnpm-lock.yaml, and that same binary is copied into the runtime image.

# Standalone pnpm on Debian, no Node.js. Keep the tag on the root package.json
# `devEngines.packageManager` version; if they differ, pnpm switches to the pinned version.
FROM ghcr.io/pnpm/pnpm:12.31.0@sha256:e995993dd0438c025b50b4aa23206755956c391793a3ee3ad84afe34e843a881 AS base
WORKDIR /repo
# Keep the build from phoning home: turbo sends usage telemetry by default, and CI
# runs this build in a job holding cloud credentials
ENV TURBO_TELEMETRY_DISABLED=1 \
    DO_NOT_TRACK=1

# ---- Prune the monorepo down to just this app's dependency graph ----
FROM base AS pruner
ARG APP_NAME
RUN test -n "${APP_NAME}" || { echo "APP_NAME build arg is required" >&2; exit 1; }
COPY . .
# Root-only install: brings in Node.js (devEngines.runtime) and turbo at their
# lockfile versions, which is all `turbo prune` needs. --ignore-scripts: nothing
# here needs a lifecycle script, and it skips the root `prepare` (husky) hook.
# The full source must be copied before this install, not after: if workspace
# manifests appear after it, `pnpm exec` treats node_modules as stale and
# auto-installs the entire workspace, lifecycle scripts included.
# pnpm links the runtime from the store's global virtual store, which lives in the
# cache mount and is gone once this RUN ends, so the binary is copied onto PATH while
# the mount is still attached
RUN --mount=type=cache,id=pnpm,target=/var/cache/pnpm \
    pnpm install --frozen-lockfile --store-dir /var/cache/pnpm --ignore-scripts --filter=monorepo-root && \
    cp -L node_modules/.bin/node /usr/local/bin/node
RUN pnpm exec turbo prune @apps/${APP_NAME} --docker

# ---- Install deps & build using only the pruned subset ----
FROM base AS builder
ARG APP_NAME
# Lockfile + package.json skeleton first for layer caching
COPY --link --from=pruner /repo/out/json/ .
# The install below relies on pnpm-workspace.yaml's supply-chain controls, and
# `turbo prune` re-serializes that file rather than copying it; fail closed if a
# turbo upgrade ever drops one of them
RUN for key in allowBuilds blockExoticSubdeps engineStrict minimumReleaseAge trustPolicy; do \
      grep -q "^${key}:" pnpm-workspace.yaml || \
        { echo "pruned pnpm-workspace.yaml lost ${key}" >&2; exit 1; }; \
    done
# Copy the pnpm-installed Node.js onto PATH while the store's cache mount is attached
# (see the pruner stage): pnpm commands that check `engines` (e.g. `pnpm deploy`)
# read the version of whichever `node` PATH resolves
RUN --mount=type=cache,id=pnpm,target=/var/cache/pnpm \
    pnpm install --frozen-lockfile --store-dir /var/cache/pnpm && \
    cp -L node_modules/.bin/node /usr/local/bin/node
# Now the actual source
COPY --link --from=pruner /repo/out/full/ .
# `pnpm run` exits 0 when the script is absent, so assert the app declares `build`
# up front rather than letting a missing bundle surface as a cryptic later failure
RUN pnpm --filter=@apps/${APP_NAME} exec node -e "const p = require('./package.json'); \
    if (!p.scripts || !p.scripts.build) throw new Error(p.name + ' needs a \"build\" script that emits its production bundle')"
RUN pnpm exec turbo run codegen --filter=@apps/${APP_NAME}^...
RUN pnpm --filter=@apps/${APP_NAME} run build
RUN pnpm --filter=@apps/${APP_NAME} deploy --prod out
# Fail the build if the deployed package can't be started with `node .` in the runtime
# stage: `main` must be declared and the file it points at must have been packed
RUN node -e "const p = require('/repo/out/package.json'); \
    if (!p.main) throw new Error('package.json needs a main field pointing at the built server entry'); \
    require('fs').accessSync('/repo/out/' + p.main)"
# Stage the pnpm-installed Node.js binary for the runtime image
RUN cp /usr/local/bin/node /repo/node && \
    /repo/node -p "'Runtime Node.js ' + process.version"
# The Node.js binary links libatomic, which distroless cc does not ship. Stage it from
# this Debian 13 builder (same release as the runtime base, so glibc matches), resolved
# through the loader cache because the multiarch directory differs per architecture.
# The release match is asserted, not assumed, so a pnpm base image moving to another
# Debian release fails here instead of shipping a mismatched libatomic
RUN grep -q '^VERSION_ID="13"' /etc/os-release || \
    { echo "builder must be Debian 13 to match the distroless runtime" >&2; exit 1; }
RUN mkdir /repo/nodejs-lib && \
    cp -L "$(ldconfig -p | awk '/libatomic\.so\.1 / { print $NF; exit }')" /repo/nodejs-lib/libatomic.so.1

# ---- Minimal runtime ----
# Distroless cc supplies glibc, libstdc++ and CA certificates for the Node.js binary
# copied in from the builder (libatomic is staged separately, see above). Pinned by
# digest for reproducibility; the tag is there so Dependabot can track it.
FROM gcr.io/distroless/cc-debian13:latest@sha256:d3060f1f46d2e4b2e11b5dfc1244df4402ec9f3e3cc2ecca5eae6bd1ee76890a AS deployer
COPY --link --from=builder /repo/node /nodejs/bin/node
COPY --link --from=builder /repo/nodejs-lib/ /nodejs/lib/
ENV LD_LIBRARY_PATH=/nodejs/lib
WORKDIR /app
ENV NODE_ENV=production
# The build emits source maps next to the bundle; without this flag Node ignores
# them and stack traces point into the bundled output
ENV NODE_OPTIONS=--enable-source-maps
# Left root-owned deliberately: the app only reads its own files, and the nonroot
# runtime user must not be able to modify them
COPY --link --from=builder /repo/out/ .
# Numeric uid:gid of distroless's `nonroot` user, so Kubernetes `runAsNonRoot` can verify it
USER 65532:65532

ARG APP_NAME=unknown
ARG VERSION=unknown
ARG VCS_REF=unknown
ARG BUILD_DATE=unknown
ENV APP_NAME=${APP_NAME} \
    VCS_REF=${VCS_REF} \
    BUILD_DATE=${BUILD_DATE} \
    VERSION=${VERSION}

EXPOSE 3000
ENV PORT=3000
# `node .` resolves the app's entry point from the `main` field of its package.json,
# so each app declares where its server entry lives instead of the Dockerfile
# assuming a fixed output path
ENTRYPOINT ["/nodejs/bin/node"]
CMD ["."]

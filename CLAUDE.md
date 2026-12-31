# CLAUDE.md

This file provides guidance for Claude Code when working in this repository.

## Project Overview

Fullstack TypeScript monorepo starter using pnpm workspaces and Turborepo.

## Tech Stack

- **Runtime:** Node.js 26 LTS (>= 26.15), declared in `devEngines.runtime` with `onFail: download`: pnpm installs it and `pnpm-lock.yaml` pins the exact version and checksum for local dev, CI and Docker
- **Package Manager:** pnpm 12 (exact version pinned in `devEngines.packageManager` with `onFail: download`; the top-level `packageManager` field is not used; CI installs it via `pnpm/setup`, Docker builds from the digest-pinned `ghcr.io/pnpm/pnpm` image). Corepack is not used
- **Monorepo:** Turborepo 2
- **Language:** TypeScript 7 (`tsc` is the native compiler from `@typescript/native`); TypeScript 6 is installed as `typescript` for tools that load the compiler API. ESM throughout
- **Backend:** Effect 4 (`@effect/platform-node`, `@effect/sql-pg`, `@effect/opentelemetry`), Hono 4
- **Frontend:** SvelteKit 3, Svelte 5, Tailwind CSS 4
- **AI:** Vercel AI SDK 7
- **Database:** Drizzle ORM 1.0 (release candidate) + PostgreSQL
- **Infrastructure:** AWS CDK 2
- **Testing:** Vitest 5 with v8 coverage
- **Build:** Vite 8
- **Lint/Format:** ESLint 10, Prettier 3

## Workspace Structure

```
apps/           # Applications
  agentic-ai-example-app     # SvelteKit + Vercel AI SDK
  effect-api-server          # Effect API server
  effect-mcp-server          # Effect MCP server
  ha-dashboard               # Home Assistant dashboard (SvelteKit)
  hono-api-server            # Hono API server
  learn-effect-platform      # Effect platform learning examples
  sveltekit-example-app      # SvelteKit example app

packages/       # Shared libraries
  api              # Effect HttpApi definitions
  api-hono         # Hono API routes
  api-impl         # API implementations with DB integration
  aws-cdk-lib      # Reusable AWS CDK constructs
  db-drizzlepg     # Drizzle ORM + PostgreSQL client and schema
  example-pkg      # Template/example package
  ui-lib-svelte    # Reusable Svelte UI components

infra/          # Infrastructure as code
  aws-cdk          # AWS infrastructure (CDK app)

toolchain/      # Shared dev configuration
  eslint           # @toolchain/eslint: ESLint 10 config (Node + Svelte profiles)
  typescript       # @toolchain/typescript: tsconfigs (Node LTS, Svelte)
  vite             # @toolchain/vite: shared Vite build config for Node server apps
  vitest           # @toolchain/vitest: shared Vitest config with coverage
```

New packages are scaffolded with `pnpm turbo gen create-package`, from the templates in `turbo/generators/templates/create-package` (kept in step with `packages/example-pkg`).

## Common Commands

```bash
pnpm codegen        # Run codegen (svelte-kit sync) across workspaces (turbo)
pnpm test           # Run all tests (turbo)
pnpm lint           # Lint all packages (turbo)
pnpm typecheck      # Type-check all packages (turbo)
pnpm format         # Format all files (prettier)
pnpm clean          # Clean build artifacts
```

To run commands for a specific workspace:

```bash
pnpm --filter @apps/sveltekit-example-app dev
pnpm --filter @apps/sveltekit-example-app codegen
```

## Turbo Task Dependencies

- There is no `build` task: packages are consumed as source, so the only generation step is `codegen` (`svelte-kit sync`), which produces each SvelteKit workspace's `.svelte-kit/**`
- `lint`, `test`, and `typecheck` depend on `codegen` (own package) and `^codegen` (upstream workspaces), so all `svelte-kit sync` output exists before they run
- `codegen` depends on upstream workspace `codegen` tasks (`^codegen`)

## Code Style

- **Prettier** is the formatter (runs via lint-staged pre-commit hook)
  - `printWidth: 100`, single quotes, no semicolons, trailing commas
  - Plugins: packagejson, svelte, tailwindcss
- **ESLint 10** with TypeScript, Svelte, import, unicorn, and perfectionist plugins
- Workspace naming: apps use `@apps/` prefix, packages use `@packages/`, infra uses `@infra/`, toolchain uses `@toolchain/`

## Git Workflow

- **Never commit directly to `main`.** All work must be done on feature branches.
- Create a descriptive branch name: `feat/short-description`, `fix/short-description`, `chore/short-description`, etc.
- When work is ready, submit a pull request to `main` for review.
- Always ensure `lint`, `typecheck`, and `test` pass before opening a PR.

## Commit Conventions

Conventional Commits enforced via commitlint. Subject must be lowercase.

Allowed types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`

Format: `type(scope): lowercase description`

Examples:
- `feat(api): add user endpoint`
- `fix(db): resolve connection pool leak`
- `chore(monorepo): update dependencies`

## Dependency Management

- **one-version** enforces consistent dependency versions across the monorepo (pin strategy)
- Only packages allowed in `allowBuilds` (`pnpm-workspace.yaml`) may run install scripts
- `minimumReleaseAge` holds back packages published less than 72 hours ago

## Key Patterns

- All packages use ESM (`"type": "module"`)
- Effect is used for functional error handling and dependency injection in API packages
- Drizzle ORM provides type-safe database access
- SvelteKit apps use Tailwind CSS 4 for styling
- Shared UI components live in `@packages/ui-lib-svelte`

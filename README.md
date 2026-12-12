# Fullstack Typescript Monorepo Starter

## Overview

| Folder    | Description                                                           |
|-----------|-----------------------------------------------------------------------|
| packages  | packages for shared code libraries                                    |
| apps      | packages for web applications                                         |
| toolchain | packages supporting the shared toolchain (eslint, vitest, typescript) |

## Prerequisites

| Folder  | Description                                                                                                                                                  |
|---------|--------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Node.js | pnpm installs the version from `devEngines.runtime` in package.json (pinned in pnpm-lock.yaml) and runs scripts with it; editors may need a matching local Node |
| PNPM    | Fast, disk space efficient package manager ([PNpm](https://pnpm.io)) <br>(install the standalone binary; see [pnpm.io/installation](https://pnpm.io/installation)) |

## Useful Monorepo Operations

### Setup

Install the dependencies for all workspaces in the monorepo

```shell
pnpm install
```

### Clean

Remove all generated `build` artifacts for all workspaces in the monorepo

```shell
pnpm run -w clean
```

### Build

Produce final generated artifacts for deployment for all relevant workspaces in the monorepo
> [!NOTE]
> Not all workspaces in the monorepo have or need `build`tasks

```shell
pnpm run -w build
```

### Test

Run unit tests for all workspaces in the monorepo

```shell
pnpm run -w test
```

### Lint

Run unit tests for all workspaces in the monorepo

```shell
pnpm run -w lint
```

### Type Check

Run TypeScript type checks for all workspaces in the monorepo

```shell
pnpm run -w typecheck
```

## Building Docker Image

```shell
docker build . -t sveltekit-example-app --build-arg="APP_NAME=sveltekit-example-app"
```

```shell
docker run --rm --name=sveltekit-example-app -p 8080:3000 sveltekit-example-app
```

## Deployable Apps

An app opts into the CI/CD container pipeline (build → scan → lint → publish → deploy) by shipping a
`deploy.json` in its folder root (e.g. `apps/effect-api-server/deploy.json`). Apps without one
(sandboxes, libraries, not-yet-containerized servers) are skipped. The file is the single per-app
lifecycle config, validated in CI against
[`.github/schemas/deploy.schema.json`](.github/schemas/deploy.schema.json) — point your editor at it
via the `$schema` field for autocomplete.

```json
{
  "$schema": "../../.github/schemas/deploy.schema.json",
  "container": {
    "imageName": "monorepo/effect-api-server"
  },
  "smokeTest": {
    "containerPort": 3000,
    "path": "/",
    "startupTimeoutSeconds": 30
  },
  "deploy": {
    "environments": {
      "staging": { "ecsCluster": "…", "ecsService": "…", "containerName": "…", "taskDefinition": "…" }
    }
  }
}
```

- **`container.imageName`** (required) — the ECR repository the app's image is published to.
- **`smokeTest`** (optional) — opts into the docker-lint HTTP smoke test: the built amd64 image is
  booted and must answer HTTP on `path` (default `/`) at `containerPort` (default `3000`) within
  `startupTimeoutSeconds` (default `30`); any HTTP status counts as booted. The container's env
  comes from the app's `.env.example` via `docker --env-file`, so opting in **requires** that file,
  its values must be committed-safe dummies that still let the server boot, and each line must be
  unquoted `KEY=VALUE` (docker reads values literally). No `smokeTest` section means the test is
  skipped, not failed.
- **`deploy.environments`** (optional) — per-environment ECS/Fargate targets. Only the environment
  names are consumed today (deploy-matrix summary); the nested fields are reserved for the future
  release-deploy wiring.

Container structure tests are configured separately: `apps/<slug>/container-structure-test.yaml`
wins if it exists, otherwise the repo-root `container-structure-test.yaml` default applies.

## Conventional Commits Best Practices

Commit messages must adhere to [Conventional Commits](https://www.conventionalcommits.org/) best practices. The format
proposed by this convention leads to easier to read
commit history.

Each commit message consists of a header, a body, and a footer.

### Default

<pre>
<b><a href="#types">&lt;type&gt;</a></b>(<b><a href="#scopes">&lt;optional scope&gt;</a></b>): <b><a href="#subject">&lt;subject&gt;</a></b>
<sub>empty separator line</sub>
<b><a href="#body">&lt;optional body&gt;</a></b>
<sub>empty separator line</sub>
<b><a href="#footer">&lt;optional footer&gt;</a></b>
</pre>

### Types

|          |                          |                                                                                                        |
|----------|--------------------------|--------------------------------------------------------------------------------------------------------|
| feat     | Features                 | A new feature                                                                                          |
| fix      | Bug Fixes                | A bug fix                                                                                              |
| docs     | Documentation            | Documentation only changes                                                                             |
| style    | Styles                   | Changes that do not affect the meaning of the code (white-space, formatting, missing semi-colons, etc) |
| refactor | Code refactoring         | A code change that neither fixes a bug nor adds a feature                                              |
| perf     | Performance Improvements | A code change that improves performance                                                                |
| test     | Tests                    | Adding missing tests or correcting existing tests                                                      |
| build    | Builds                   | Changes that affect the build system or external dependencies (example scopes: turborepo, pnpm)        |
| ci       | Continuous Integrations  | Changes to our CI configuration files and scripts (example scopes: gh-actions)                         |
| chore    | Chores                   | Other changes that don't modify source or test files                                                   |
| revert   | Reverts                  | Reverts a previous commit                                                                              |
|

### Scopes

The `scope` provides additional contextual information.

* Is an **optional** part of the format
* Allowed Scopes depends on the specific project
* Don't use issue identifiers as scopes

### Subject

The `subject` contains a succinct description of the change.

* Is a **mandatory** part of the format
* Use the imperative, present tense: "change" not "changed" nor "changes"
* Do not capitalize the first letter
* No dot (.) at the end

### Body

The `body` should include the motivation for the change and contrast this with previous behavior.

* Is an **optional** part of the format
* Use the imperative, present tense: "change" not "changed" nor "changes"
* This is the place to mention issue identifiers and their relations

### Footer

The `footer` should contain any information about **Breaking Changes** and is also the place to **reference Issues**
that this commit refers to.

* Is an **optional** part of the format
* **optionally** reference an issue by its id.
* **Breaking Changes** should start with the word `BREAKING CHANGES:` followed by space or two newlines. The rest of the
  commit message is then used for this.

### Examples

* ```
  feat(shopping cart): add the amazing button
  ```
* ```
  feat: remove ticket list endpoint
  
  refers to JIRA-1337
  BREAKING CHANGES: ticket endpoints no longer supports list all entities.
  ```
* ```
  fix: add missing parameter to service call
  
  The error occurred because of <reasons>.
  ```
* ```
  build(release): bump version to 1.0.0
  ```
* ```
  build: update dependencies
  ```
* ```
  refactor: implement calculation method as recursion
  ```
* ```
  style: remove empty line
  ```

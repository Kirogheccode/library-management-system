# Source notes

See [local development](../ARCHITECTURE.md#local-development) for setup and the [project overview](../README.md) for the demo.

| Directory | What it contains |
| --- | --- |
| [`client/`](client) | Next.js routes, shared components, and frontend API calls. |
| [`server/`](server) | Express routes, business logic, SQL queries, and backend tests. |
| [`database/`](database) | Docker Compose and scripts for data preparation and model training. |

## Follow a backend request

For study group creation, [the Express entry point](server/src/server.mjs) mounts the [study group router](server/src/routes/study-group.routes.mjs). Middleware checks access and validates input. The [controller](server/src/controllers/study-group.controllers.mjs) passes the request to the [service](server/src/services/study-group.services.mjs), which uses the [PostgreSQL model](server/src/models/study-group.models.mjs) to create the reservation and group inside a transaction.

## Backend tests and scenario filtering

The backend uses Vitest projects to group tests and scenario tags to select related checks.

From the repository root, enter `src/server` before running these commands.

```bash
cd src/server
npm ci
```

### Run all tests

```bash
npm test
```

### Watch mode

```bash
npm run test:watch
```

### Vitest UI (all projects)

```bash
npm run test:ui
```

### Run a feature group

Use the auth group scripts to select projects with the shared prefix, or select the registration project by name.

```bash
# Run every project under the "auth" feature group
npm run test:auth

# Run only the Registration project
npm run test:auth:register

# Watch mode / UI, scoped to the auth group or a single project
npm run test:auth:watch
npm run test:auth:ui
npm run test:auth:register:watch
npm run test:auth:register:ui
```

### Filter tests by scenario

Use the `--tags-filter` CLI option to run tests by business scenario tag, to select tests in the auth group.

```bash
# Run only tests validating Successful End-to-End Registration (Scenario 1)
npm run test:auth:tag -- "@A_R1"

# Run tests tagged with both scenarios
npm run test:auth:tag -- "@A_R1 and @A_R10"

# Equivalent, calling Vitest directly
npx vitest run --project "test_auth*" --tags-filter=@A_R1
```

### List registered tags

```bash
npx vitest run --list-tags
```

See the [Vitest configuration](server/vitest.config.mjs) for project and tag definitions and the [test plan](../docs/test/TestPlan.md) for scenario scope.

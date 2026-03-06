# Project Discovery

Before doing any analysis or making changes, you MUST discover the project structure. Do NOT assume `npm`, `src/`, or a root-level `package.json`.

## Step 1: Find package.json

Search for package.json files to understand the project layout:
```
find . -name "package.json" -not -path "*/node_modules/*" -not -path "*/dist/*" -not -path "*/build/*" | head -20
```

This reveals whether the project is:
- **Standard**: Single `package.json` at root
- **Monorepo**: Multiple `package.json` files (root + packages/apps)
- **Nested**: `package.json` in a subdirectory (e.g., `frontend/`, `client/`, `app/`)

## Step 2: Detect Package Manager

Check which lock file exists to determine the package manager:
```
ls -la package-lock.json yarn.lock pnpm-lock.yaml bun.lockb 2>/dev/null || true
```

- `package-lock.json` -> use `npm`
- `yarn.lock` -> use `yarn`
- `pnpm-lock.yaml` -> use `pnpm`
- `bun.lockb` -> use `bun`

Also check `package.json` for a `packageManager` field or `workspaces` configuration.

## Step 3: Find Source Directories

Identify where JavaScript/TypeScript source code lives:
```
find . -name "*.ts" -o -name "*.tsx" -o -name "*.js" -o -name "*.jsx" | grep -v node_modules | grep -v dist | grep -v build | grep -v .next | head -30
```

Common patterns:
- `src/` - standard Create React App, Vite, custom
- `app/` - Next.js App Router
- `pages/` - Next.js Pages Router
- `components/` - component libraries
- `lib/` - utility libraries
- `packages/*/src/` - monorepo packages
- `apps/*/src/` - monorepo apps

## Step 4: Detect Framework & Tools

Check `package.json` dependencies to understand the stack:
- React, Next.js, Remix, Gatsby, Vite, CRA
- Jest, Vitest, Mocha, Playwright, Cypress
- ESLint, Biome, Prettier
- TypeScript or JavaScript

## Step 5: Determine Commands

Read `package.json` scripts to find the correct commands:
```
cat package.json | grep -A 30 '"scripts"'
```

Map to standard operations:
- **test**: `npm test`, `yarn test`, `pnpm test`, or custom script name
- **build**: `npm run build`, `yarn build`, etc.
- **lint**: `npm run lint`, `yarn lint`, or might be `check`, `format`, etc.

If the project root has no scripts but a subdirectory does, `cd` into that directory first.

## Step 6: Check for Config File

Look for `.github/agent-config.yml` which may override auto-detected settings:
```
cat .github/agent-config.yml 2>/dev/null || true
```

If it specifies `package_manager`, `source_dirs`, `test_command`, etc., use those values instead of auto-detected ones.

## Important Rules

- ALWAYS run discovery before executing any project commands
- NEVER assume `npm` - always check the lock file first
- NEVER assume `src/` exists - find actual source directories
- For monorepos, determine which packages are relevant to the current task
- If `package.json` is not at root, `cd` to the correct directory before running commands
- Store discovery results mentally and reference them throughout the workflow

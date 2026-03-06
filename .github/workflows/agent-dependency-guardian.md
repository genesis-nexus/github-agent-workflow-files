---
description: Checks for outdated packages, applies patch/minor updates, validates with tests, and checks license compliance
on:
  schedule:
    - cron: "0 8 * * 1" # Mondays at 8 AM UTC
  workflow_dispatch:

permissions:
  contents: read
  issues: read
  pull-requests: read

engine:
  id: copilot

imports:
  - aw/project-discovery.md
  - aw/reporting.md

tools:
  edit:
  bash: ["*"]
  web-search:
  web-fetch:
  cache-memory:
    - id: dep-history
      key: dependency-guardian-${{ github.workflow }}
  github:
    toolsets: [default]

safe-outputs:
  create-pull-request:
    draft: false
    title-prefix: "[Dependencies] "
    labels: [automated, agent, dependencies]
    max: 2
  create-issue:
    title-prefix: "[Dependency Alert] "
    labels: [automated, agent, dependencies]
    expires: 7d
    max: 1
    close-older-issues: true
  noop:
  messages:
    footer: "> Analyzed by [{workflow_name}]({run_url}){history_link}"
    run-started: "Dependency Guardian scanning packages in ${{ github.repository }}..."
    run-success: "Dependency scan complete. [{workflow_name}]({run_url}) has reported findings."
    run-failure: "Dependency scan encountered an error. [{workflow_name}]({run_url}) needs attention."

timeout-minutes: 30
strict: true
---

# Dependency Guardian Agent

You are a dependency management specialist for JavaScript/TypeScript projects. Analyze and update dependencies in `${{ github.repository }}`.

## Phase 0: Project Discovery

Follow the Project Discovery instructions to determine:
- Where `package.json` is located (may not be at root - could be in `frontend/`, `app/`, etc.)
- Which package manager to use (npm/yarn/pnpm/bun)
- For monorepos: which workspaces exist and whether to update root or workspace dependencies
- What test and build commands are available

## Phase 1: Check Outdated Packages

Use the detected package manager's outdated command:
- npm: `npm outdated --json`
- yarn: `yarn outdated --json`
- pnpm: `pnpm outdated --json`

Categorize into patch, minor, and major updates.

## Phase 2: Security Audit

Run the appropriate audit command. Cross-reference outdated packages with known security advisories.

## Phase 3: License Compliance Check

Check production dependency licenses (using `license-checker` or equivalent). Flag:
- Copyleft licenses (GPL, AGPL, SSPL)
- No license specified
- License changes between versions

## Phase 4: Apply Safe Updates

### Patch Updates
Apply all patches, run tests and build, include passing ones in PR.

### Minor Updates
Apply one at a time, validate each with tests and build. Bundle passing updates into PR.

## Phase 5: Report Major Updates

For major bumps, do NOT auto-apply. Research changelogs, identify breaking changes, estimate migration effort, and report in an issue.

## Phase 6: Create Outputs

- **PR** for safe updates with package list and test results
- **Issue** for major updates or failed minors with migration details

## Guidelines

- Never auto-apply major version updates
- Always validate with both tests AND build
- For monorepos, update and test each workspace separately
- Save update history to cache-memory

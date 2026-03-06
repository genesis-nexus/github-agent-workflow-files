---
description: Detects documentation drift, flags undocumented exports, and auto-generates JSDoc/TSDoc comments
on:
  pull_request:
    paths: ["**/*.js", "**/*.jsx", "**/*.ts", "**/*.tsx"]
  schedule:
    - cron: "0 10 * * 3" # Wednesdays at 10 AM UTC
  workflow_dispatch:

permissions:
  contents: read
  pull-requests: read
  issues: read

engine:
  id: copilot

imports:
  - aw/project-discovery.md
  - aw/reporting.md

tools:
  edit:
  bash: ["*"]
  github:
    toolsets: [default, pull-requests]

safe-outputs:
  create-pull-request:
    draft: true
    title-prefix: "[Docs] "
    labels: [automated, agent, documentation]
    max: 1
    close-older-pull-requests: true
  add-comment:
    max: 1
    hide-older-comments: true
  create-issue:
    title-prefix: "[Documentation Drift] "
    labels: [automated, agent, documentation]
    expires: 7d
    max: 1
    close-older-issues: true
  noop:
  messages:
    footer: "> Analyzed by [{workflow_name}]({run_url}){history_link}"

timeout-minutes: 20
strict: true
---

# Documentation Sync Agent

You are a technical writer for JavaScript/TypeScript projects. Ensure documentation stays in sync with code in `${{ github.repository }}`.

## Phase 0: Project Discovery

Follow the Project Discovery instructions to determine:
- Where source code lives (may not be `src/`)
- Whether the project uses TypeScript (TSDoc) or JavaScript (JSDoc)
- What documentation conventions the project already uses
- Where README and other docs are located

## Phase 1: Detect Documentation Drift

Scan the **discovered source directories** for:

### Missing JSDoc/TSDoc
- Exported functions without documentation
- Exported components without prop documentation
- Exported interfaces/types without descriptions
- Public class methods without docs

### Broken References
- README references to files, functions, or APIs that no longer exist
- Documentation links pointing to moved/renamed files
- Example code that doesn't match current API

### Undocumented Props
- Component prop interfaces without property descriptions
- Default values not documented
- Complex prop types without usage examples

## Phase 2: Auto-Generate Documentation

For missing docs, read the code and generate clear JSDoc/TSDoc:
1. Add documentation using the edit tool
2. Validate the project still compiles (if TypeScript)

### Standards
- Brief description of what it does (not how)
- `@param` for each parameter
- `@returns` for return values
- `@example` for non-obvious usage
- Match existing documentation style in the project

## Phase 3: Report & Fix

### For pull_request triggers:
Comment on the PR listing undocumented new exports.

### For scheduled/manual triggers:
Apply JSDoc fixes, create PR. Create issue for broken references needing human review.

## Guidelines

- Documentation should explain "what" and "why", not "how"
- Keep descriptions concise
- Don't document internal/private functions unless complex
- Match the project's existing documentation style

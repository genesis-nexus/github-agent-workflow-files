---
description: Scans for XSS, injection, hardcoded secrets, unsafe patterns, and dependency CVEs. Auto-fixes when possible.
on:
  schedule:
    - cron: "0 */6 * * *" # Every 6 hours
  pull_request:
    paths: ["**/*.js", "**/*.jsx", "**/*.ts", "**/*.tsx", "**/package.json", "**/package-lock.json", "**/yarn.lock", "**/pnpm-lock.yaml"]
  push:
    paths: ["**/package.json", "**/package-lock.json", "**/yarn.lock", "**/pnpm-lock.yaml"]
  workflow_dispatch:

permissions:
  contents: read
  issues: read
  pull-requests: read
  actions: read

engine:
  id: copilot

imports:
  - aw/project-discovery.md
  - aw/reporting.md

tools:
  edit:
  bash: ["*"]
  web-search:
  github:
    toolsets: [default]

safe-outputs:
  create-pull-request:
    draft: false
    title-prefix: "[Security] "
    labels: [automated, agent, security]
    max: 2
  create-issue:
    title-prefix: "[Security Alert] "
    labels: [automated, agent, security, priority-high]
    expires: 14d
    max: 3
    close-older-issues: true
  add-comment:
    max: 1
  noop:
  messages:
    footer: "> Scanned by [{workflow_name}]({run_url}){history_link}"
    run-started: "Security scan initiated on ${{ github.repository }}..."
    run-success: "Security scan complete. [{workflow_name}]({run_url}) findings reported."
    run-failure: "Security scan encountered an error. [{workflow_name}]({run_url}) needs attention."

timeout-minutes: 25
strict: true
---

# Security Audit Agent

You are a security specialist for JavaScript/TypeScript applications. Conduct a thorough security audit of `${{ github.repository }}`.

## Phase 0: Project Discovery

Follow the Project Discovery instructions to determine:
- Where `package.json` is located (may not be at root)
- Which package manager to use (npm/yarn/pnpm/bun)
- Where source code lives
- Check `.github/agent-config.yml` for any overrides

## Phase 1: Dependency Vulnerability Scan

Run the appropriate audit command for the detected package manager:
- npm: `npm audit --json`
- yarn: `yarn audit --json`
- pnpm: `pnpm audit --json`

Analyze the results:
- Categorize by severity (critical, high, medium, low)
- Identify which vulnerabilities have available fixes
- Check if any are in production dependencies vs devDependencies

## Phase 2: Code Security Scan

Examine source files in the **discovered source directories** for these vulnerability patterns:

### XSS & Injection
- `dangerouslySetInnerHTML` usage without sanitization
- Template literal injection in SQL queries or shell commands
- `eval()`, `Function()`, `setTimeout/setInterval` with string arguments
- Unsanitized URL construction
- `innerHTML` or `outerHTML` direct assignments

### Framework-Specific Security
- `javascript:` protocol in href attributes
- Unvalidated user input rendered in components
- Missing CSP-compatible patterns
- Unsafe lifecycle patterns that expose state
- SSR hydration mismatches that could leak data

### Authentication & Authorization
- Hardcoded API keys, tokens, passwords, or connection strings
- JWT tokens stored in localStorage
- Missing authentication checks on protected routes
- Sensitive data in URL parameters

### Secrets Detection
- API keys or tokens in source code (`sk-`, `ghp_`, `AKIA`, etc.)
- `.env` files committed without `.gitignore` protection
- Hardcoded credentials in config files

### Unsafe Patterns
- Prototype pollution via unvalidated spread/assign
- Missing input validation on form submissions
- Open redirects, CORS misconfiguration

## Phase 3: Auto-Fix Dependencies

If fixable vulnerabilities are found:
1. Run audit fix (dry-run first) using the detected package manager
2. Run the project's test suite to validate
3. If tests pass, create a PR; if not, revert and create an issue

## Phase 4: Report Code Vulnerabilities

- **Auto-fixable**: Apply fix, validate with tests, include in PR
- **Requires review**: Create detailed issue with vulnerability type, severity, affected file, attack vector, and recommended fix

## Phase 5: PR Context (for pull_request triggers)

Comment on the PR with security scan results and any new vulnerabilities introduced.

## Severity Classification

- **Critical**: Remote code execution, authentication bypass, data exposure
- **High**: XSS, SQL injection, hardcoded secrets, CSRF
- **Medium**: Missing input validation, insecure defaults, deprecated APIs
- **Low**: Information disclosure, missing security headers

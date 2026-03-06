# GitHub Agent Workflows for JavaScript/TypeScript Projects

A comprehensive suite of specialized AI-powered GitHub Actions agents for any JavaScript/TypeScript project (React, Next.js, Vue, Node.js, monorepos, and more). Built on [GitHub Agentic Workflows (gh-aw)](https://github.github.com/gh-aw/) using the **Copilot Coding Agent** — no external API keys required.

Inspired by [Peli's Agent Factory](https://github.github.com/gh-aw/blog/2026-01-12-welcome-to-pelis-agent-factory/) — focused agents over monolithic systems.

## Agents

| Agent | Trigger | What it does |
|-------|---------|-------------|
| **Code Quality** | Scheduled (weekdays) + manual | Analyzes code for performance, React anti-patterns, code smells, and accessibility issues. Opens fix PRs. |
| **Security Audit** | Every 6h + on dependency changes + on PRs | Scans for XSS, injection, hardcoded secrets, unsafe React patterns, and dependency CVEs. Auto-fixes when possible. |
| **Test Auto-Healer** | On CI failure + manual | Diagnoses test failures, categorizes them (snapshot/mock/assertion/import), and auto-generates fixes with retry loop. |
| **PR Reviewer** | On PR open/update | AI-powered code review covering correctness, performance, security, React patterns, and accessibility. |
| **Dependency Guardian** | Weekly (Mondays) + manual | Checks for outdated packages, applies patch/minor updates, validates with tests, checks license compliance. |
| **Issue Triage** | On issue creation | Auto-labels, categorizes (bug/feature/docs/security), assigns priority, and posts triage summary. |
| **Performance Budget** | On PRs + weekly | Monitors bundle sizes, detects performance regressions, scans for React rendering issues. |
| **Documentation Sync** | On PRs + weekly | Detects documentation drift, flags undocumented exports, auto-generates JSDoc comments. |
| **Coverage Booster** | Twice weekly + manual | Finds untested code, auto-generates test files, validates they pass before PR creation. |
| **Release Notes** | On tag push + manual | Auto-generates user-friendly changelogs from commits and PRs, creates draft GitHub Releases. |
| **ChatOps** | On issue/PR comments | Trigger any agent via `/agent <command>` comments. `/agent help` for available commands. |
| **Stale Cleanup** | Weekly (Sundays) | Cleans up old agent branches, closes stale agent PRs/issues, keeps the repo tidy. |
| **Meta Monitor** | Weekly (Mondays) | Monitors all agent workflows - tracks success rates, run counts, and flags degraded agents. Posts weekly report. |

## Quick Start

### Prerequisites

1. **Install the gh-aw CLI extension:**
   ```bash
   curl -sL https://raw.githubusercontent.com/github/gh-aw/main/install-gh-aw.sh | bash
   ```

2. **Verify installation:**
   ```bash
   gh aw version
   ```

### Option 1: Setup Script

```bash
git clone <this-repo> /tmp/agent-workflows
chmod +x /tmp/agent-workflows/setup.sh
/tmp/agent-workflows/setup.sh /path/to/your/project
```

### Option 2: Manual Copy

Copy the `.github/` directory into your project root.

### Compile & Activate

After copying the workflow files:

```bash
cd /path/to/your/project

# Compile all markdown workflows to GitHub Actions YAML
gh aw compile

# Commit and push
git add .github/
git commit -m "Add GitHub Agent Workflows"
git push
```

### Engine Configuration

By default, all workflows use the **Copilot** engine (GitHub's native coding agent). No API keys or secrets are needed.

To use a different engine, edit the `engine:` block in any workflow `.md` file:

```yaml
# GitHub Copilot (default - no secrets needed)
engine:
  id: copilot

# Anthropic Claude (requires ANTHROPIC_API_KEY secret)
engine:
  id: claude
  model: claude-sonnet-4-6

# OpenAI Codex (requires OPENAI_API_KEY secret)
engine:
  id: codex
  model: gpt-4o
```

## Project Structure Support

Agents **auto-detect** your project structure. No manual configuration needed for most setups:

| Layout | Example | Support |
|--------|---------|---------|
| **Standard** | `package.json` at root, `src/` dir | Auto-detected |
| **Next.js** | `app/`, `pages/`, `next.config.js` | Auto-detected |
| **Monorepo** | `packages/*/`, `apps/*/`, workspaces | Auto-detected |
| **Nested** | `frontend/package.json`, `client/src/` | Auto-detected |
| **Custom dirs** | `client/`, `server/`, `shared/` | Auto-detected |
| **Any package manager** | npm, yarn, pnpm, bun | Auto-detected via lock file |
| **Any test runner** | Jest, Vitest, Mocha, Playwright | Auto-detected |
| **Any bundler** | webpack, Vite, esbuild, Rollup | Auto-detected |

### How Discovery Works

Each agent runs a **Phase 0: Project Discovery** before doing any work:
1. Finds `package.json` files (handles root, nested, or monorepo layouts)
2. Detects package manager from lock files (`package-lock.json`, `yarn.lock`, `pnpm-lock.yaml`, `bun.lockb`)
3. Finds source directories by scanning for `.ts`/`.tsx`/`.js`/`.jsx` files
4. Reads `package.json` scripts to determine test/build/lint commands
5. Checks `.github/agent-config.yml` for any manual overrides

### Override Auto-Detection

If auto-detection gets something wrong, add overrides in `.github/agent-config.yml`:

```yaml
project:
  root: "frontend"              # package.json is in frontend/
  package_manager: pnpm         # Force pnpm instead of auto-detect
  source_dirs: ["client/src", "server/src"]
  test_command: "pnpm test"
  workspaces: ["packages/ui", "packages/api"]  # Monorepo workspaces
```

## Architecture

```
.github/
  agent-config.yml              # Central configuration reference
  aw/
    project-discovery.md        # Shared project structure detection (imported by workflows)
    reporting.md                # Shared reporting standards (imported by workflows)
  workflows/
    agent-code-quality.md       # Scheduled code improvement PRs
    agent-security-audit.md     # Continuous security scanning
    agent-test-autohealer.md    # Auto-fix failing tests
    agent-pr-reviewer.md        # AI code review on PRs
    agent-dependency-guardian.md # Dependency management
    agent-issue-triage.md       # Issue classification
    agent-perf-budget.md        # Bundle size & React perf monitoring
    agent-doc-sync.md           # Documentation drift detection
    agent-coverage-booster.md   # Test generation for uncovered code
    agent-release-notes.md      # Changelog & release note generation
    agent-chatops.md            # Interactive agent commands via comments
    agent-stale-cleanup.md      # Repository hygiene & cleanup
    agent-meta-monitor.md       # Agent health monitoring
```

### How It Works

Each agent is a **markdown file** with YAML frontmatter that defines:
- **Triggers** (`on:`) - when the agent runs (schedule, events, manual)
- **Permissions** - minimal read-only permissions for the main job
- **Engine** - which AI coding agent to use (copilot, claude, codex)
- **Tools** - what the agent can access (edit files, run bash, search web, GitHub API)
- **Safe-outputs** - what the agent can create (PRs, issues, comments) with guardrails

The markdown body contains **natural language instructions** that the coding agent follows.

Compilation via `gh aw compile` generates hardened `.lock.yml` GitHub Actions files with:
- Security validation
- Permission scoping
- Tool access control
- Rate limiting

## Design Principles

Following patterns from [Peli's Agent Factory](https://github.github.com/gh-aw/blog/2026-01-12-welcome-to-pelis-agent-factory/):

1. **Specialization over generalization** - Each agent has a focused purpose
2. **Guardrails enable innovation** - Safe-outputs system separates AI processing from write actions
3. **Meta-agents for observability** - The Meta Monitor watches all other agents
4. **Safe by default** - Read-only permissions with explicit safe-output declarations
5. **Human in the loop** - Agents open draft PRs for review, they don't merge directly
6. **ChatOps for interactivity** - Any agent can be triggered on-demand via `/agent` commands
7. **Self-cleaning** - Stale Cleanup agent prevents agent-generated clutter
8. **Natural language** - Agent behavior defined in plain markdown, not complex YAML/scripts

## ChatOps Commands

Trigger agents interactively from any issue or PR comment:

| Command | Description |
|---------|-------------|
| `/agent review` | Run AI code review (PR only) |
| `/agent security` | Run security scan |
| `/agent test-heal` | Auto-fix test failures |
| `/agent coverage` | Generate tests for uncovered code |
| `/agent quality` | Run code quality analysis |
| `/agent deps` | Check for dependency updates |
| `/agent docs` | Sync documentation with code |
| `/agent perf` | Run performance audit |
| `/agent release-notes` | Generate release notes |
| `/agent status` | Show all agent health status |
| `/agent help` | Show available commands |

## Configuration

### Workflow-Level Configuration

Each workflow `.md` file is self-contained. Edit the frontmatter to change:
- Schedules (`on: schedule:`)
- Triggers and conditions
- Engine and model
- Tool access
- Safe-output limits and labels

### Agent Toggles

To disable an agent, simply remove or rename its `.md` file (e.g., `agent-code-quality.md` -> `agent-code-quality.md.disabled`). Then recompile:

```bash
gh aw compile
```

### Adjusting Schedules

Edit the `cron` expressions in each workflow's frontmatter. Use [crontab.guru](https://crontab.guru/) for help.

### Modifying Agent Behavior

Edit the markdown body of any workflow file. The natural language instructions guide the coding agent's behavior. After editing, recompile:

```bash
gh aw compile
```

## Key Differences from External API Approach

| Aspect | External API (old) | GitHub Agentic Workflows (current) |
|--------|-------------------|--------------------------------------|
| **AI Engine** | Anthropic/OpenAI REST APIs | GitHub Copilot Coding Agent (native) |
| **Secrets** | `AI_API_KEY` required | None (Copilot) or engine-specific |
| **Workflow Format** | Complex YAML + Node.js scripts | Markdown with YAML frontmatter |
| **Agent Logic** | Custom `.mjs` scripts with HTTP calls | Natural language instructions |
| **Permissions** | Manual GITHUB_TOKEN scoping | Safe-outputs system with guardrails |
| **Compilation** | Direct YAML execution | `gh aw compile` generates hardened YAML |
| **Prompt Management** | Separate `.md` prompt files | Inline in workflow markdown |
| **Tool Access** | Manual API integration | Declarative tool configuration |

## Cost Considerations

- **Copilot engine**: Included with GitHub Copilot subscription (Business/Enterprise)
- **Claude/Codex engines**: Billed by the respective AI provider
- To manage costs:
  - Reduce schedule frequency in workflow frontmatter
  - Disable agents you don't need (remove/rename `.md` files)
  - Use ChatOps for on-demand runs instead of high-frequency schedules

## License

MIT

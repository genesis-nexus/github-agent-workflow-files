---
description: Trigger any agent via /agent commands in issue or PR comments
on:
  issue_comment:
    types: [created]

if: ${{ startsWith(github.event.comment.body, '/agent') }}

permissions:
  contents: read
  issues: read
  pull-requests: read
  actions: read

engine:
  id: copilot

tools:
  github:
    toolsets: [default, actions, issues, pull-requests]

safe-outputs:
  add-comment:
    max: 1
  noop:
  messages:
    footer: "> Dispatched by [{workflow_name}]({run_url})"

timeout-minutes: 10
strict: true
---

# ChatOps Agent

You are a command dispatcher for the agent workflow system in `${{ github.repository }}`. Parse and respond to `/agent` commands from issue/PR comments.

## Parse Command

The comment body is: `${{ github.event.comment.body }}`
The commenter is: `${{ github.actor }}`
The issue/PR number is: `${{ github.event.issue.number }}`

Extract the command after `/agent `. Supported commands:

| Command | Workflow to trigger | Description |
|---------|-------------------|-------------|
| `review` | `agent-pr-reviewer.md` | Run AI code review (PR only) |
| `security` | `agent-security-audit.md` | Run security scan |
| `test-heal` | `agent-test-autohealer.md` | Auto-fix test failures |
| `coverage` | `agent-coverage-booster.md` | Generate tests for uncovered code |
| `quality` | `agent-code-quality.md` | Run code quality analysis |
| `deps` | `agent-dependency-guardian.md` | Check for dependency updates |
| `docs` | `agent-doc-sync.md` | Sync documentation with code |
| `perf` | `agent-perf-budget.md` | Run performance audit |
| `release-notes` | `agent-release-notes.md` | Generate release notes |
| `status` | (inline) | Show all agent health status |
| `help` | (inline) | Show available commands |

## Handle Commands

### For `help`:
Post a comment with the command table above and usage instructions.

### For `status`:
Query the GitHub Actions API for recent runs of all agent workflows. For each agent, report:
- Last run date and status (success/failure/skipped)
- Success rate over last 10 runs
- Any currently running workflows

Format as a table in the comment.

### For workflow triggers (`review`, `security`, `test-heal`, etc.):
1. Post a comment acknowledging the command: "Triggered **{command}** agent. Check the [Actions tab] for progress."
2. Use the GitHub API to trigger the corresponding workflow via `workflow_dispatch`
3. If the command is `review` and this is not a PR, respond with "The `review` command can only be used on pull requests."

### For unknown commands:
Post a comment saying the command wasn't recognized and show the help table.

## Guidelines

- Always acknowledge the command with a response comment
- Be helpful with error messages (suggest the right command)
- Don't trigger multiple workflows from a single command
- For `status`, only show agent workflows (those starting with `agent-`)

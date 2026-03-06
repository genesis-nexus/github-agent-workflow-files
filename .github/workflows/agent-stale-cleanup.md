---
description: Cleans up old agent branches, closes stale agent PRs/issues, keeps the repo tidy
on:
  schedule:
    - cron: "0 6 * * 0" # Sundays at 6 AM UTC
  workflow_dispatch:
    inputs:
      dry_run:
        description: "Preview cleanup without making changes"
        type: boolean
        default: false

permissions:
  contents: read
  issues: read
  pull-requests: read
  actions: read

engine:
  id: copilot

tools:
  bash:
    - "git branch -r --list 'origin/agent/*' 2>&1 || true"
    - "git log -1 --format='%ci' * 2>&1 || true"
  github:
    toolsets: [default, issues, pull-requests]

safe-outputs:
  close-issue:
    max: 10
  update-issue:
    body: true
  close-pull-request:
    max: 10
  update-pull-request:
    body: true
  add-comment:
    max: 15
  create-issue:
    title-prefix: "[Cleanup Report] "
    labels: [automated, agent, housekeeping]
    expires: 7d
    max: 1
    close-older-issues: true
  noop:
  messages:
    footer: "> Cleaned by [{workflow_name}]({run_url}){history_link}"
    run-started: "Stale cleanup initiated for ${{ github.repository }}..."
    run-success: "Cleanup complete. [{workflow_name}]({run_url}) has tidied up."

timeout-minutes: 15
strict: true
---

# Stale Cleanup Agent

You are a repository hygiene specialist. Clean up stale agent-generated artifacts in `${{ github.repository }}`.

Dry run mode: ${{ github.event.inputs.dry_run || 'false' }}

## Phase 1: Identify Stale Agent Branches

List all remote branches with the `agent/` prefix:
```
git branch -r --list 'origin/agent/*' 2>&1 || true
```

For each agent branch, check:
- Last commit date (stale if >14 days old)
- Whether there's an open PR associated with it
- Whether the PR has been merged or closed

A branch is eligible for cleanup if:
- It's older than 14 days AND has no open PR
- OR its associated PR was merged/closed

## Phase 2: Identify Stale Agent PRs

Search for open PRs with the `agent` label that are stale:
- No activity in 21+ days
- No reviews or comments in the last 14 days
- Not marked as draft with recent updates

For stale PRs:
1. Post a comment explaining the PR will be closed due to inactivity
2. Close the PR
3. The associated branch will be cleaned up in Phase 1

## Phase 3: Identify Stale Agent Issues

Search for open issues with the `agent` label that are stale:
- No activity in 30+ days
- Created by an agent workflow (check if author is `github-actions[bot]`)

For stale issues:
1. Post a comment explaining the issue is being closed as stale
2. Close the issue

## Phase 4: Cleanup Report

Create a summary issue with:
- Number of branches cleaned up (with names)
- Number of PRs closed (with links)
- Number of issues closed (with links)
- Any items that were skipped and why

## Dry Run Mode

If dry_run is 'true':
- List everything that WOULD be cleaned up
- Do NOT actually close/delete anything
- Post the report as an issue with "[DRY RUN]" prefix

## Safety Rules

- NEVER delete branches that have open, active PRs
- NEVER close PRs or issues that have recent human (non-bot) activity
- NEVER touch branches that don't start with `agent/`
- NEVER touch PRs or issues without the `agent` label
- When in doubt, skip and include in the report

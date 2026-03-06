#!/bin/bash
# ============================================================================
# GitHub Agent Workflows - Setup Script
# Copies agent workflows into your JavaScript/TypeScript project
# Built on GitHub Agentic Workflows (gh-aw) using Copilot Coding Agent
# ============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="${1:-.}"

echo "GitHub Agent Workflows - Setup"
echo "=============================="
echo ""

# Validate target is a JS/TS project (check root or common nested locations)
FOUND_PKG=false
if [ -f "$TARGET_DIR/package.json" ]; then
  FOUND_PKG=true
elif [ -f "$TARGET_DIR/frontend/package.json" ] || [ -f "$TARGET_DIR/client/package.json" ] || [ -f "$TARGET_DIR/app/package.json" ]; then
  FOUND_PKG=true
  echo "Note: package.json found in subdirectory. Agents will auto-detect the project layout."
  echo ""
fi

if [ "$FOUND_PKG" = false ]; then
  echo "Error: No package.json found in $TARGET_DIR (or common subdirectories)"
  echo "Usage: ./setup.sh /path/to/your/project"
  exit 1
fi

# Check for gh-aw CLI
if ! command -v gh &> /dev/null || ! gh aw version &> /dev/null; then
  echo "Warning: gh-aw CLI extension not found."
  echo "Install it with:"
  echo "  curl -sL https://raw.githubusercontent.com/github/gh-aw/main/install-gh-aw.sh | bash"
  echo ""
  echo "Continuing with file copy (you'll need gh-aw to compile workflows)..."
  echo ""
fi

# Create .github directory structure
echo "Creating .github directory structure..."
mkdir -p "$TARGET_DIR/.github/workflows"
mkdir -p "$TARGET_DIR/.github/aw"

# Copy workflow markdown files
echo "Copying agent workflows (markdown format)..."
cp "$SCRIPT_DIR/.github/workflows"/agent-*.md "$TARGET_DIR/.github/workflows/"

# Copy shared imports
echo "Copying shared imports..."
cp "$SCRIPT_DIR/.github/aw"/project-discovery.md "$TARGET_DIR/.github/aw/"
cp "$SCRIPT_DIR/.github/aw"/reporting.md "$TARGET_DIR/.github/aw/"

# Copy config
echo "Copying agent configuration..."
cp "$SCRIPT_DIR/.github/agent-config.yml" "$TARGET_DIR/.github/"

echo ""
echo "Setup complete! 13 agent workflows installed."
echo ""
echo "Agents installed:"
echo "  - Code Quality      (scheduled + manual)"
echo "  - Security Audit    (scheduled + on PRs + on dependency changes)"
echo "  - Test Auto-Healer  (on CI failure + manual)"
echo "  - PR Reviewer       (on PR open/update)"
echo "  - Dependency Guardian (weekly + manual)"
echo "  - Issue Triage      (on issue creation)"
echo "  - Performance Budget (on PRs + weekly)"
echo "  - Documentation Sync (on PRs + weekly)"
echo "  - Coverage Booster  (twice weekly + manual)"
echo "  - Release Notes     (on tag push + manual)"
echo "  - ChatOps           (on /agent comments)"
echo "  - Stale Cleanup     (weekly)"
echo "  - Meta Monitor      (weekly health report)"
echo ""
echo "Next steps:"
echo "  1. Compile workflows to GitHub Actions YAML:"
echo "     cd $TARGET_DIR && gh aw compile"
echo ""
echo "  2. (Optional) Change AI engine in workflow files:"
echo "     Default: copilot (no API keys needed)"
echo "     Alternative: claude, codex, gemini (requires provider API key)"
echo ""
echo "  3. Review and customize .github/agent-config.yml"
echo "     - Reference for agent descriptions and schedules"
echo "     - Actual config is in each workflow's .md frontmatter"
echo ""
echo "  4. Ensure your CI workflow is named 'CI', 'Tests', or 'Build and Test'"
echo "     for the Test Auto-Healer to detect failures (or update the trigger"
echo "     in agent-test-autohealer.md)"
echo ""
echo "  5. Commit and push to activate the agents:"
echo "     git add .github/ && git commit -m 'Add GitHub Agent Workflows'"
echo ""
echo "  6. Try ChatOps: comment '/agent help' on any issue or PR"
echo ""
echo "  7. Monitor agent activity at:"
echo "     https://github.com/<owner>/<repo>/actions"
echo ""

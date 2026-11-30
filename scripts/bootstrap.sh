#!/usr/bin/env bash
# The one script learners run after cloning: installs tools, project packages and the claude-lab / claude-or shortcuts.
set -u
cd "$(dirname "$0")/.." || exit 1

step() { printf '\n==> %s\n' "$1"; }
fail() {
  printf '\n✗ %s\n' "$1"
  echo "  See the Troubleshooting table in docs/setup/ubuntu-lab.md, or ask your instructor."
  exit 1
}

step "1/3 Tools (git, curl, Node 22, Claude Code)"
bash scripts/setup-ubuntu.sh || fail "Tool setup did not finish"

# setup-ubuntu.sh ran in its own shell, so load its PATH changes here too.
export NVM_DIR="$HOME/.nvm"
# shellcheck disable=SC1091
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
export PATH="$HOME/.local/bin:$PATH"
command -v npm >/dev/null 2>&1 || fail "npm not found after setup. Open a new terminal and run: bash scripts/bootstrap.sh"

step "2/3 Project packages (npm install)"
npm install || fail "npm install failed"

step "3/3 Claude shortcuts (claude-lab, claude-or)"
bash scripts/install-shortcuts.sh || fail "Could not add the shortcuts to ~/.bashrc"

cat <<'NEXT'

✓ Bootstrap finished. Next:
  1. Load the shortcuts:   source ~/.bashrc
  2. Connect Claude with the option your instructor names:
       docs/setup/ubuntu-lab.md, Step 3 (Option A: claude-or, Option B: claude-lab)
       claude-or and claude-lab are already added, so skip the "Add a ... command" steps.
  3. Check everything:     npm run doctor
NEXT

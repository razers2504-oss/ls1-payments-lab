#!/usr/bin/env bash
# Installs only what's missing for LS1 on Ubuntu: git, curl, Node 22 (nvm, no sudo) and Claude Code.
set -u

NVM_VERSION=v0.41.0

have() { command -v "$1" >/dev/null 2>&1; }

echo "== git and curl =="
missing=()
have git || missing+=(git)
have curl || missing+=(curl)
if [ "${#missing[@]}" -gt 0 ]; then
  echo "Installing ${missing[*]} (asks for your password once)"
  sudo apt-get update -y && sudo apt-get install -y "${missing[@]}"
else
  echo "already installed"
fi

echo "== Node 22 =="
export NVM_DIR="$HOME/.nvm"
# shellcheck disable=SC1091
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
node_major=0
have node && node_major=$(node -p 'process.versions.node.split(".")[0]')
if [ "$node_major" -ge 22 ]; then
  echo "already installed: $(node -v)"
else
  if ! have nvm; then
    curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/${NVM_VERSION}/install.sh" | bash
    # shellcheck disable=SC1091
    . "$NVM_DIR/nvm.sh"
  fi
  nvm install 22 && nvm alias default 22
fi

echo "== Claude Code =="
if have claude; then
  echo "already installed: $(claude --version 2>/dev/null | head -n 1)"
else
  curl -fsSL https://claude.ai/install.sh | bash || true
  export PATH="$HOME/.local/bin:$PATH"
  if ! have claude; then
    echo "Native installer did not work, trying npm"
    npm install -g @anthropic-ai/claude-code
  fi
fi

echo
echo "== Summary =="
for tool in git curl node npm claude; do
  if have "$tool"; then echo "✓ $tool"; else echo "✗ $tool"; fi
done
echo
echo "Tools done. (Ran this on its own? Open a NEW terminal so PATH changes apply, then run: bash scripts/bootstrap.sh)"

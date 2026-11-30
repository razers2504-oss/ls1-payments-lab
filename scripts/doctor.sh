#!/usr/bin/env bash
# Checks your lab machine is ready for LS1: tools, shortcuts, provider setup (names only, never values), and the project checks.
cd "$(dirname "$0")/.." || exit 1

fixes=()
ok()   { printf '  ✓ %s\n' "$1"; }
bad()  { printf '  ✗ %s\n' "$1"; fixes+=("$2"); }
info() { printf '  · %s\n' "$1"; }

echo "LS1 doctor"
echo
echo "Tools"
if command -v node >/dev/null 2>&1; then
  major=$(node -p 'process.versions.node.split(".")[0]')
  if [ "$major" -ge 22 ]; then ok "node $(node -v)"; else bad "node $(node -v) is older than 22" "Install Node 22: run bash scripts/bootstrap.sh (see docs/setup/ubuntu-lab.md, Step 2)"; fi
else
  bad "node not found" "Install Node 22: run bash scripts/bootstrap.sh, then open a new terminal (see docs/setup/ubuntu-lab.md, Step 2)"
fi
if command -v npm >/dev/null 2>&1; then ok "npm $(npm -v)"; else bad "npm not found" "Install Node 22, which includes npm (see docs/setup/ubuntu-lab.md, Step 2)"; fi
if command -v git >/dev/null 2>&1; then ok "$(git --version)"; else bad "git not found" "Install git (see docs/setup/ubuntu-lab.md, Step 2)"; fi
has_claude=0
if command -v claude >/dev/null 2>&1 && claude --version >/dev/null 2>&1; then
  has_claude=1
  ok "claude $(claude --version 2>/dev/null | head -n 1)"
else
  info "claude not found (Copilot users: skip). Claude Code users: see docs/setup/ubuntu-lab.md, Step 2"
fi

echo
echo "Claude shortcuts (in ~/.bashrc)"
rc="$HOME/.bashrc"
found=0
for fn in claude-lab claude-or; do
  if [ -f "$rc" ] && grep -q "^$fn()" "$rc"; then ok "$fn is defined"; found=$((found + 1)); fi
done
if [ "$found" -eq 2 ]; then
  info "Run 'source ~/.bashrc' (or open a new terminal) if a shortcut says command not found"
elif [ "$has_claude" -eq 1 ]; then
  bad "claude-lab and/or claude-or are not defined in ~/.bashrc" "Add them: bash scripts/install-shortcuts.sh, then source ~/.bashrc (see docs/setup/README.md, quick path step 2)"
else
  info "claude-lab / claude-or not set up (Copilot users: skip)"
fi

echo
echo "Claude connection (shows only whether each is set up, never the value)"
providers=0
if [ -f "$HOME/.openrouter_key" ]; then
  ok "Option A: ~/.openrouter_key exists"
  providers=1
else
  info "Option A: no ~/.openrouter_key"
fi
lab_settings="$HOME/.claude-upgrad/settings.json"
if [ -f "$lab_settings" ]; then
  if grep -q '"CLAUDE_CODE_USE_BEDROCK"' "$lab_settings" 2>/dev/null; then
    ok "Option B: ~/.claude-upgrad/settings.json exists, Bedrock switched on"
  else
    ok "Option B: ~/.claude-upgrad/settings.json exists (Bedrock not switched on yet: run claude-lab, then /setup-bedrock; see docs/setup/aws-lab.md, Step 2)"
  fi
  providers=1
else
  info "Option B: no ~/.claude-upgrad/settings.json"
fi
if [ -f "$HOME/.aws/credentials" ] && grep -q '^\[upgrad-lab\]' "$HOME/.aws/credentials" 2>/dev/null; then
  info "AWS profile upgrad-lab exists (scripted Bedrock setup)"
  providers=1
fi
for name in CLAUDE_CODE_USE_BEDROCK AWS_PROFILE AWS_REGION CLAUDE_CONFIG_DIR ANTHROPIC_BASE_URL ANTHROPIC_AUTH_TOKEN ANTHROPIC_MODEL; do
  if [ -n "${!name:-}" ]; then info "$name is set in this shell"; fi
done
if [ "$providers" -eq 0 ] && [ "$has_claude" -eq 1 ]; then
  bad "Claude isn't connected to a provider yet" "Connect Claude with your instructor's option: A, see docs/setup/ubuntu-lab.md, Step 3; B, see docs/setup/aws-lab.md, Step 2 (Copilot users: ignore)"
fi

echo
echo "Project"
if [ ! -d node_modules ]; then
  bad "node_modules missing" "Run npm install in the project folder (see docs/setup/ubuntu-lab.md, Step 4)"
else
  if npm run check --silent >/tmp/ls1-doctor-check.log 2>&1; then ok "npm run check passes"; else bad "npm run check fails (see /tmp/ls1-doctor-check.log)" "Run npm run check and read the first error (see docs/setup/README.md, More notes)"; fi
  if npm run reconcile --silent >/tmp/ls1-doctor-reconcile.log 2>&1; then ok "npm run reconcile: all rows match"; else bad "npm run reconcile has mismatches (see /tmp/ls1-doctor-reconcile.log)" "On main this should pass. Run git switch main, then npm run reconcile (see docs/setup/README.md, More notes)"; fi
fi

echo
if [ "${#fixes[@]}" -eq 0 ]; then
  echo "ALL GOOD — type READY in chat"
else
  echo "Fix these, then run npm run doctor again:"
  i=1
  for f in "${fixes[@]}"; do echo "  $i. $f"; i=$((i + 1)); done
  echo "Stuck? See the Troubleshooting tables in docs/setup/ubuntu-lab.md and aws-lab.md, or docs/setup/README.md#no-setup"
  exit 1
fi

#!/usr/bin/env bash
# Checks your lab machine is ready for LS1: tools, provider settings (names only, never values), and the project checks.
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
  if [ "$major" -ge 22 ]; then ok "node $(node -v)"; else bad "node $(node -v) is older than 22" "Install Node 22: docs/setup/02-install-tools.md"; fi
else
  bad "node not found" "Install Node 22: docs/setup/02-install-tools.md"
fi
if command -v npm >/dev/null 2>&1; then ok "npm $(npm -v)"; else bad "npm not found" "Install Node 22 (it includes npm): docs/setup/02-install-tools.md"; fi
if command -v git >/dev/null 2>&1; then ok "$(git --version)"; else bad "git not found" "Install git: docs/setup/02-install-tools.md"; fi
if command -v claude >/dev/null 2>&1 && claude --version >/dev/null 2>&1; then
  ok "claude $(claude --version 2>/dev/null | head -n 1)"
else
  info "claude not found (Copilot users: skip). Claude Code users: docs/setup/02-install-tools.md"
fi

echo
echo "Provider settings (shows only whether each is set, never the value)"
any=0
for name in CLAUDE_CODE_USE_BEDROCK AWS_PROFILE AWS_REGION CLAUDE_CONFIG_DIR ANTHROPIC_BASE_URL ANTHROPIC_AUTH_TOKEN ANTHROPIC_MODEL; do
  if [ -n "${!name:-}" ]; then info "$name is set"; any=1; else info "$name is not set"; fi
done
if [ "$any" -eq 0 ]; then
  info "No provider configured in this shell. That's normal: the Bedrock wizard saves settings in ~/.claude-upgrad, claude-or sets them only while it runs, and Copilot needs none (docs/setup/03-connect-claude.md)."
fi
lab_settings="$HOME/.claude-upgrad/settings.json"
if [ -f "$lab_settings" ]; then
  if grep -q '"CLAUDE_CODE_USE_BEDROCK"' "$lab_settings" 2>/dev/null; then
    info "Claude lab settings found (~/.claude-upgrad/settings.json), Bedrock switched on"
  else
    info "Claude lab settings found (~/.claude-upgrad/settings.json), but Bedrock isn't set up yet: run claude-lab, then /setup-bedrock"
  fi
fi
if [ -f "$HOME/.aws/credentials" ] && grep -q '^\[upgrad-lab\]' "$HOME/.aws/credentials" 2>/dev/null; then
  info "AWS profile upgrad-lab exists (scripted setup)"
fi

echo
echo "Project"
if [ ! -d node_modules ]; then
  bad "node_modules missing" "Run npm install in the project folder: docs/setup/04-check-everything.md"
else
  if npm run check --silent >/tmp/ls1-doctor-check.log 2>&1; then ok "npm run check passes"; else bad "npm run check fails (see /tmp/ls1-doctor-check.log)" "Run npm run check and read the first error: docs/setup/04-check-everything.md"; fi
  if npm run reconcile --silent >/tmp/ls1-doctor-reconcile.log 2>&1; then ok "npm run reconcile: all rows match"; else bad "npm run reconcile has mismatches (see /tmp/ls1-doctor-reconcile.log)" "On main this should pass. Run git switch main, then npm run reconcile: docs/setup/04-check-everything.md"; fi
fi

echo
if [ "${#fixes[@]}" -eq 0 ]; then
  echo "ALL GOOD — type READY in chat"
else
  echo "Fix these, then run npm run doctor again:"
  i=1
  for f in "${fixes[@]}"; do echo "  $i. $f"; i=$((i + 1)); done
  echo "Stuck? docs/setup/05-no-setup-fallback.md"
  exit 1
fi

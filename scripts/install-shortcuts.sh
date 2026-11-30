#!/usr/bin/env bash
# Adds the claude-lab (docs/setup/aws-lab.md 2.1) and claude-or (docs/setup/ubuntu-lab.md Step 3) functions to ~/.bashrc, once.
set -u

rc="$HOME/.bashrc"
start='# >>> ls1-payments-lab shortcuts >>>'
end='# <<< ls1-payments-lab shortcuts <<<'
touch "$rc"

if grep -qF "$start" "$rc"; then
  echo "✓ claude-lab and claude-or are already in ~/.bashrc (nothing changed)"
  echo "  If they don't work in this terminal, run: source ~/.bashrc"
  exit 0
fi

# Skip a function the learner already added by hand from the guides, so ~/.bashrc has no duplicates.
add_lab=1; add_or=1
grep -q '^claude-lab()' "$rc" && add_lab=0
grep -q '^claude-or()' "$rc" && add_or=0

{
  echo
  echo "$start"
  if [ "$add_lab" -eq 1 ]; then
    # Exactly as in docs/setup/aws-lab.md, Step 2.1
    cat <<'EOF'
claude-lab() { CLAUDE_CONFIG_DIR="$HOME/.claude-upgrad" claude "$@"; }
EOF
  fi
  if [ "$add_or" -eq 1 ]; then
    # Exactly as in docs/setup/ubuntu-lab.md, Step 3 (Option A)
    cat <<'EOF'
claude-or() {
  ANTHROPIC_BASE_URL="https://openrouter.ai/api" \
  ANTHROPIC_AUTH_TOKEN="$(cat ~/.openrouter_key)" \
  ANTHROPIC_API_KEY="" \
  CLAUDE_CONFIG_DIR="$HOME/.claude-openrouter" \
  claude "$@"
}
EOF
  fi
  echo "$end"
} >>"$rc"

[ "$add_lab" -eq 1 ] && echo "✓ Added claude-lab to ~/.bashrc" || echo "✓ claude-lab was already in ~/.bashrc (kept yours)"
[ "$add_or" -eq 1 ] && echo "✓ Added claude-or to ~/.bashrc" || echo "✓ claude-or was already in ~/.bashrc (kept yours)"
echo "  Now run: source ~/.bashrc"

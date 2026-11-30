#!/usr/bin/env bash
# Saves the lab's OpenRouter key to ~/.openrouter_key (mode 600) with the one-liner from docs/setup/ubuntu-lab.md Step 3, never printing it.
set -u

# Create the file private from the start (the one-liner's chmod 600 then confirms it).
umask 077

printf 'Paste your OpenRouter key (input hidden), then press Enter: '
# Exactly as in docs/setup/ubuntu-lab.md, Step 3 (Option A)
read -rs KEY && printf '%s' "$KEY" > ~/.openrouter_key && chmod 600 ~/.openrouter_key && unset KEY
status=$?
echo

if [ "$status" -ne 0 ] || [ ! -s "$HOME/.openrouter_key" ]; then
  echo "✗ No key was saved. Run this again, paste the apiKey from the lab page, and press Enter."
  exit 1
fi

mode=$(stat -c '%a' "$HOME/.openrouter_key" 2>/dev/null || stat -f '%Lp' "$HOME/.openrouter_key")
echo "✓ Saved to ~/.openrouter_key (permissions $mode: only you can read it)"
if head -c 6 "$HOME/.openrouter_key" | grep -q '^sk-or-'; then
  echo "✓ Looks like an OpenRouter key (starts with sk-or-)"
else
  echo "⚠ It doesn't start with sk-or-. Check you copied the OpenRouter apiKey, then run this again."
fi
echo "Next: claude-or, then /status (docs/setup/ubuntu-lab.md, Step 3)"

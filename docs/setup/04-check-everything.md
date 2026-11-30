<!-- Setup step 4: install the project and run the doctor. -->
# 4. Check everything

Time: 2 minutes.

```bash
cd ~/ls1-payments-lab
npm install
npm run doctor
```

`npm install` may print `npm warn allow-scripts … esbuild`. That's a harmless npm 11 warning.

Expected `npm run doctor` output (versions will differ):
```
Tools
  ✓ node v22.x.x
  ✓ npm 10.x.x
  ✓ git version 2.x
  ✓ claude 2.x.x (Claude Code)

Provider settings (shows only whether each is set, never the value)
  · CLAUDE_CODE_USE_BEDROCK is not set
  ...
  · No provider configured in this shell. That's normal if you use claude-lab / claude-or ...

Project
  ✓ npm run check passes
  ✓ npm run reconcile: all rows match

ALL GOOD — type READY in chat
```

## What each line means
| Line | Meaning |
|---|---|
| `✓ node v22…` | Node is 22 or newer. The project needs it. |
| `✓ npm`, `✓ git` | The basics work. |
| `✓ claude …` | Claude Code is installed. Copilot users see `claude not found (Copilot users: skip)`, which is fine. |
| `· X is set / not set` | Whether a provider setting exists **in this shell**. Values are never printed. The Bedrock wizard saves its settings in `~/.claude-upgrad/settings.json`, and `claude-or` sets them only while Claude runs, so "not set" here is normal. |
| `✓ npm run check passes` | Tests, lint and typecheck are green. |
| `✓ npm run reconcile` | All 2,000 fee rows and 500 FX rows from finance match the current code. |
| `· Claude lab settings found …` | `claude-lab` has been set up with the Bedrock wizard (Option A). It shows only whether Bedrock is switched on, never keys. |
| `ALL GOOD — type READY in chat` | You're done. Type **READY** in the class chat. |

If doctor lists fixes, do them in order. Each one links to the guide that explains it.

> **If you see this error…**
> - *`npm: command not found`:* open a new terminal, or run `source ~/.nvm/nvm.sh`. See [02](02-install-tools.md).
> - *`npm run check fails`:* you may be on another branch. Run `git switch main`, then try again.
> - *`node_modules missing`:* you skipped `npm install`.
> - *Still stuck after 5 minutes:* go to [05-no-setup-fallback.md](05-no-setup-fallback.md). Don't lose the lab to setup.

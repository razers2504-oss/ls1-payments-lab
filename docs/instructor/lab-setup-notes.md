<!-- Instructor notes: how the Ubuntu lab VM was actually set up on 30 Nov 2026 (OpenRouter only), what differs from the guides, and the demo-day checklist. -->
# Lab setup notes for instructors (tested 30 Nov 2026)

**Decision for this class: Option A (OpenRouter) only.** The AWS lab and Bedrock aren't used. Tell learners "Option A" at the start; they can skip `docs/setup/aws-lab.md`.

These are the steps that worked on the real **Ubuntu with Claude Comp** lab VM, and what's different from the learner guides.

## What the lab VM already has
| Item | Found on the VM |
|---|---|
| OS / desktop | Ubuntu 26.04 LTS with the **Xfce** desktop. Open a terminal from **Applications → Terminal Emulator** (the guides say *Activities → Terminal*). |
| Tools | git 2.53, Node v22.22, npm 10.9, Claude Code 2.1.126 are **preinstalled**, so `bootstrap.sh` doesn't need `sudo`. |
| Python | A `venv` is active in every terminal; `(venv)` shows in the prompt. That's harmless. |
| OpenRouter | **Already configured.** `~/.bashrc` exports `ANTHROPIC_BASE_URL=https://openrouter.ai/api`, `ANTHROPIC_AUTH_TOKEN` (the lab's `sk-or-` key) and an empty `ANTHROPIC_API_KEY`. Plain `claude` already uses OpenRouter. |
| git config | It has empty `http.proxy` / `https.proxy` entries. git still reaches GitHub fine. |

## Steps that worked (about 10 minutes)
1. **Portal → Ubuntu with Claude Comp → View Lab → Start → Web desktop.** Open a terminal: **Applications → Terminal Emulator**.
2. **Get a GitHub token**, because the repo is private. Do this in the VM's own browser, since pasting from your laptop often doesn't work.
   1. Open `https://github.com/settings/personal-access-tokens/new` and set:
      - **Repository access:** *Only select repositories* → `ls1-payments-lab`;
      - **Repository permissions → Contents: Read-only.** Metadata is added automatically; leave everything else on *No access*;
      - **Expiration:** 7 days.
   2. Copy the token with the copy icon.
   - If you see `Write access to repository not granted … 403`, the token has no **Contents** permission (for example, Administration was picked by mistake). Edit the token: the value stays the same.
   - If you see `Invalid username or token`, the token didn't paste. Paste again with right-click → **Paste**.
3. **Clone and bootstrap.** Type this in the VM terminal:
   ```bash
   git clone <repo-url-from-your-instructor> && cd ls1-payments-lab && bash scripts/bootstrap.sh
   ```
   At `Username` type the GitHub username. At `Password` paste the **token**; nothing shows while you paste. Then press Enter. Expected: `npm install` finishes with `found 0 vulnerabilities`, then `✓ Added claude-lab …`, `✓ Added claude-or …` and `✓ Bootstrap finished`.
4. **Load the commands and make `claude-or` work.** The lab already holds the key, so copy it into the file `claude-or` reads, without pasting anything:
   ```bash
   source ~/.bashrc
   (umask 077; printf '%s' "$ANTHROPIC_AUTH_TOKEN" > ~/.openrouter_key); chmod 600 ~/.openrouter_key
   ```
   Without this file, `claude-or` sends an **empty** token, because it reads `~/.openrouter_key` instead of the lab's variable.
5. **Test:**
   ```bash
   claude-or -p 'Reply with exactly: hi from openrouter'
   npm run doctor
   ```
   Expected: `hi from openrouter`, then `ALL GOOD — type READY in chat`.

### Optional: type the token only once per session
git doesn't remember the token, so a later `git pull` asks again. To keep it in memory, never on disk, for 8 hours:
```bash
git config --global credential.helper 'cache --timeout=28800'
```

## Before learners arrive: check with upGrad
- [ ] **Repo access for learners.** The repo is private, so each learner needs access (collaborator, or a GitHub org or team) and their own token as in step 2. Otherwise you'll need a different way to give them the repo.
- [ ] The OpenRouter usage guardrail per learner is enough for a 3-hour studio.
- [ ] Learners' VMs come with OpenRouter preconfigured the same way. Check one learner VM with `echo $ANTHROPIC_BASE_URL`.

## Demo day
- Run the demo in the VM with `claude-or`; see [demo-guide.md](demo-guide.md). Run `git pull` first, so the branches are current.
- Close every **Access Details** page before sharing your screen. `~/.bashrc` contains the lab key, so don't `cat` it on screen.
- Fallback if OpenRouter hits its limit: Bedrock on your own laptop with `claude-lab` ([aws-lab.md](../setup/aws-lab.md), Step 2: `/setup-bedrock`, `us-east-1`, pin Sonnet).
- **At the end:** commit, then stop the Ubuntu lab from the portal (10 hours in total, 60-minute idle stop). The AWS lab isn't used, so keep it **stopped** (it would otherwise run up to 8 hours). Delete the GitHub token when the course ends.

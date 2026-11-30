<!-- Instructor notes: how the Ubuntu lab VM was actually set up on 30 Nov 2026 (OpenRouter for the class, AWS lab as a showcase), what differs from the guides, and the demo-day checklist. -->
# Lab setup notes for instructors (tested 30 Nov 2026)

**Decision for this class: learners use Option A (OpenRouter).** Tell them "Option A" at the start; they can skip `docs/setup/aws-lab.md`. The instructor **shows** the AWS lab (Bedrock) as an alternative in a 3-minute segment ([demo-guide.md](demo-guide.md)); learners don't set it up.

These are the steps that worked on the real **Ubuntu with Claude Comp** lab VM, and what's different from the learner guides.

## What the lab VM already has
| Item | Found on the VM |
|---|---|
| OS / desktop | Ubuntu 26.04 LTS with the **Xfce** desktop. Open a terminal from **Applications → Terminal Emulator** (the guides say *Activities → Terminal*). |
| Tools | git 2.53, Node v22.22, npm 10.9, Claude Code 2.1.126 are **preinstalled**, so `bootstrap.sh` doesn't need `sudo`. |
| Python | A `venv` is active in every terminal; `(venv)` shows in the prompt. That's harmless. |
| OpenRouter | **Already configured.** `~/.bashrc` exports `ANTHROPIC_BASE_URL=https://openrouter.ai/api`, `ANTHROPIC_AUTH_TOKEN` (the lab's `sk-or-` key) and an empty `ANTHROPIC_API_KEY`. Plain `claude` already uses OpenRouter. Side effect: these variables also win over `claude-lab`, so Bedrock needs the start command in [Option B](#option-b-the-aws-lab-showcase-only). |
| OpenRouter guardrail | The lab key only allows some models. **Sonnet (`claude-sonnet-4-6`) is allowed.** Claude Code auto-updates on launch (2.1.126 → 2.1.332 on 30 Nov), and the newer default model is **blocked**, so pin Sonnet (step 5). |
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
5. **Pin Sonnet** for plain `claude` and for `claude-or`. Otherwise Claude Code's default model hits the OpenRouter guardrail after it auto-updates. This one command adds `"model": "claude-sonnet-4-6"` to both settings files and keeps anything already in them:
   ```bash
   for d in ~/.claude ~/.claude-openrouter; do mkdir -p $d; node -e 'const fs=require("fs"),f=process.argv[1];let j={};try{j=JSON.parse(fs.readFileSync(f,"utf8"))}catch(e){};j.model="claude-sonnet-4-6";fs.writeFileSync(f,JSON.stringify(j,null,2)+"\n");console.log("pinned",f)' $d/settings.json; done
   ```
   Other ways: inside Claude, type `/model` and pick Sonnet; or for one run, `claude-or --model claude-sonnet-4-6`. **Don't** put `ANTHROPIC_MODEL` in `~/.bashrc`: it would also apply to `claude-lab`, and Bedrock needs a `us.anthropic.…` ID.
6. **Test:**
   ```bash
   claude-or -p 'Reply with exactly: hi from openrouter'
   npm run doctor
   ```
   Expected: `hi from openrouter`, then `ALL GOOD — type READY in chat`.
   - If you see `API Error: 400 0 endpoints out of 5 requested are available matching your guardrail restrictions … Model blocked by guardrail`, the model isn't pinned. Do step 5.

### Optional: type the token only once per session
git doesn't remember the token, so a later `git pull` asks again. To keep it in memory, never on disk, for 8 hours:
```bash
git config --global credential.helper 'cache --timeout=28800'
```

<a id="option-b-the-aws-lab-showcase-only"></a>
## Option B: the AWS lab (showcase only)
Set this up once in the same VM before class, so you can show `claude-lab` next to `claude-or`.
1. **Portal → AWS account with Claude → View Lab → Start.** Open **Access Details** in the **VM's** browser; the values are `accessId` and `accessKey`.
2. In the VM terminal, start `claude-lab` **without** the lab's OpenRouter variables. Otherwise it quietly uses OpenRouter, with no login screen and `/status` showing `https://openrouter.ai/api`:
   ```bash
   (unset ANTHROPIC_BASE_URL ANTHROPIC_AUTH_TOKEN ANTHROPIC_API_KEY; claude-lab)
   ```
   Expected: the status line says **Not logged in · run /login**.
3. Type `/setup-bedrock` in full. In Claude Code 2.1.332 the wizard looks like this:
   - **How do you authenticate to AWS?** Choose **3. Access key + secret**. The other options are AWS profile, Bedrock API key and credentials already in the environment.
   - **AWS access keys:**
     - **Access key ID** ← `accessId` (starts with `AKIA`);
     - **Secret access key** ← `accessKey`;
     - **Session token** stays **empty** (`AKIA` keys don't use one);
     - then **Continue**.
   - Region **us-east-1**. **Pin a Sonnet model** at the model step; Bedrock's default is the more expensive Opus.
4. Check: `npm run doctor` shows `Option B: ~/.claude-upgrad/settings.json exists, Bedrock switched on`. In `claude-lab` (started as in step 2), `/status` should show Amazon Bedrock, us-east-1 and Sonnet, then ask one question.
   - **Not yet confirmed on 30 Nov:** an actual Bedrock answer. The AWS console login from *Generate Login URL* **isn't allowed** to list models (`not authorized to perform: bedrock:ListFoundationModels`). The access keys may still be able to invoke Claude. If the test question fails with `AccessDeniedException`, ask upGrad to enable Claude Sonnet for the lab account in us-east-1.
5. Keep the AWS lab **stopped** when you're not showing it: about $10 of budget and an 8-hour auto-stop.

## Before learners arrive: check with upGrad
- [ ] **Repo access for learners.** The repo is private, so each learner needs access (collaborator, or a GitHub org or team) and their own token as in step 2. Otherwise you'll need a different way to give them the repo.
- [ ] The OpenRouter usage guardrail per learner is enough for a 3-hour studio.
- [ ] Learners' VMs come with OpenRouter preconfigured the same way. Check one learner VM with `echo $ANTHROPIC_BASE_URL`.
- [ ] The OpenRouter guardrail allows Sonnet (`claude-sonnet-4-6`). Ask whether newer models can be allowed too, or plan on the Sonnet pin in step 5 for every learner.
- [ ] Bedrock model access for the AWS lab account in us-east-1, for the showcase.

## Demo day
- Run the demo in the VM with `claude-or`; see [demo-guide.md](demo-guide.md). Run `git pull` first, so the branches are current.
- Close every **Access Details** page before sharing your screen, **including the one in the VM's browser** behind the terminal. It shows the AWS `accessKey` in full. `~/.bashrc` contains the OpenRouter key, so don't `cat` it on screen.
- Fallback if OpenRouter hits its limit: Bedrock in the VM, started as in [Option B](#option-b-the-aws-lab-showcase-only) step 2.
- **At the end:** commit, then stop the Ubuntu lab from the portal (10 hours in total, 60-minute idle stop). Stop the AWS lab after the showcase (it would otherwise run up to 8 hours). Delete the GitHub token when the course ends.

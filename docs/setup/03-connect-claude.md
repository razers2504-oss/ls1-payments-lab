<!-- Setup step 3: connect Claude Code to the lab's provider (Amazon Bedrock or OpenRouter). -->
# 3. Connect Claude Code

Time: about 5 minutes. Use **one** option: the one your lab page gives keys for. Copilot users skip this page.

> **Keys stay out of files you share.** Never paste a key into chat, into this repo, or into a commit. Everywhere below, `<your-key-from-the-lab-page>` means *you* paste your own value at a prompt.

## Option A (recommended): Amazon Bedrock with the AWS lab's keys

1. Add a `claude-lab` command that keeps the lab's Claude settings in their own folder, `~/.claude-upgrad`, so they never mix with a personal Claude login. Copy and paste this whole block:
   ```bash
   cat >> ~/.bashrc <<'BASHRC'
   # LS1: Claude Code with its own config folder for the upGrad lab
   claude-lab() {
     CLAUDE_CONFIG_DIR="$HOME/.claude-upgrad" claude "$@"
   }
   BASHRC
   source ~/.bashrc
   ```
2. Start it in the project folder:
   ```bash
   cd ~/ls1-payments-lab && claude-lab
   ```
   - If you see a **login prompt**, choose **3rd-party platform** → **Amazon Bedrock**.
   - If you get a chat prompt instead, type this in full (it's hidden from the `/` menu until Bedrock is turned on):
     ```
     /setup-bedrock
     ```
3. In the Bedrock wizard:
   - Choose **access key and secret**.
   - Open the lab's **Access Details** page (**not** on a shared screen) and paste the **access key** and the **secret key** from it. They look like `<your-key-from-the-lab-page>` and `<your-secret-from-the-lab-page>`.
   - Region: accept or type `us-east-1`, unless your instructor gives you another one.
   - Let it check which Claude models the account can use.
   - **Model step: pin a Sonnet model.** On Bedrock the default main model is Opus, which costs more per token, and the lab budget is small.
4. The wizard saves all of this to `~/.claude-upgrad/settings.json`, so you don't export anything by hand. That file is in your home folder, outside the project, so it never gets committed. Check it worked:
   ```
   /status
   ```
   Expected: the provider shows **Amazon Bedrock**, your region (e.g. `us-east-1`) and a **Sonnet** model. Then type `say hi` to check it answers.

> **Keys can change when the lab restarts.** If Claude worked before and now says *credentials expired* or *security token invalid*, run `claude-lab`, type `/setup-bedrock` again, and paste the new keys from the lab page.

**Alternative for scripted setups (instructors, or if the wizard won't run):** save the keys into an AWS profile with `aws configure --profile upgrad-lab` (no `aws` command? `sudo snap install aws-cli --classic`). Then use this function instead of the one in step 1:
```bash
claude-lab() {
  CLAUDE_CONFIG_DIR="$HOME/.claude-upgrad" \
  CLAUDE_CODE_USE_BEDROCK=1 \
  AWS_PROFILE=upgrad-lab \
  ANTHROPIC_MODEL='<the Sonnet inference-profile ID, e.g. us.anthropic.claude-sonnet-4-6>' \
  claude "$@"
}
```
`CLAUDE_CODE_USE_BEDROCK=1` turns Bedrock on, `AWS_PROFILE` picks the saved keys, and `ANTHROPIC_MODEL` pins Sonnet. Regions starting `eu-` use the `eu.` prefix, and `ap-` regions use `apac.`.

## Option B: OpenRouter with the lab's key

1. Add a `claude-or` command. It asks for the key each time you open a new terminal and never writes it to a file:
   ```bash
   cat >> ~/.bashrc <<'BASHRC'
   # LS1: Claude Code through OpenRouter (the key is asked for, never saved)
   claude-or() {
     if [ -z "${OPENROUTER_API_KEY:-}" ]; then
       read -rsp "Paste <your-key-from-the-lab-page> (hidden): " OPENROUTER_API_KEY; echo
       export OPENROUTER_API_KEY
     fi
     ANTHROPIC_BASE_URL=https://openrouter.ai/api \
     ANTHROPIC_AUTH_TOKEN="$OPENROUTER_API_KEY" \
     ANTHROPIC_API_KEY="" \
     CLAUDE_CONFIG_DIR="$HOME/.claude-or" \
     claude "$@"
   }
   BASHRC
   source ~/.bashrc
   ```
   Why each line: the base URL is `https://openrouter.ai/api`, **not** `/api/v1`. `ANTHROPIC_AUTH_TOKEN` carries your key. `ANTHROPIC_API_KEY` must be **explicitly empty**, or Claude Code tries to log in to Anthropic directly.
2. Start it and check it:
   ```bash
   cd ~/ls1-payments-lab && claude-or
   ```
   Type `/status`. You should see `Anthropic base URL: https://openrouter.ai/api`. Type `/model` and pick **Sonnet**. Then ask `say hi`.

> **If you see this error…**
> - *`claude-lab: command not found`:* run `source ~/.bashrc`, or open a new terminal.
> - *`Unable to locate credentials` / `The security token included in the request is invalid`:* the lab keys changed. Run `claude-lab`, then `/setup-bedrock`, and paste the current keys.
> - *`/setup-bedrock` says unknown command:* update Claude Code (`claude update`), or use the scripted alternative under Option A.
> - *`/status` shows a **Settings Error**:* `~/.claude-upgrad/settings.json` or the project's `.claude/settings.json` isn't valid JSON. Fix the file it names.
> - *`AccessDeniedException` … model:* the model isn't enabled in this lab account or region. Tell your instructor and try `/model` to pick another Sonnet.
> - *Claude opens a browser login page:* you started plain `claude`, or you picked the Anthropic account option. Quit (`/exit`), start `claude-lab`, and choose **3rd-party platform → Amazon Bedrock**.
> - *OpenRouter `401`:* the key was pasted wrongly. Open a new terminal and run `claude-or` again to re-enter it.
> - *OpenRouter `404`:* your base URL ends in `/v1`. It must be exactly `https://openrouter.ai/api`.

Next: [04-check-everything.md](04-check-everything.md)

<!-- Setup step 3: connect Claude Code to the lab's provider (Amazon Bedrock or OpenRouter). -->
# 3. Connect Claude Code

Time: about 5 minutes. Use **one** option: the one your lab page gives keys for. Copilot users skip this page.

> **Keys stay out of files you share.** Never paste a key into chat, into this repo, or into a commit. Everywhere below, `<your-key-from-the-lab-page>` means *you* paste your own value at a prompt.

## Option A: Amazon Bedrock with the AWS lab's keys

1. Open the lab's **Access Details** page (not on a shared screen) and keep it beside the terminal.
2. Save the keys into a named AWS profile:
   ```bash
   aws configure --profile upgrad-lab
   ```
   Answer the four questions:
   ```
   AWS Access Key ID [None]: <your-key-from-the-lab-page>
   AWS Secret Access Key [None]: <your-secret-from-the-lab-page>
   Default region name [None]: <region-from-the-lab-page, e.g. us-east-1>
   Default output format [None]: json
   ```
   No `aws` command? Install it with `sudo snap install aws-cli --classic`.
3. Add a `claude-lab` command to your shell. Copy and paste this whole block:
   ```bash
   cat >> ~/.bashrc <<'BASHRC'
   # LS1: Claude Code on Amazon Bedrock with the lab's AWS profile
   claude-lab() {
     CLAUDE_CODE_USE_BEDROCK=1 \
     AWS_PROFILE=upgrad-lab \
     CLAUDE_CONFIG_DIR="$HOME/.claude-lab" \
     ANTHROPIC_MODEL='us.anthropic.claude-sonnet-4-6' \
     claude "$@"
   }
   BASHRC
   source ~/.bashrc
   ```
   Why each line: `CLAUDE_CODE_USE_BEDROCK=1` sends Claude Code to Bedrock. `AWS_PROFILE` picks the keys you just saved. `CLAUDE_CONFIG_DIR` keeps this setup separate from any personal Claude login. `ANTHROPIC_MODEL` pins **Sonnet**, which is cheaper than the Opus default.
   If your lab region starts with `eu-` or `ap-`, change the `us.` prefix to `eu.` or `apac.`.
4. Start it in the project folder and run the Bedrock setup once:
   ```bash
   cd ~/ls1-payments-lab && claude-lab
   ```
   Inside Claude Code, type the whole command (it may not appear in the menu):
   ```
   /setup-bedrock
   ```
   Choose **AWS profile** → `upgrad-lab`. When it asks about models, pick a **Sonnet** model.
5. Check it: type `/status`. You should see Amazon Bedrock as the provider and a Sonnet model. Then ask `say hi` to check it answers.

> **Keys can change when the lab restarts.** If Claude worked yesterday and now says *credentials expired* or *security token invalid*, get the new keys from the lab page and run step 2 again.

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
> - *`Unable to locate credentials` / `The security token included in the request is invalid`:* redo Option A step 2 with the current keys from the lab page.
> - *`AccessDeniedException` … model:* the model isn't enabled in this lab account or region. Tell your instructor and try `/model` to pick another Sonnet.
> - *Claude opens a browser login page:* you started plain `claude`. Quit (`/exit`) and use `claude-lab` or `claude-or`.
> - *OpenRouter `401`:* the key was pasted wrongly. Open a new terminal and run `claude-or` again to re-enter it.
> - *OpenRouter `404`:* your base URL ends in `/v1`. It must be exactly `https://openrouter.ai/api`.

Next: [04-check-everything.md](04-check-everything.md)

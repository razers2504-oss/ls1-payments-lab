<!-- Start here: which lab is for what, the no-paste quick path, how the pieces connect, and extra notes. -->
# Lab setup: start here

- **Ubuntu with Claude Comp** is **your workspace**: an Ubuntu desktop in your browser, where you clone the repo and do the lab. Guide: [ubuntu-lab.md](ubuntu-lab.md)
- **AWS account with Claude** is **Claude through Amazon Bedrock**: keys and a budget, no desktop. Guide: [aws-lab.md](aws-lab.md)

Your instructor tells you which connection option the class uses: **A** (the Ubuntu lab's OpenRouter key) or **B** (Bedrock with the AWS lab's keys).

## Quick path: no paste needed

1. Start the Ubuntu lab and open **Web desktop**, then a terminal ([ubuntu-lab.md](ubuntu-lab.md), Step 1).
2. In the VM terminal, **type** this one line (your instructor gives you the repo URL):
   ```bash
   git clone <repo-url-from-your-instructor> && cd ls1-payments-lab && bash scripts/bootstrap.sh
   ```
   It installs whatever is missing (git, curl, Node 22, Claude Code), runs `npm install`, and adds the `claude-or` and `claude-lab` commands to `~/.bashrc`. It may ask for the VM password once (*View password* on the lab page). Expected last lines:
   ```
   ✓ Bootstrap finished. Next:
     1. Load the shortcuts:   source ~/.bashrc
   ```
   No git on the VM yet? Type `sudo apt-get update && sudo apt-get install -y git` first.
3. Load the commands:
   ```bash
   source ~/.bashrc
   ```
4. Connect Claude using **Option A or B** in [ubuntu-lab.md](ubuntu-lab.md), Step 3. Bootstrap has already added `claude-or` and `claude-lab`, so skip the "Add a … command" steps:
   - **Option A:** save the key, then run `claude-or` and `/status`. To save the key with a prompt, you can type `bash scripts/save-openrouter-key.sh` instead of the one-liner.
   - **Option B:** follow [aws-lab.md](aws-lab.md), Step 2.2 onwards, with `claude-lab`.
5. Check everything:
   ```bash
   npm run doctor
   ```
   Expected last line: `ALL GOOD — type READY in chat`

## How it fits together

```mermaid
flowchart LR
  L[Learner's laptop<br/>browser only] --> P[CloudLabs portal<br/>start, stop, keys, budgets]
  I[Instructor's laptop<br/>claude-lab] --> G[GitHub repo<br/>ls1-payments-lab]
  subgraph N[Nuvepro CloudLabs]
    P
    subgraph U[Ubuntu lab · Claude Comp · 10 h]
      W[Web desktop gateway] --> V[Ubuntu VM<br/>Claude Code + lab repo]
    end
    subgraph A[AWS lab · about $10 · 8 h]
      B[Amazon Bedrock] --> M[Claude models<br/>Sonnet pinned]
    end
  end
  P --> W
  G -- git clone --> V
  V -. option A .-> O[OpenRouter API<br/>lab key]
  V -. option B .-> B
  I -- claude-lab --> B
```

Your laptop only runs a browser: the portal starts the labs, and its web desktop gateway opens the Ubuntu VM, where you clone the repo and run Claude Code. From the VM, Claude Code reaches Claude either through OpenRouter with the lab key (option A) or through Amazon Bedrock in the AWS lab with Sonnet pinned (option B), which is also what the instructor uses from their own laptop.

## More notes

<a id="no-setup"></a>
### No setup? You can still do the lab
Setup problems should never cost you the session. Pick one:

- **Pair with someone** whose `npm run doctor` says ALL GOOD. Take turns: one person types, the other reads every line of the diff.
- **Use the ready-made AI refactor (no assistant needed).** The branch `lab/sample-ai-refactor` already has a refactor of `calculateFee` that an assistant wrote. You do the part that matters most: review, correct, record and merge. You need only Node, npm and git:
  ```bash
  cd ~/ls1-payments-lab
  git switch lab/sample-ai-refactor
  git switch -c refactor/calculate-fee
  npm run check
  npm run reconcile
  ```
  Expected: `check` is **green**, and `reconcile` is **not**:
  ```
  reconcile: 1995 / 2000 rows match
    first 5 of 5 mismatches:
    txn amount tier expected got
    TXN-00003 5800 ENTERPRISE 15 14
    ...
  ```
  Then follow **LAB.md → Independent build** from step 1 (`git diff main`).
  - *`fatal: invalid reference: lab/sample-ai-refactor`:* run `git fetch origin`, then switch again.
  - *`Your local changes would be overwritten`:* run `git stash`, switch, and `git stash pop` later.

### GitHub Copilot users
Still run `bootstrap.sh`, because you need Node 22. It's fine if Claude Code doesn't install. Wherever the lab says `CLAUDE.md`, write `.github/copilot-instructions.md` instead, and use Copilot Chat in **Agent** mode. Sign in to GitHub yourself, with your own account.

### Your own Windows laptop (optional)
```powershell
winget install --id Git.Git -e
winget install --id OpenJS.NodeJS.LTS -e
irm https://claude.ai/install.ps1 | iex
```
Then open **Git Bash** (installed with Git), clone the repo, and run `npm install` and `bash scripts/install-shortcuts.sh` yourself. `bootstrap.sh` targets Ubuntu, and `npm run doctor` is a bash script.

### Scripted Bedrock setup: extras
- No `aws` command? Install it with `sudo snap install aws-cli --classic`.
- Inference-profile IDs start with `us.` in `us-` regions, `eu.` in `eu-` regions and `apac.` in `ap-` regions.

### More errors
| You see | What to do |
| --- | --- |
| `E: Could not get lock /var/lib/dpkg/lock` | Another install is running. Wait a minute, then rerun `bash scripts/bootstrap.sh`. |
| `EACCES` from npm | Don't use `sudo npm`. Run `source ~/.nvm/nvm.sh && nvm use 22`, then try again. |
| npm prints `allow-scripts … esbuild` | A harmless npm 11 warning. Ignore it. |
| `claude-or` / `claude-lab: command not found` | Run `source ~/.bashrc`. If they're still missing: `bash scripts/install-shortcuts.sh`, then `source ~/.bashrc`. |
| OpenRouter `404` | The base URL ends in `/v1`. It must be exactly `https://openrouter.ai/api`; `claude-or` sets it correctly. |
| `/status` shows a **Settings Error** | A settings file isn't valid JSON (`~/.claude-upgrad/settings.json` or the project's `.claude/settings.json`). Fix the file it names. |
| A browser login page opens | You started plain `claude`. Quit with `/exit` and start `claude-or` or `claude-lab`. |
| `AccessDeniedException` for a model | The model isn't enabled in this lab account or region. Tell your instructor. |
| `/setup-bedrock` is an unknown command | Update Claude Code with `claude update`, or use the scripted setup in [aws-lab.md](aws-lab.md). |

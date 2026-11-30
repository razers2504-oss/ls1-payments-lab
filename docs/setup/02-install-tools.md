<!-- Setup step 2: install git, curl, Node 22 and Claude Code with one script. -->
# 2. Install the tools

Time: about 5–10 minutes.

## Ubuntu lab (most people)

1. Get the project:
   ```bash
   cd ~ && git clone <repo-url-from-your-instructor> ls1-payments-lab && cd ls1-payments-lab
   ```
   No git yet? Run `sudo apt-get update && sudo apt-get install -y git` first.
2. Run the setup script:
   ```bash
   bash scripts/setup-ubuntu.sh
   ```
   It installs **only what is missing**:
   - **git** and **curl** with `apt` (the only step that may ask for your password);
   - **Node 22** with [nvm](https://github.com/nvm-sh/nvm), into your home folder. No `sudo` for Node;
   - **Claude Code** with the official installer (`curl -fsSL https://claude.ai/install.sh | bash`). If that fails, it falls back to `npm install -g @anthropic-ai/claude-code`.

   Expected output ends with:
   ```
   == Summary ==
   ✓ git
   ✓ curl
   ✓ node
   ✓ npm
   ✓ claude
   ```
3. **Close the terminal and open a new one** so the new `PATH` applies. Then:
   ```bash
   cd ~/ls1-payments-lab && node -v && claude --version
   ```
   Expected: `v22.x.x` (or higher) and a Claude Code version number.

> **If you see this error…**
> - *`node: command not found` after the script:* open a **new** terminal, or run `source ~/.nvm/nvm.sh`.
> - *`claude: command not found`:* run `export PATH="$HOME/.local/bin:$PATH"`, then try again.
> - *`E: Could not get lock /var/lib/dpkg/lock`:* another install is running. Wait one minute and rerun the script.
> - *`EACCES` from npm:* don't use `sudo npm`. Your Node should come from nvm. Run `source ~/.nvm/nvm.sh && nvm use 22`.
> - *npm prints `allow-scripts … esbuild`:* that's a harmless npm 11 warning. Ignore it.

## Using GitHub Copilot instead
1. Open **VS Code** (install it from the Ubuntu software app if it's missing).
2. Install the **GitHub Copilot** and **GitHub Copilot Chat** extensions.
3. Sign in to GitHub when VS Code asks. **You** do this, with your own account. Never ask anyone else to sign in for you.
4. Open the folder `~/ls1-payments-lab`. You still need Node 22, so run the setup script above anyway. It's fine if it can't install Claude Code.
5. In this course, wherever it says `CLAUDE.md`, Copilot users write `.github/copilot-instructions.md`, and you use Copilot Chat in **Agent** mode.

## Windows (your own laptop, PowerShell)
```powershell
winget install --id Git.Git -e
winget install --id OpenJS.NodeJS.LTS -e
irm https://claude.ai/install.ps1 | iex
```
Close PowerShell, open a new one, and check: `node -v` (must be 22 or higher), `git --version`, `claude --version`.
Run the project scripts from **Git Bash** (installed with Git), because `npm run doctor` is a bash script.

Next: [03-connect-claude.md](03-connect-claude.md) (Copilot users skip to [04-check-everything.md](04-check-everything.md))

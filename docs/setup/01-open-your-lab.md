<!-- Setup step 1: start the upGrad/Nuvepro cloud lab and open a terminal. -->
# 1. Open your lab

Time: about 5 minutes. Your lab is an Ubuntu desktop that runs in your browser.

1. Sign in to the **lab portal** with the link and login your programme sent you.
2. Find the LS1 lab and press **Start**. Wait until its status says **Running**. This can take 2–3 minutes.
3. Press **Web desktop**. An Ubuntu desktop opens in a new browser tab.
4. Open a terminal: click **Activities** (top left), type `terminal`, press Enter.
5. Check that the terminal works:
   ```bash
   echo hello && uname -s
   ```
   Expected output:
   ```
   hello
   Linux
   ```

## The 60-minute idle auto-stop
If you leave the lab idle for **60 minutes**, it stops by itself to save credits. Your files are normally kept.
To restart: go back to the lab portal, press **Start**, wait for **Running**, then **Web desktop** again. Open a new terminal and `cd` back into the project:
```bash
cd ~/ls1-payments-lab
```
> After a restart, the AWS keys on the lab page may be **new**. If Claude stops working, run `claude-lab`, type `/setup-bedrock` and paste the new keys (see [03-connect-claude.md](03-connect-claude.md)).

## ⚠️ Never show the Access Details page on screen
The lab's **Access Details** page shows **live keys**. Don't share your screen while it is open, don't screenshot it, and don't paste keys into chat, files or Git. If a key is shown by accident, tell your instructor and restart the lab to get new keys.

> **If you see this error…**
> - *"Lab is starting" for more than 5 minutes:* refresh the portal page once. If it's still stuck, tell your instructor.
> - *Web desktop is a black screen:* close that tab and press **Web desktop** again.
> - *Can't find Terminal:* right-click the desktop → **Open Terminal**.
> - *Lab stopped while you were working:* that's the idle auto-stop. Restart it as above.

Next: [02-install-tools.md](02-install-tools.md)

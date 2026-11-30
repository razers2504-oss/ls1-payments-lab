<!-- Setup step 5: what to do if your assistant setup doesn't work in time. -->
# 5. No setup? You can still do the whole lab

Setup problems should never cost you the session. Pick one:

## Option 1: pair with someone
Sit with (or share a screen with) someone whose `npm run doctor` says ALL GOOD. Take turns: one person types, the other reads every line of the diff.

## Option 2: use the ready-made AI refactor (no assistant needed)
The branch `lab/sample-ai-refactor` already contains a refactor of `calculateFee` that an assistant generated. Your job is the part that matters most: **review, correct, record and merge**.

You need only Node, npm and git:
```bash
cd ~/ls1-payments-lab
npm install
git switch lab/sample-ai-refactor
git switch -c refactor/calculate-fee
npm run check
npm run reconcile
```
Expected: `check` is **green**… and `reconcile` is **not**:
```
reconcile: 1995 / 2000 rows match
  first 5 of 5 mismatches:
  txn amount tier expected got
  TXN-00003 5800 ENTERPRISE 15 14
  ...
```
Now follow **LAB.md → Independent build**, starting at step 1 (`git diff main`), on the branch `refactor/calculate-fee`. Skip the context-file and delegate parts, or write the context file by hand for practice.

> **If you see this error…**
> - *`fatal: invalid reference: lab/sample-ai-refactor`:* run `git fetch origin` and then `git switch lab/sample-ai-refactor` again.
> - *`Your local changes would be overwritten`:* run `git stash`, switch, then `git stash pop` later. Or ask your instructor.

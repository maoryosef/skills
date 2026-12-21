---
name: running-a-stack-of-branches
description: >-
  Use when branches depend on each other (a stack): you restack them, say the stack is ready,
  open its pull requests, or handle a red check on one of them.
---

# Running a stack of branches

A **stack** is a chain of branches where each one is cut from the one below it, bottom on the base branch.
Every fix low in the stack moves every branch above it, so the cost of a fix grows with what is already open.
Keep the stack **cheap**: no pull requests until the code is finished.

## Steps

1. **Build with no pull request.** Each branch exists only as a branch. A worker pushes its branch and opens nothing.
2. **Review while cheap.** Run `/maor:review-loop` on each branch against the branch below it, bottom first, and fix every finding now. Done when every branch has a reviewer verdict on its current head.
3. **Restack by rebase.** After any fix, move the whole stack with one command from the top branch:
   `git rebase --update-refs <branch-below-the-fix> <top-branch>`. It moves every branch in between. A stack is always a straight line: no merge commit in it, ever.
4. **Check the stack is ready.** Run `scripts/stack-ready.sh --base origin/main --each '<typecheck command>' <bottom> ... <top>`. It fails on a merge commit, on a branch that is not on the tip of the one below, on a bottom that is behind the base, and on any single branch that fails the command. Say "ready" only after it prints `READY`.
5. **One CI run for the whole stack.** Open one draft pull request from the top branch into the base, named as a test run, and read its checks. Fix each red check in the branch that owns the file, restack (step 3), push, and repeat. Close that pull request when it is green.
6. **Open the pull requests, bottom to top,** each into the branch below it. Mark each ready as you open it, since marking it later restarts the review workflows. Then ask the developer for the one approval the bot reviewer needs.

## A red check after the pull requests are open

- **Lowest red first.** A failure low in the stack shows on every pull request above it. Read only the lowest red pull request, fix there, and the ones above clear with it.
- **Sort each failure** before you touch code: ours (a file the stack changes), inherited (red on the branch below), or outside (a file the stack does not change). Call a failure outside only after you find the same scenario red in a recent run of the base branch, or after it passes on the next run with no change.
- **One round per batch.** Collect every fix of the round, restack once, run `stack-ready.sh`, then push all branches in one command: `git push --force-with-lease origin <bottom> ... <top>`. One push per fix costs one CI round on every pull request above it.
- **Repeat before you push.** A browser or timing scenario you changed runs ten times in a row on the browser CI uses. Two local passes have gone red in CI's repeat rounds.
- **The base moved.** When a pull request that touches the stack's files merges to the base, restack on the base that day (step 3 with the base as the first argument), and run step 4 again before the developer merges.

## Before the developer merges

Run `stack-ready.sh` once more on the pushed branches. Then say which pull requests must land together: name each cut point where the base would hold half a feature, and what a build of it would do.

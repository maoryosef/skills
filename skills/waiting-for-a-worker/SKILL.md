---
name: waiting-for-a-worker
description: >-
  Use when you wait for a worker in another Paradev or Superset terminal to finish a task,
  a review loop or a push, before you read its result.
---

# Waiting for a worker

A worker is **idle** only when its screen shows no running turn, no background agent and no running shell, three reads in a row. `agents wait --until settled` returns while the worker's background reviewer or a long shell still runs, so its answer is not the end of the work.

Wait with the script, in the background, one per worker:

```bash
scripts/wait-worker.sh <workspace-id> <terminal-id> [max-minutes] [--until-push <branch>]
```

- It prints `IDLE after N minutes` or `STILL BUSY after N minutes`, then the last 30 lines of the screen.
- With `--until-push` it also prints whether the branch moved on the remote, so a worker that stopped without pushing shows at once.
- The default limit is 55 minutes, under the one-hour limit of a background command. On `STILL BUSY`, read the screen and start it again.

After it returns, the screen's last report is a claim: read the diff and run the check yourself before you pass it on.

When a wait depends on a click only the developer can make, such as an approval, say so once and stop: a watcher for the developer's own action only repeats the same status.

When a worker pushes to the PR for you, watch the PR's head and checks in their own background wait beside the wait on the worker, so a new push or an approval that waits on the user is reported when it happens; report it once, then stop.

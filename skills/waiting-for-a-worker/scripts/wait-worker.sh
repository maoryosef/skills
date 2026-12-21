#!/usr/bin/env bash
# Waits until a worker's terminal is truly idle, then prints its last lines.
# usage: wait-worker.sh <workspace-id> <terminal-id> [max-minutes] [--until-push <branch>]
set -uo pipefail

workspace=${1:?workspace id}
terminal=${2:?terminal id}
limit=${3:-55}
branch=
[ "${4:-}" = "--until-push" ] && branch=${5:?branch}

cli=paradev
command -v "$cli" >/dev/null || cli=superset

screen() { "$cli" terminals read --workspace "$workspace" --local --terminal "$terminal" --max-lines "${1:-40}" --json; }
busy() { screen 40 | grep -cE 'esc to interrupt|background agent|still running|◯ '; }

pushed_at_start=
[ -z "$branch" ] || pushed_at_start=$(git ls-remote origin "refs/heads/$branch" | cut -c1-40)

sleep 120
idle=0
minutes=2
while [ "$minutes" -lt "$limit" ] && [ "$idle" -lt 3 ]; do
  sleep 60
  minutes=$((minutes + 1))
  if [ "$(busy)" = 0 ]; then idle=$((idle + 1)); else idle=0; fi
done

if [ "$idle" -lt 3 ]; then
  echo "STILL BUSY after $minutes minutes"
else
  echo "IDLE after $minutes minutes"
fi
if [ -n "$branch" ]; then
  now=$(git ls-remote origin "refs/heads/$branch" | cut -c1-40)
  if [ "$now" = "$pushed_at_start" ]; then echo "NO PUSH to $branch"; else echo "PUSHED $branch ${now:0:10}"; fi
fi
screen 80 | python3 -c "import json,sys; lines=[l[:200] for l in json.load(sys.stdin)['text'].splitlines() if l.strip()]; print('\n'.join(lines[-30:]))"

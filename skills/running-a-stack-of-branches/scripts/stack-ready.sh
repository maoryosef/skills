#!/usr/bin/env bash
# Says whether a stack of branches can be reported ready. Exit 0: ready. Exit 1: each line says what is wrong.
# usage: stack-ready.sh [--base <ref>] [--each '<command>'] <bottom-branch> ... <top-branch>
set -uo pipefail

base=origin/main
each=
while [ $# -gt 0 ]; do
  case "$1" in
    --base) base=$2; shift 2 ;;
    --each) each=$2; shift 2 ;;
    -h|--help) sed -n 2,3p "$0"; exit 0 ;;
    *) break ;;
  esac
done
[ $# -ge 1 ] || { sed -n 3p "$0"; exit 2; }

problems=0
say() { echo "NOT READY: $*"; problems=$((problems + 1)); }

git fetch --quiet origin || say "git fetch failed, so the check ran on old refs"
git rev-parse --verify --quiet "$base" >/dev/null || { say "no ref $base"; exit 1; }

previous=$base
for branch in "$@"; do
  if ! git rev-parse --verify --quiet "$branch" >/dev/null; then
    say "no branch $branch"
    continue
  fi
  if ! git merge-base --is-ancestor "$previous" "$branch"; then
    say "$branch does not sit on the tip of $previous: restack it (git rebase --update-refs)"
  fi
  merges=$(git rev-list --merges --count "$previous..$branch")
  [ "$merges" = 0 ] || say "$branch holds $merges merge commit(s): rebuild it by rebase"
  [ "$(git rev-list --count "$previous..$branch")" != 0 ] || say "$branch adds no commit to $previous"
  remote=$(git rev-parse --verify --quiet "origin/$branch" || true)
  [ -z "$remote" ] || [ "$remote" = "$(git rev-parse "$branch")" ] || echo "note: $branch differs from origin/$branch (not pushed, or pushed by someone else)"
  previous=$branch
done

if [ -n "$each" ] && [ "$problems" = 0 ]; then
  tree=$(mktemp -d)
  git worktree add --quiet --detach "$tree" "$1" || { say "could not make a worktree for --each"; exit 1; }
  for branch in "$@"; do
    git -C "$tree" checkout --quiet --detach "$branch"
    if (cd "$tree" && bash -c "$each") >"$tree.log" 2>&1; then
      echo "ok: $branch: $each"
    else
      say "$branch fails: $each (last lines below)"
      tail -5 "$tree.log"
    fi
  done
  git worktree remove --force "$tree"
  rm -f "$tree.log"
fi

if [ "$problems" = 0 ]; then
  echo "READY: $# branch(es) in a straight line on $base ($(git rev-parse --short "$base")), no merge commits"
  exit 0
fi
exit 1

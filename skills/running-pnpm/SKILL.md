---
name: running-pnpm
description: Use when you run pnpm, or run tests, builds or node scripts in a new worktree or checkout, on this Mac.
metadata:
  accomplish_note: "Skill updated by Accomplish on behalf of Maor Yosef on 2026-11-29"
---
pnpm is not on PATH under fnm here, and each shell call starts fresh.
Run it as `env COREPACK_ENABLE_DOWNLOAD_PROMPT=0 corepack pnpm@<version> <args>`, with the version from the `packageManager` field of the project's package.json, or put the shim directory on PATH in the same command that calls pnpm.

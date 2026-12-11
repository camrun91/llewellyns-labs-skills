---
name: foundry-deploy
description: Safely sync or deploy a Foundry VTT module or system to a Foundry server over SSH/rsync. Verifies branch, HEAD, module.json version, and dry-run diff before touching the server.
---

# Foundry Deploy

Deploy Foundry VTT modules cleanly without accidentally syncing a stale branch,
shipping dev/test clutter, or losing track of what version is live on the
server.

## 1. Verify local source state BEFORE touching the server

Never rsync blindly from whatever branch happens to be checked out:

1. Check `git status --short`, current branch (`git branch --show-current`),
   and `git rev-parse --short HEAD`.
2. Fetch `origin` and compare the checked-out branch against `origin/main` (or
   the repo's default branch):
   - If the checked-out branch is **behind `main`** (or is an old feature
     branch while the user asked to push the latest/merged release), **stop and
     warn the user** before syncing. Show the branch, commit delta, and
     `module.json` version on both the checked-out branch and `main`.
   - If the user explicitly wants to deploy a specific feature/WIP branch for
     testing, confirm that branch name and version in your pre-flight note.
3. Read `module.json` (or `system.json`) and record the exact `id` and
   `version` being deployed.
4. Run the module's quick local sanity check (tests/build/JSON validation on
   `module.json`) if the repo has one.

## 2. Check the target path and run a dry-run first

1. Confirm the remote host/SSH connection and exact destination directory (for
   example `/path/to/foundry/modules/<module>` or a symlinked module repo
   path). Verify the remote path exists and inspect the currently deployed
   remote `module.json` version before overwriting.
2. Run `rsync` with `--dry-run --itemize-changes` first, excluding dev-only
   files that do not belong on the Foundry server:
   - Always exclude `.git/`, `node_modules/`, `.DS_Store`, `.env*`.
   - Exclude local dev/test directories unless `module.json` references them:
     `tests/`, `test/`, `tools/`, `docs/`, `coverage/`, `package.json`,
     `package-lock.json`, `pnpm-lock.yaml`, `tsconfig.json`, `vitest.config.*`.
3. Only pass `--delete` after checking the `--dry-run` output to make sure no
   server-side user data, packs, or symlinked assets would be wiped.

## 3. Sync and verify live state

1. Execute the `rsync` once the dry-run looks clean.
2. Read back the remote `module.json` (`version` and key newly added asset or
   script files) over SSH to prove the expected version actually landed at the
   symlink target Foundry reads.
3. Never restart the entire Foundry container/server unless the user asked or
   the change requires a server restart (for example, `module.json` manifest
   registration for a brand-new module).

## 4. Report clearly

Return a short receipt:

- **Source:** repo path, branch, commit SHA, and `module.json` version.
- **Destination:** remote host + path (and previous vs new remote version).
- **Excluded / deleted:** what dev paths were skipped and whether stale files
  were pruned.
- **Next step:** remind whether a Foundry browser refresh is sufficient or a
  Foundry server/world reload is needed to pick up `module.json` changes.

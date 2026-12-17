---
name: review-pr
description: Review someone else's pull request across your configured model families, verify every finding against live code, and draft a GitHub review on the user's behalf. Use when asked to review a PR or check a teammate's branch.
---

# Review PR

Run a thorough, multi-family code review on someone else's pull request without
posting noisy or unverified comments to GitHub.

> Use `review-pr` for **other people's PRs** (read-only audit + draft/post
> GitHub review). Use [council](../council/SKILL.md) when iterating on **your
> own** branch in a fix loop.

## 1. Inspect live PR state first

Before fanning out reviewers, gather the ground truth (read-only):

- `gh pr view <n> --json url,title,body,state,baseRefName,headRefName,headRefOid,mergeable,mergeStateStatus,statusCheckRollup,reviews,comments`
- Fetch `origin` and check real mergeability against `origin/<baseRefName>`
  with `git merge-tree --write-tree origin/<base> <head>` (exit 0 means clean;
  non-zero surfaces real conflicts, including rename and file/directory
  conflicts).
- Read linked Jira tickets or GitHub issues, existing review threads, and
  repo-specific review guides (`AGENTS.md`, `CLAUDE.md`, localization/API
  guardrails).
- Note any active CI failures, pending checks, or conflicts up front so
  reviewers do not waste time rediscovering them.

## 2. Fan out across your model families

In T3 Code, call `orchestrator_capabilities` once per thread and read
`~/.config/t3-pstack/models.md`:

1. Read the `interrogate reviewers` line (default 4-provider panel at `high`
   reasoning: `claudeAgent/claude-opus-5-5`, `codex/gpt-6.1-sol` or latest Sol,
   `cursor/grok-4.7`, and `antigravity/gemini-4-neon`).
2. Always include `antigravity/gemini-4-neon` (at its `thought_level` in
   `models.md`) and at least two distinct model families.
3. Launch read-only `delegate_task` children in parallel (`role: "review"`,
   `mode: "async"`, fresh `clientRequestId` per reviewer). If a delegate drops
   or returns a transient error (`resource_exhausted`, dropped connection),
   retry it once automatically (falling back from `cursor/grok-4.7` to
   `cursor/grok-4.6` on quota errors) or mark that provider unavailable and
   proceed with the remaining healthy providers.
4. **Stay quiet until the panel settles:** Do not post partial 1-of-4 or
   2-of-4 progress messages as individual delegates finish. Wait for all
   running reviewers to return (unless a provider failure blocks quorum), then
   verify findings and send one combined verdict.
5. Give each reviewer the PR URL, base/head SHAs, diff command, repo review
   rules, and this focus:
   - Real bugs, regressions, security/privacy leaks, broken callers, public API
     breaks, localization/guardrail violations, and mismatch with PR intent.
   - Distinguish **blockers** (must fix before merge) from **optional
     follow-ups** (non-blocking).
   - Skip style nits already handled by formatters/linters unless they hide a
     bug.

## 3. Synthesize and verify against the code

Never relay raw subagent claims blindly:

1. Verify every blocker and non-trivial finding yourself against the actual
   diff and surrounding source files (`file:line`). Drop false positives and
   hallucinations.
2. Weight findings confirmed by multiple model families higher; label
   single-reviewer findings clearly so the user knows the confidence level.
3. Note what was **not** run (for example, if no reviewer executed tests or a
   simulator build).

## 4. Report first, post only on approval

Present a concise summary to the user:

- **Combined verdict:** `APPROVE`, `COMMENT`, or `REQUEST_CHANGES`, with head
  SHA and merge/CI status.
- **Blockers:** verified issues with `file:line` and concrete fixes.
- **Optional follow-ups:** clearly separated, non-blocking items.
- **Dispatch ledger:** which models ran (and any that were unavailable).

**Do not post a GitHub review or comment until the user confirms**, unless the
user explicitly asked to post in their prompt (for example `"$review-pr 545 and post"`
or `"$review-pr 545 and approve if clean"`). When posting:

- Use [leaving-pr-comments](../leaving-pr-comments/SKILL.md) with multi-model
  attribution on behalf of the active GitHub user.
- If clearing a previous `CHANGES_REQUESTED` review on a re-review, submit an
  `APPROVE` review rather than a plain comment so GitHub clears the block.

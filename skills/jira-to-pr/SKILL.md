---
name: jira-to-pr
description: Trigger when given a Jira ticket link or key (such as PROJ-123) to validate, fix, or implement through to a ready PR. Validates before coding, checks repo ownership, and hands off via full-stop.
---

# Jira to PR

Take a Jira ticket (issue URL or key) from validation to a
reviewed, green, unmerged PR without blindly implementing already-fixed or
wrong-repo work.

## 1. Read the ticket first

Fetch the Jira ticket via the Atlassian / Jira MCP tool (title, description,
acceptance criteria, status, comments, linked issues, and PR links). If Jira
MCP is unavailable or returns an auth error, ask the user before guessing
requirements.

Restate the ticket goal in 1-2 sentences before inspecting code.

## 2. Validate before coding

Never assume the ticket is still open, reproducible, or owned by the current
repo:

1. **Check status and prior PRs:** Is the ticket already Done/Closed, or does a
   merged/open PR already solve it?
2. **Check ownership boundaries:** Verify the current repository actually owns
   the root cause. For example, generated or bot-owned localization files (such
   as `Localizable.xcstrings` in SDK repos) belong in the upstream localization
   repository, not hand-edited in the consuming SDK.
   If the fix belongs in another repo, report that clearly or apply it in the
   owning repo rather than patching a downstream artifact.
3. **Reproduce or prove the gap:**
   - For a bug: reproduce the failure on the target base branch first (test,
     compiler/tool warning, runtime/simulator check).
   - For a feature or parity ask: inspect existing code and any reference SDK
     implementation to confirm what is missing versus already shipped.

If the ticket is already resolved or invalid, stop and report the verified
evidence instead of opening a redundant PR.

## 3. Implement, prove, and review

Follow [full-stop](../full-stop/SKILL.md) (and `poteto-mode` if active):

1. Branch off the intended target base (`main`, `beta`, or a specified
   `feature/*` branch — never assume `main`).
2. Make the smallest root-cause change that satisfies the acceptance criteria.
3. Prove the change against the original reproduction and the repo's CI gates
   (tests/coverage, lint, typecheck, public API snapshots, protected-file
   guards, or simulator/preview checks).
4. Run `/deslop` if available, then run cross-family independent review
   honoring `~/.config/t3-pstack/models.md` and your `antigravity/gemini-4-neon`
   review panel rule (`sol-loop` + Neon for focused fixes, or `council` for
   larger/riskier changes).

## 4. File and babysit (no auto-merge)

1. File the PR with [file-pr](../file-pr/SKILL.md):
   - Honor repo Conventional Commit title checks and include the ticket key in
     the repo's format (for example `fix(ui): ... (PROJ-123)`).
   - Link the Jira ticket URL in the opening problem statement.
2. Babysit through CI and review bots (Greptile, Devin Review) with
   [babysit-pr](../babysit-pr/SKILL.md) until the PR passes the merge gate,
   then stop unmerged per `full-stop`.
3. **Jira updates:** Do not change Jira ticket status or post Jira comments
   unless the user asked you to. When reporting back, offer the ready PR link
   and a one-line Jira update if helpful.

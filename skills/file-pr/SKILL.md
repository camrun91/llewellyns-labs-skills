---
name: file-pr
description: File a concise pull request. Use when the user asks to file, open, or create a PR.
---

# File PR

Before filing, check whether a PR for this branch already exists. Resolve the
intended target base branch (`origin/<target>` — e.g. `beta`, `feature/*`, or
the repo's default branch; do not assume `origin/main` when working against a
feature or release branch). Review the diff locally against that base to make
sure its contents match the goal.

If `/deslop` is available (especially in `poteto-mode`), run it over the diff
before committing. Verify that no protected or automation-owned files (such as
bot-managed `Localizable.xcstrings` catalogs) were edited by mistake.

PR titles usually become commit messages, and some repos enforce Conventional
Commits via CI (`Check PR Title`, `Lint Commit Messages`). Look at recently
merged PRs, Git history, and CI workflows for examples. Follow the repo's
format (for example `feat(scope): ...` or `fix(scope): ... (PROJ-123)` when
linked to a Jira ticket), while keeping the subject focused on user impact
rather than mechanism:

BAD

> ❌ perf(server): negotiate permessage-deflate on the websocket

GOOD

> ✅ perf(server): cut websocket frame size by 70%+ with gzipping

Open the description with a simple explanation of the problem based on the
user's original prompt (linking the Jira ticket or GitHub issue if
there is one), then briefly explain the solution. Do not lead with an
implementation inventory:

BAD

> ❌ Removed implicit workspace carry-over from every "new thread" entry point (cmd+n / cmd+shift+o, sidebar v1/v2 buttons, command palette). New threads inherit only the project from context; branch, worktree, and env mode always come from the configured defaults. Deleted buildContextualThreadOptions, startNewThreadInProjectFromContext, and the v1 sidebar's seed-context machinery.

GOOD

> ✅ My "new worktree" default was ignored when starting new threads on existing worktrees. Super unintuitive. Now your preferences always apply.

Include a brief Verification section stating how you proved the change (repro
command output, temporary test run before cleanup, scenario run, or
before/after captures). When screenshots or recordings were captured for the
PR, embed them directly in the PR description (or a follow-up PR comment) rather
than leaving local paths only in chat. When no permanent test cleared the repo's
bar, write `Tests kept: none` and show the proof instead.

End the description with the model name and harness that made the changes, for
example `Created with <model> in <harness>.` Include subagent models that wrote
part of the change. Use the human-readable model name reported by the harness,
runtime info, or model catalog rather than a raw slug. Treat models reported by
the harness as public by default; do not omit or replace a known model name
because it is newer than your training cutoff or unfamiliar. Use the harness
name alone only when the harness does not expose a model identity, and never
substitute another model's name.

Before submission, check the title, description, quotes, and attachments for
secrets and private details.

Open a real PR rather than a draft so CI and review bots run, targeting the
resolved base branch (`--base <target>`). If `gh pr create` fails because the
GraphQL rate limit is used up, open it through REST with
`gh api repos/<owner>/<repo>/pulls -f title=... -f head=... -f base=... -F body=@<file>`.
If the user also asked to babysit it, continue with the `babysit-pr` skill.

Do not post a follow-up PR comment unless it serves the user's request. When a
comment is needed, use the `leaving-pr-comments` skill.

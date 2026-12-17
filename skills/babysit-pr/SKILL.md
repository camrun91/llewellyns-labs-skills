---
name: babysit-pr
description: Monitor a pull request through review and CI. Use when the user asks to monitor, watch, or babysit a PR.
---

# Babysit PR

Many repos have AI review bots (such as Greptile and Devin Review). They're
helpful, even if they are not always right.

## Waiting

Never write your own watcher, polling loop, or `sleep` loop. Use one watcher
per PR: `watch_pull_request` in T3 Code, `pr-wait` everywhere else. Never run
both on the same PR. Every watcher on a GitHub account shares one rate limit.

### In T3 Code: `watch_pull_request`

Handle the existing checks and comments first. Then call
`watch_pull_request` and end your turn. T3 Code wakes you with a message when
a check fails, the required checks pass, someone comments or reviews, or the
branch conflicts.

- **Only the thread that owns the PR watches it.** If you are a delegated
  child task (a reviewer, a Sol round, any `delegate_task` child), never call
  `watch_pull_request`. The parent owns the PR. Do not watch PRs you are not
  working on.
- **A wake is news, not a merge decision.** Check the merge gate yourself.
- **Unwatch when you hand off.** A watched thread stays in Working and out of
  the user's inbox. When you stop (ready, blocked, or asking the user a question),
  call `unwatch_pull_request` first. A merge or close ends the watch on its
  own.
- **"Stopped watching, could not read it"** usually means GitHub's rate limit
  is used up. Run `gh api rate_limit --jq .resources.graphql` before you
  watch again. If `remaining` is near 0, wait for `reset` with one background
  command, then watch again. Never watch again in a tight loop.

### Everywhere else: `pr-wait`

Wait with `scripts/pr-wait` from this skill's directory (use its absolute
path).

```bash
pr-wait <pr> [--repo owner/name] [--until ready|green|any-change]
```

It prints one line per real event. It exits 0 when the `--until` condition is
met or the PR merges, 1 when it needs you (a required check failed, conflicts,
unresolved threads, PR closed), and 2 on bad input.

- `ready` (default): required checks green, all seen gating review bots
  (Greptile, Devin Review, or Macroscope) finished on the head (at least one
  reviewed), and no unresolved threads. Use this on repos with Greptile,
  Devin Review, or Macroscope configured.
- `green`: required checks only. **Use this on personal or OSS repos that have
  no Greptile, Devin Review, or Macroscope** (such as standalone or Foundry
  module repos), otherwise `ready` waits forever for a bot that isn't installed.
- `any-change`: exit on the first event.

In Claude Code, run it with the Monitor tool (`timeout_ms: 3600000`), so each
line wakes you. Without a monitor, run it as one long command. It ends on its
own.

Start it again after you push, after you handle an exit 1, and after a resume.
It remembers what it already reported, so nothing that arrived in between is
lost. If it says another pid already watches the PR, do not start a second one.
Kill the old one only if its events do not reach you.

With either watcher: when an event needs no action, end your turn without a
message. Never post or say "still waiting".

## GitHub rate limits

`gh pr create`, `gh pr view`, and `gh pr checks` use GraphQL. When GraphQL is
used up, the REST limit is separate and usually still has room. Use
`gh api repos/<owner>/<repo>/pulls/<n>` to read a PR, and
`gh api repos/<owner>/<repo>/commits/<sha>/check-runs` for checks.

## Reviews and CI

Only act on checks and comments newer than the latest push. Verify every bot
finding (Greptile, Devin Review, Macroscope, CodeRabbit) against the source
before changing code. Fix real findings and CI failures, distinguish
repository failures from infrastructure flakes, and reply with a written reason
when dismissing false positives.

### Who makes the fix on a PR wake

The parent thread owns the PR lifecycle (`watch_pull_request`, triaging
comments, posting replies via `leaving-pr-comments`, and pushing). Do **not**
let the parent silently take over substantive code changes just because it
received the PR wake:

- **Mechanical / trivial only → fix in-thread:** formatting/Prettier, lint
  nits, typos, minor doc wording tweaks, lockfile/snapshot regeneration, or
  dismissing false positives.
- **Any behavior, logic, API, failing-test, or substantive reviewer fix →
  re-enter `poteto-mode` and delegate per `~/.config/t3-pstack/models.md`:**
  call `orchestrator_capabilities` if needed, delegate the implementation fix
  via `delegate_task` to the configured role (`bug-fix` or
  `feature, refactoring`), prove the fix, and run a cross-family independent
  review on the behavior change before pushing. Then push from the parent
  thread and resume `watch_pull_request`.

Watch for repo-specific CI gates — for example `Check PR Title`,
`Lint Commit Messages`, `Check Public API`, `Check Protected Localization Files`,
`Locale parity`, and `Run Tests with Coverage` — and fix them at the root
cause rather than bypassing them.

If the repo has `.macroscope/check-run-agents/*.md`, read those rules before you
reply to a Macroscope finding. Its findings cite them.

CodeRabbit is advisory. Treat its findings like any other finding, but never
wait for it and never hold a merge for it.

If a review bot leaves feedback you believe is not worth addressing, reply with
a written reason and resolve the comment. Use the `leaving-pr-comments` skill
for every comment posted on the user's behalf.

When a human reviewer previously submitted `CHANGES_REQUESTED` and you have
fixed, pushed, replied to, and verified green CI for every blocking thread they
raised, automatically re-request their review (`gh pr edit <n> --add-reviewer <login>`
or the REST review-request endpoint) so the PR does not sit stuck on "Changes
requested". Do not add brand-new human reviewers who were never on the PR
unless the user asks.

Screenshots and videos help as well — when you capture visual proof for an
active PR (or when requested in a PR thread), attach or embed it directly on
the PR (description or comment) rather than leaving local paths only in chat.

Keep the PR at the size the user's goal needs. Review loops tend to grow a
PR one cheap-looking fix at a time. Fix real bugs in the intended case.
Prove each fix before pushing, and commit a new test only if it clears the
repo's testing/coverage bar (do not add a test by default for every
review-round fix). Decline the rest with a written reason (citing the repo's
testing bar when declining test asks), and list them as follow-ups: unneeded
tests, guards for edge cases that do not matter, extra integration or
compatibility, and small performance costs. Prefer the fix that deletes or
narrows code.

## Base branch and merging

Keep an eye on changes to the PR's actual base branch (often `main`, but
sometimes `beta` or a `feature/*` branch). `pr-wait` reports when new base
commits touch this PR's files, and when the PR becomes BEHIND or DIRTY.
`watch_pull_request` reports conflicts only, so check for BEHIND yourself
before you call the PR ready.

- **Rebasing:** Rebase with `--force-with-lease` when running under
  `full-stop`, `full-send`, `modernize`, or when the user explicitly authorized
  rebasing. In standalone babysit mode on a shared feature branch (or when
  following `poteto-mode`'s no-rebase babysit rule), report the conflict or
  stale base and ask before force-pushing.
- If an overlapping PR makes this one obsolete, stop monitoring, report it to
  the user, and ask before closing the PR unless closure was explicitly
  authorized.

If nothing has changed, stay quiet rather than posting filler comments. Stop
when `pr-wait` exits 0, or in T3 Code when the merge gate passes on the latest
head. Merge only when the user explicitly requested it (and human approval
gates allow it); otherwise report that the PR is ready. Right before a merge,
run `git fetch` and check the PR again. Never merge when it is BEHIND or DIRTY,
or when base commits that landed after the last green run touch this PR's
files. Rebase, push, and wait for green again.

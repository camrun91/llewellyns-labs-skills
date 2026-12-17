---
name: full-stop
description: Trigger this if the user says 'full stop' (even as a closing "Full stop." that reads like emphasis), or asks to "take it all the way to a submitted/ready PR". Default autonomous PR workflow without merging.
---

# Full Stop

Do the same work as `full-send`, but stop with the PR ready for human review
and merge. Never merge it. This is the default autonomous PR workflow for team,
client, and external OSS repos.

Read [full-send](../full-send/SKILL.md) and follow its workflow, proof rules,
cross-family review, `/deslop`, filing, and babysitting steps. **Default to
`poteto-mode` and issue validation:** when the user triggers `full-stop` on a
Jira ticket, GitHub issue, or task, validate the ticket/issue against the live
codebase first and run the implementation and cross-family review through
`poteto-mode` (`~/.config/t3-pstack/models.md`) without requiring the user to
name `$poteto-mode` separately. An explicit "full stop" (or "take it all the
way to a submitted/ready PR") request authorizes that work without a separate
"full send" request. That includes full-send's testing permission. A "full
stop" request is the permission for the test methods Proof needs, even when a
project file says to ask first, for example before computer use, simulators
(`device_*`), or browser checks (`preview_*`). Use those methods directly. Its
merge permission does not apply. The overrides below take precedence.

## No merging

You may commit, push, rebase, fix conflicts, and use `--force-with-lease` on
this task's branch. Never merge, enable auto-merge, enter a merge queue, push
to the target/default branch, bypass branch protection, or delegate those
actions.

Disable existing auto-merge and remove the PR from any merge queue before
work begins; check again before each push. Report these changes. If you
cannot prevent automatic merging, report the blocker before proceeding.

## Target branch and team workflow

- Preserve the intended target base branch (`beta`, `feature/*`, or the
  repo's default branch). Never retarget a PR to `main` unless asked.
- If the task came from a Jira ticket, preserve the ticket key and link
  in the PR title/description per the repo's conventions.
- **Initial review requests stay manual:** Do not request review from human
  teammates on a brand-new PR unless the user asked you to (they will review
  the handoff or tell you who to ping).
- **Auto-re-request after addressing `CHANGES_REQUESTED`:** If a human reviewer
  has already reviewed the PR with `CHANGES_REQUESTED`, automatically
  re-request their review (for example `gh pr edit <n> --add-reviewer <login>`)
  once every blocking comment is fixed, pushed, replied to, and CI is green on
  the new head.
- **Pause before filing a knowingly red PR:** If a new check or validation rule
  you are adding fails on existing repository or upstream-managed data, pause
  and ask the user whether existing items should warn vs. fail or be fixed
  upstream before opening a permanently red PR.

## WIP on pushback

If the PR is open and the user pushes back in any way (disagrees with the
approach, asks for changes, flags an issue, or questions the diff), mark the
PR as WIP immediately before you investigate, edit code, or reply:

1. Convert the PR to a draft (`gh pr ready --undo` or your PR tool's draft
   action) if it is not already a draft, and add a `WIP:` prefix to the title
   if it does not already have one.
2. Confirm auto-merge is off and the PR is not in a merge queue.
3. If the PR is already merged or closed, stop and report that immediately.
4. If you cannot convert the PR to a draft, still add the `WIP:` prefix,
   disable auto-merge, and warn the user that the PR is still mergeable.

Report when you mark the PR as WIP or ready again. Keep the PR in draft with
the `WIP:` prefix while you discuss or iterate. For any non-trivial behavior,
logic, or architectural change triggered by pushback or PR review comments,
re-enter `poteto-mode` and delegate the code edit via `delegate_task` per
`~/.config/t3-pstack/models.md` (with cross-family independent re-review)
rather than having the parent watcher freelance the fix in-thread; keep only
mechanical tweaks in-thread. When the pushback is resolved and the updated
commits are pushed, remove the `WIP:` prefix and mark the PR ready for review
(`gh pr ready` or your PR tool's ready action) so CI and review bots run on
the new head before you stop at the gate. If you hand back with an open
question or unresolved pushback, leave the PR as a draft with the `WIP:`
prefix.

## Stop at the gate

Use full-send's merge gate as the readiness check. Replace its merge and
final report steps with a handoff. Proof and review must cover the final diff;
recheck behavior changes and meaningful conflict fixes before handoff.

Fetch the target branch and check the live PR's head, base, checks, reviews,
and mergeability. Confirm it is open and not set to merge without the user. If
someone else merged it, report that instead.

- **Ready to merge:** the merge gate passes, and the PR is not a draft or
  marked `WIP:`. Leave the PR open and unmerged.
- **Waiting for required approval:** only human approval remains, and the PR
  is not a draft or marked `WIP:`. Confirm that this is the actual blocker.
- **Blocked:** explain what prevents readiness, what you tried, and what is
  needed. Keep the PR in draft with `WIP:` if pushback is unresolved. Follow
  full-send's rules for asking the user.

In T3 Code, call `unwatch_pull_request` before the handoff or a question.
Report the PR link, final head, target base, verdict, proof, reviewer outcome
(including which models reviewed it), and remaining risks. State whether the PR
is still open and unmerged, and whether it is in draft/WIP.

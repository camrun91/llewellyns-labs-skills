---
name: full-send
description: Trigger this if the user says 'full send'. Takes a change autonomously to a merged PR when merging is authorized (falls back to full-stop on team repos requiring human approval).
---

# Full Send

If the user triggered this, it's because they are not watching this thread, and
they want you to complete the work end-to-end autonomously. Your updates and
your final message go unread until long after you stop. You own the work from
its current state to a merged PR (subject to the team-repo safety guard below).

If the user did not explicitly request "full send" in some clear way, do not
assume full autonomy. If they did, everything below applies.

The user grants you permission to:

- Merge the PR once the merge gate passes, **only** on solo/personal repos
  you own or when the user explicitly authorized merging on a shared repo
  and required human approvals are already satisfied.
- Force-push the PR's own branch with `--force-with-lease` after a rebase.
- Use the test methods that Proof needs, without asking first.

## Team and external repo safety guard

On shared team, client, or external OSS repos where teammates or maintainers
review before merge, **do not merge unless the user explicitly authorized
merging that PR AND all required human approvals are present.** If human review is still required or unapproved, follow
[full-stop](../full-stop/SKILL.md)'s "Stop at the gate" handoff instead of
merging. Never bypass branch protection or ignore human-review requirements.

## Testing permission

A "full send" request is the permission. If a project file or other
instruction says to ask before a test method, or to leave testing to the
user, this request replaces that rule for this task.

That includes ask-first rules for computer use, browser automation (`preview_*`),
simulators and devices (`device_*`), running the app or a dev server,
screenshots, and visual checks. Use the method that gives direct proof. List it
in the report.

Rules about how to test still apply. Follow rules that name the correct
command, fixture, or check (and T3 Code's `preview_*` / `device_*` rules). This
permission only removes the ask-first or leave-it-to-the-user step. It does not
override a repo's keep bar for permanent CI tests. If a preferred method cannot
prove the change, use a gated method under this permission.

It covers only the tests needed for this task. It does not add permission
for the steps under "Asking the user", such as production changes or data
deletion. It also does not bypass a harness or system approval prompt if
one appears.

## Steps

1. **Finish the change.** Complete the goal from the user's request with the
   smallest change that works. Fix the case that happened, not every case
   that could. If you are on the target/default branch, create a branch first.
   Respect any specified target base branch (`beta`, `feature/*`, etc.) rather
   than assuming `main`.
2. **Prove it.** Get proof for every change you made. See "Proof".
3. **Clean up & get independent feedback.**
   - Run `/deslop` over the diff before filing if available.
   - Verify the change with cross-family review honoring
     `~/.config/t3-pstack/models.md` and your Gemini 4 Neon review rule: use
     `council` for multi-file, architectural, or risky changes, or `sol-loop`
     (with its cross-family guard and Gemini 4 Neon pairing in `poteto-mode`)
     for focused fixes.
4. **File the PR** with the `file-pr` skill. Rebase onto the latest target base
   branch first. Preserve Conventional Commit titles and issue/Jira links
   when applicable. Include a brief Verification note showing how you proved
   the change (`Tests kept: none` is fine when no permanent test cleared the
   bar).
5. **Babysit the PR** with the `babysit-pr` skill. Fix real findings and CI
   failures. Get proof for each fix before you push it.
6. **Merge** when the merge gate passes and merging is permitted under the
   team-repo safety guard above. Otherwise stop at the gate per `full-stop`.
7. **Report** in your final message: the PR link, the merge commit (or unmerged
   ready status), your proof, which models reviewed it, and each decision you
   made for the user.

Stay active from step 1 to step 7. If you end your turn while checks or bots are
pending, the work stops, because nobody will prompt you again. Wait with the
watcher from `babysit-pr`, so something wakes you when the PR changes. In T3
Code that is `watch_pull_request`. If you stop before the merge, call
`unwatch_pull_request` first.

## Proof

Proof is evidence you observed yourself in this session: command output, a
reproduction, a screenshot. Use the most direct proof the change allows:

- Reproduce the original failure, apply the fix, then watch the same
  reproduction pass.
- Run the checks that the repo's CI runs (typecheck, lint, formatting, public
  API checks, protected-file guards, tests/coverage).
- Proof is not automatically a permanent CI test. A temporary test that fails
  before the fix and passes after is valid proof; delete it before committing
  unless it clears the repo's testing/coverage bar (or, if the repo has none,
  guards a realistic user-facing regression that types, lint, and existing tests
  miss). Record ephemeral proof in the PR Verification note (`Tests kept: none`
  is fine).
- For UI and runtime behavior, run the app and look at the change (`preview_*`
  for web, `device_*` for iOS/Android simulators). Green mocked tests do not
  prove that the user experience works. Attach screenshots to the PR when they
  help and you have a way to upload them.

When you cannot find a way to prove a change, you do not have full confidence.
Ask the user.

## Merge gate

Full confidence means all of these are true on the latest commit:

- Your proof covers every change in the diff.
- Cross-family independent review passed on the latest behavior diff.
- Required checks are green.
- Installed review bots (such as Greptile or Devin Review) have finished, and
  each finding is fixed or dismissed with a written reason.
- Required human approvals are present (on repos that require them), and no
  human review still requests changes.
- The branch is up to date with the target base branch, and GitHub reports it
  as mergeable.

Merge with the method the repo uses. Check the allowed methods and recent merged
PRs. If the repo uses a merge queue or auto-merge, stay until GitHub reports the
PR as merged. Merge through branch protection as configured. Never use `--admin`
or other bypasses.

## Asking the user

A question in a normal message goes unseen, and the thread looks done. To ask
the user something, use the harness's question tool so the thread shows that
it is waiting: `ask_question` in Antigravity, `AskUserQuestion` in Claude Code,
`request_user_input` in Codex, or the question tool your harness has. Put all
the context in the question: the PR link, what blocks you, and the options with
your recommendation first.

Ask only when you cannot continue alone:

- You cannot prove the change.
- The merge gate cannot pass, and you cannot fix that yourself.
- The next step is outside the grant above: deleting data, touching production,
  changing things outside the repo, closing a PR, merging on a team repo
  without authorization, or force-pushing any other branch.
- The goal is ambiguous in a way that changes the result.
- Another PR makes this one obsolete.

Decide everything else yourself with sensible defaults, and list those decisions
in the report.

If no question tool is available, or the tool returns no answer, take the safe
path: leave the PR open and unmerged, and start your final message with the
question.

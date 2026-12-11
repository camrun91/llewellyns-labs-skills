---
name: council
description: Trigger this if the user says 'council'. Runs a multi-provider review loop using your configured pstack/T3 model panel (Claude Opus, GPT Sol, Grok, and Gemini 4 Neon).
---

# Council

Before an audit, address outstanding PR comments, fix known issues, and run
relevant checks. Give council the updated implementation; do not defer known
fixes until reviews return. If the user wants to discard the implementation
and explore new ideas, skip fixes to code being replaced.

## Panel selection

Bring in delegates from distinct model families and providers at your
configured reasoning level (default `high`, matching your `medium` pstack
budget):

1. In T3 Code, call `orchestrator_capabilities` once per thread before
   dispatching, and read `~/.config/t3-pstack/models.md` (`$XDG_CONFIG_HOME/t3-pstack/models.md`
   when set).
2. If the user's message or instructions name specific council members, use
   those. Otherwise read the `interrogate reviewers` line from `models.md`
   (falling back to `arena runners`), which resolves to your 4-provider panel:
   - `claudeAgent/claude-opus-5-5` (`effort=high`)
   - `codex/gpt-6.1-sol` (or latest Sol in `models.md` / `orchestrator_capabilities`, `reasoningEffort=high`)
   - `cursor/grok-4.7` (`reasoning_effort=high`)
   - `antigravity/gemini-4-neon` (`thought_level=high`)
3. Always verify each entry and its provider-specific option ID (`effort`,
   `reasoningEffort`, `reasoning_effort`, `thought_level`) against
   `orchestrator_capabilities` before calling `delegate_task`. Never pass a
   stale ID or guess an option name.
4. **Independent review & Gemini 4 Neon rules:**
   - Always include `antigravity/gemini-4-neon` (at its `thought_level` in
     `models.md`) on the panel.
   - At least one participating reviewer must be from a different model family
     than the model that wrote the code. If no cross-family reviewer is
     reachable, report `BLOCKED: independent review` and stop.
5. **Handling capacity errors (`resource_exhausted`):** If a single delegate
   such as `cursor/grok-4.7` fails with `resource_exhausted`, retry once on an
   available same-family fallback (`cursor/grok-4.6` if listed). If that also
   fails and at least two other providers (including a cross-family reviewer
   and Gemini 4 Neon) are healthy, record that seat as `unavailable` (do not
   invent a score) and continue without blocking the rest of the council.
   Otherwise report the unavailable member instead of silently substituting.

In T3 Code, use `delegate_task` (`role: "review"`, `mode: "async"`) to start
one delegate per model in parallel, each with its own `clientRequestId`.
Elsewhere, use the harness's subagent tools.

## Running the review

Give each delegate the request, goal, base commit/branch, and relevant context.
For review or feedback, keep their work read-only ("inspect only, do not edit,
commit, push, comment on PRs, or start subagents"). Collect their responses
and summarize the useful findings, disagreements, and recommended next steps.

Do not wait idle. When a result arrives, check its findings against the code
at once and decide what to fix while the other delegates run. Do not edit
files while a delegate still reviews the same checkout. If the user's
instructions mark a delegate as non-blocking, do not wait for it; treat a
late result as feedback and do not record its score.

For a code review, ask each delegate for a score out of 10.
Tell code-review delegates not to deduct points for missing permanent tests on
narrow fixes, UI polish, or exotic edges when the author provides verification
proof — unless the repo enforces a coverage or test gate (such as
`Run Tests with Coverage`) that requires them — and to flag low-value or
redundant new tests in the diff.
Count each full review pass as one round.
A fresh review after fixes starts a new round with fresh `delegate_task` calls
(never `t3_thread_send`).

## Recording results

If the work ends in a pull request, put the results in the PR description.
Put this section before the model and harness line at the end:

```markdown
## Council review

Rounds: 2

| Delegate | Round 1 | Round 2 |
| --- | --- | --- |
| Claude Opus 5.5 | 7/10 | 9/10 |
| GPT-6.1 Sol | 8/10 | 10/10 |
| Grok 4.7 | 8/10 | 9/10 |
| Gemini 4 Neon | 7/10 | 9/10 |
```

Use the human-readable model names from `orchestrator_capabilities`. If a
delegate gives no score, write `no score`. If a seat failed due to capacity,
write `unavailable`. Do not invent a score.
If the PR is open, edit the description. Do not post a comment for this.
If there is no PR, put the same results in the final reply only.

If you agree with their recommendations, make the changes and request a fresh
review after. Continue this process until all active delegates are satisfied
with the outcome.

Do not let repeated reviews result in scope creep. It is your job to fight to
keep scope limited. Never add tests or extract helpers solely to satisfy
optional nits or chase a higher score once real bugs are fixed and repo CI
gates pass.

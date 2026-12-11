---
name: leaving-pr-comments
description: Use whenever leaving comments or reviews on GitHub on the user's behalf.
---

# Leaving PR Comments

Prefix every agent-authored comment left on the user's behalf with this GitHub
note callout:

```md
> [!NOTE]
> 🤖 **<model> responding on behalf of @<user>**

Actual comment starts here.
```

Use the human-readable name of the model that wrote the comment, as reported by
the harness, runtime info, or model catalog, and the active GitHub login
(`gh api user --jq .login`). Treat models reported by the harness as public by
default; do not omit or replace a known model name because it is newer than
your training cutoff or unfamiliar.

When posting a synthesized multi-model review (such as a `council`,
`review-pr`, or `poteto-mode` cross-family review), you may name the
synthesizing model and panel cleanly in the same line, for example:
`> 🤖 **Claude Sonnet 5.5 (with Opus 5.5, GPT-6.1 Sol, Grok 4.7, Gemini 4 Neon) responding on behalf of @<user>**`.

Use the harness name alone only when the harness does not expose a model name.
Do not guess or substitute another model's name.

Before posting, check the entire comment, including quoted text and
attachments, for secrets and private details.

Keep the attribution inside the note and the actual reply outside it. The
context line must start with the robot emoji. Do not add a horizontal rule,
Setext underline, heading, signature footer, or a second attribution.

Apply this format to top-level PR comments, PR review bodies, inline review
comments, replies to bots or reviewers, and written explanations used before
resolving or dismissing feedback. Do not add it to PR descriptions, commit
messages, or text the user explicitly asked to post verbatim without
attribution.

Write the comment itself in a direct style:

- Lead with the conclusion.
- Cite the relevant code, behavior, check, or reproduction.
- Keep it concise and avoid filler, canned thanks, or status narration.
- Distinguish verified facts from judgment.

Preview the final Markdown before posting so quoting and blank lines render as
shown. After posting, verify that GitHub returned the comment or review URL.
Resolve a review thread only after its response was posted successfully.

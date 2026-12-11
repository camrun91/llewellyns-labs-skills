# Llewellyn's Labs Skills

> Multi-provider agent skills built and maintained by **Llewellyn's Labs LLC** for [T3 Code](https://github.com/pingdotgg/t3code), Claude Code, Codex, and Antigravity.

Designed to run cleanly alongside [`t3-pstack`](https://github.com/poteto/pstack) (`poteto-mode`) and multi-provider T3 setups (Antigravity / Gemini, Claude, Codex / GPT Sol, and Cursor / Grok). Core PR lifecycle skills are adapted from [t3dotgg/tstack](https://github.com/t3dotgg/tstack) under the MIT License and expanded with Llewellyn's Labs workflow skills.

## Highlights

- **Multi-provider by default:** Reads `~/.config/t3-pstack/models.md` and resolves live models/options via `orchestrator_capabilities` across Antigravity, Claude, Codex, and Cursor/Grok.
- **Strict independent review:** Enforces cross-family review (no same-family self-review), respects panel rules (including Gemini 4 Neon when configured), and handles provider capacity errors (`resource_exhausted`) cleanly.
- **Safe team & client defaults:** `full-stop` stops at a green, reviewed, unmerged PR with immediate `WIP:`/draft protection on pushback. `full-send` refuses to bypass required human approvals.
- **Hardened CI & bot watching:** `babysit-pr` and `scripts/pr-wait` support Greptile, Devin Review, Macroscope, and CodeRabbit, guard bot detection against human logins, fail fast on failed bot checks, reload required checks on base retarget, and resolve check-free repos cleanly under `--until green`.
- **Real-world repo hygiene:** Honors non-`main` target bases (`beta`, `feature/*`), Conventional Commit PR/commit linters, Jira issue linking, protected/generated files, and `/deslop`.
- **Multi-harness one-command install:** `./install.sh` installs all 15 Llewellyn's Labs skills plus 12 curated first-party ecosystem skills (from `ecosystem-skills.txt`) into `~/.agents/skills`, `~/.claude/skills`, `~/.codex/skills`, `~/.cursor/skills`, and `~/.gemini/config/skills`.

## Skills

### Delivery & Engineering Workflows

| Skill | Say | What it does |
|---|---|---|
| `full-stop` | "full stop" | **Default autonomous PR workflow.** Proves, cross-family reviews, files, and babysits a PR, then stops ready for human review/merge. Immediately marks `WIP:`/draft on pushback. |
| `full-send` | "full send" | Same as `full-stop`, plus auto-merge only when explicitly authorized and human review gates allow it. |
| `jira-to-pr` | "jira to pr" / paste a Jira ticket | Fetches the Jira ticket via MCP, validates reproduction and repo ownership first, then executes through `full-stop` with ticket conventions. |
| `sdk-parity` | "sdk parity" | Coordinates feature, localization, and docs parity across multi-platform SDK repos (Swift, Kotlin, React, React Native/Expo, JS) with isolated worktrees, feature-branch targeting, and generated-file guardrails. |
| `mobile-verify` | "verify on simulator" / "mobile verify" | Verifies UI, light/dark mode, phone/tablet layouts, and real states via T3 Code's `device_*` and `preview_*` tools instead of mocked unit tests. |
| `foundry-deploy` | "deploy to foundry" | Safely syncs Foundry VTT modules over SSH/rsync with pre-flight branch/HEAD/`module.json` checks, `--dry-run`, dev exclusions, and post-deploy verification. |

### Multi-Provider Code Review

| Skill | Say | What it does |
|---|---|---|
| `council` | "council" | Multi-provider review loop driven by `~/.config/t3-pstack/models.md` and `orchestrator_capabilities`, with PR description scoreboards and graceful capacity fallback. |
| `review-pr` | "review PR #..." | Multi-family read-only review of someone else's PR (`git merge-tree --write-tree`, verified findings, draft before posting to GitHub). |
| `sol-loop` | "sol loop" | Tight iterative cross-family review loop using your configured Codex Sol model (with cross-family substitution if parent is Codex, and panel pairing in `poteto-mode`). |

### PR Lifecycle & GitHub Hygiene

| Skill | Say | What it does |
|---|---|---|
| `file-pr` | "file a PR" | Files concise, problem-first PRs honoring Conventional Commit linters, issue/Jira links, non-`main` bases, `/deslop`, Verification, and model attribution. |
| `babysit-pr` | "babysit" | Monitors a PR through CI and review bots (`watch_pull_request` in T3 Code, `pr-wait` elsewhere) and fixes verified findings. |
| `leaving-pr-comments` | (automatic) | Formats agent-authored GitHub comments and reviews with a `> [!NOTE]` attribution callout on behalf of the active GitHub user. |
| `modernize` | "modernize" | Rebases an aging PR onto its real target base and honestly judges `MODERNIZE`, `REWORK`, or `CLOSE`. |
| `catch-up` | "catch up" | Triages stale threads against live GitHub/Jira: drops and settles obsolete work, or modernizes active work with a 15-second ELI5. |
| `takeover` | "take over" | Finishes someone else's PR, branch, or T3 agent thread while preserving Git authorship and co-author credit. |

### Curated First-Party Ecosystem Skills (`ecosystem-skills.txt`)

Installed automatically by `./install.sh` via shallow sparse checkouts into `~/.local/share/llewellyns-labs-skills/upstream/` (skip with `--local-only`, refresh with `--update`):

| Upstream Repo | Skills Included |
|---|---|
| [`zuplo/tools`](https://github.com/zuplo/tools) | `zudoku-guide` |
| [`expo/skills`](https://github.com/expo/skills) | `expo-native-ui`, `expo-module`, `expo-dev-client`, `expo-ui`, `expo-upgrade` |
| [`callstackincubator/agent-skills`](https://github.com/callstackincubator/agent-skills) | `react-native-best-practices`, `create-react-native-library`, `react-native-testing` |
| [`vercel-labs/agent-skills`](https://github.com/vercel-labs/agent-skills) | `react-best-practices`, `composition-patterns`, `react-native-skills` |

## Working Alongside `t3-pstack` (`poteto-mode`)

These skills are built to complement `t3-pstack` without overlapping triggers:

| Situation | Llewellyn's Labs Skills | `t3-pstack` (`poteto-mode`) |
|---|---|---|
| Take a task or Jira ticket to a green, reviewed, unmerged PR | `full-stop` / `jira-to-pr` | `poteto-mode` (`autopilot-full` playbook for multi-PR swarms) |
| Fast scored multi-model diff review loop | `council` / `sol-loop` | `interrogate` (repro-only adversarial) / `thermos` (bug + quality audit) |
| Review someone else's PR and draft a GitHub review | `review-pr` | — |
| Recap an active chat since your last message (read-only) | — | `/ketchup` |
| Triage an older/stale thread (drop + settle, or rebase + ELI5) | `catch-up` | `poteto-mode` (`session-pickup` playbook to resume an active trail) |
| Take over a teammate's or contributor's PR | `takeover` | — |
| Reassess and rebase an aging PR | `modernize` | `fix-merge-conflicts` (mechanical conflict fix only) |
| Post formatted GitHub comments on your behalf | `leaving-pr-comments` | — |

## Skill Dependencies

Install the full suite so skill-to-skill references resolve cleanly:

- `jira-to-pr` → `full-stop`, `file-pr`, `babysit-pr`, `sol-loop` / `council`
- `review-pr` → `leaving-pr-comments`
- `sdk-parity` → `file-pr`, `full-stop`
- `full-send` → `sol-loop` / `council`, `file-pr`, `babysit-pr`
- `full-stop` → `full-send`
- `takeover` → `modernize`, `file-pr`, `babysit-pr`, `leaving-pr-comments`
- `file-pr`, `babysit-pr`, `modernize`, `catch-up` → `leaving-pr-comments`

## Install

### Option 1: Multi-harness one-command installer (recommended)

Installs all 15 Llewellyn's Labs skills and all 12 curated ecosystem skills from `ecosystem-skills.txt` into `~/.agents/skills`, `~/.claude/skills`, `~/.codex/skills`, `~/.cursor/skills`, and `~/.gemini/config/skills` without clobbering existing skills:

```bash
git clone https://github.com/camrun91/llewellyns-labs-skills.git
cd llewellyns-labs-skills
./install.sh --dry-run   # preview what will be fetched and linked
./install.sh             # install all 27 skills across all harnesses
```

Useful flags:

```bash
./install.sh --local-only  # install only this repo's 15 skills
./install.sh --update      # pull latest upstream ecosystem skills
./install.sh --uninstall   # remove all symlinks managed by this installer
```

### Option 2: `skills.sh` CLI

```bash
npx skills add camrun91/llewellyns-labs-skills --skill '*'
```

## Requirements

- Authenticated [GitHub CLI](https://cli.github.com) (`gh`).
- `python3` for `babysit-pr`'s `pr-wait` script.
- T3 Code (`delegate_task` + `orchestrator_capabilities`) and optional `~/.config/t3-pstack/models.md` for multi-provider review skills (`council`, `review-pr`, `sol-loop`).

## Credits & License

Maintained by **Llewellyn's Labs LLC**. Several core PR skills (`babysit-pr`, `catch-up`, `council`, `file-pr`, `full-send`, `full-stop`, `leaving-pr-comments`, `modernize`, `sol-loop`, `takeover`) originated from [t3dotgg/tstack](https://github.com/t3dotgg/tstack) (MIT License) and have been adapted and extended here.

Released under the [MIT License](LICENSE).

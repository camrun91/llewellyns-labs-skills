---
name: sdk-parity
description: Coordinate cross-SDK feature, localization, or developer-hub documentation parity across Swift, Kotlin, React, React Native (Expo), JavaScript, and platform-localization. Use when syncing features, strings, or docs across multiple SDK repos or splitting multi-SDK work into separate PRs.
---

# SDK Parity

Keep features, shared localization strings, and developer-hub documentation
aligned across multi-platform SDK repositories without guesswork, bot-file
collisions, or giant tangled PRs.

## 1. Establish ground truth from source

Never document or port an API from memory, release notes, or another SDK's
names alone:

1. Inspect the actual source code, public API snapshots (such as `*.api`),
   exported TypeScript types, and existing guides for **each** in-scope SDK
   (`platform-sdk-swift`, `platform-sdk-kotlin`, `platform-sdk-react`,
   `platform-sdk-reactnative-expo`, core JS, and `platform-localization`).
2. Record exact per-SDK differences before writing:
   - Which SDKs ship the feature and which do not (never fabricate docs or
     stubs for an unshipped API).
   - Minimum SDK versions that introduced the feature (preserve existing
     install floors on unrelated pages).
   - Platform naming, nullability, placeholder format (`%@`, `%#@name@`,
     `{var}`, `{{var}}`), and error-type differences.
   - Sample app coverage (explicitly note when a sample screen does not exist).

## 2. Respect ownership and localization guardrails

- **Automation-owned catalogs:** In SDK repos, check for localization guardrails
  (such as `docs/localization-guardrails.md` and `Check Protected Localization
  Files`). Never hand-edit bot-owned `Localizable.xcstrings` or distributed
  translation files in an SDK repo when an upstream localization repository owns
  them.
- **Shared vs platform-specific strings:** Before migrating a string to shared
  keys, verify English text, existing translations across locales, and format
  specifiers match. Document concrete reasons for any string kept
  platform-specific.
- **Public API & changelog rules:** Respect `Check Public API` snapshots,
  canonical glossary naming, and remote-loaded changelogs (do not duplicate
  changelogs that the docs site fetches from SDK repos).

## 3. Isolate per-SDK work and target the right base

1. **Confirm the base branch first.** Multi-SDK initiatives often land into a
   shared feature or release branch (such as `feature/content-library-sdk-docs`
   or `beta`), **not** `main`. Always check and preserve that target base for
   every PR.
2. **One worktree and PR per SDK** when updating multiple SDKs (or multiple
   SDK doc sections) in parallel:
   - Run independent SDK writers in separate `isolation: "worktree"` subagents
     (using your `models.md` implementation target).
   - **Serialize shared files** (such as `zudoku.config.tsx`, shared registries,
     or root index files) into a single clean step or dedicated PR after the
     per-SDK pages exist, so parallel writers never collide on navigation
     configs.
3. Follow [file-pr](../file-pr/SKILL.md) (Conventional Commits per SDK scope,
   such as `docs(swift): ...`, `docs(kotlin): ...`, `feat(core): ...`) and
   [full-stop](../full-stop/SKILL.md) — never auto-merge team SDK PRs.

## 4. Verify each unit before handoff

- Run the repo's real checks per PR (docs production build, Prettier/lint,
  typecheck, link/ownership checks, `xcstringstool compile`, Gradle/Swift/Jest
  tests).
- Run cross-family independent review honoring `~/.config/t3-pstack/models.md`
  and your `antigravity/gemini-4-neon` review rule.
- Report a crisp per-SDK matrix: SDK, branch/PR link, target base, verified
  checks, and any intentional parity gaps.

---
name: mobile-verify
description: Verify UI, layout, dark/light mode, and runtime behavior on iOS Simulator, Android Emulator, or web preview using T3 Code's device_* and preview_* tools. Use when proving visual or interactive UI changes before filing a PR.
---

# Mobile & UI Verify

Prove UI, layout, and runtime changes on the real rendered surface instead of
relying on mocked unit tests or guesswork.

## 1. Choose the right live surface

- **iOS Simulator / Android Emulator (React Native, Expo, Swift, Kotlin):**
  Use T3 Code's `device_*` tools so the user can watch live in the Device
  panel:
  1. Call `device_list` to get `hostId` and `deviceId` (unless already known).
  2. Call `device_open` with both. Use the returned `agent-device` command for
     app launch/relaunch (`open <app>`), deep links, taps, text entry,
     scrolling, alerts, appearance toggles, and recordings.
  3. Call `device_screenshot` to inspect the screen.
  - Never use `xcrun simctl`, `idb`, `adb`, or wrapper scripts for UI launches,
    taps, deep links, or screenshots unless the user explicitly asked.
    `simctl`/`adb` remain fine for builds, installs, Metro, port forwards, and
    project test runners.
- **Web / Storybook / Docs (React, Zudoku, web sample apps):**
  Use T3 Code's `preview_*` tools:
  1. Call `preview_status` first, then `preview_open` if no automatable tab is
     open.
  2. Prefer snapshot locators over raw coordinates.
  3. Close any tab you opened before finishing unless the user is using it or
     asked to keep it open.

## 2. Run the verification matrix

Cover only the states the change can affect — skip unrelated surfaces:

1. **Before / after (when fixing a bug or layout regression):** Capture the
   failing or old state first when feasible, then verify the fixed state.
2. **Appearance:** Check both **light mode** and **dark mode** when changing
   colors, highlights, dimmed states, badges, or surfaces.
3. **Viewport / form factor:** Check **phone and tablet** (or narrow/wide web
   breakpoints) when touching responsive layouts, headers, sheets, or modals.
4. **Real states:** Exercise loading, empty, error/unavailable, and populated
   states — not just the happy path.
5. **Localization / long text (when touching copy or strings):** Spot-check a
   longer locale or wrapped text to ensure no clipping or truncation regressions.

## 3. Record proof cleanly

- Keep temporary screenshot artifacts organized and avoid committing
  unrequested binary captures into the repository.
- **Attach proof to active PRs:** When screenshots or recordings are captured
  for an open PR (or requested in a PR thread), upload/embed them directly in
  the PR description or a PR comment (not just `/tmp/...` paths in chat).
- In your report (or PR `## Verification` section via [file-pr](../file-pr/SKILL.md)),
  state:
  - Which device/simulator or browser viewport ran.
  - Every state checked (light/dark, phone/tablet, error/loading) and what you
    observed.
  - Anything that could **not** be verified (for example, missing platform
    simulator or real-device-only API).

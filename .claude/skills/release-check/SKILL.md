---
name: release-check
description: Release-readiness audit for Eventify (privacy manifest, attributions, accessibility, iPhone Duo and iPad layouts, iOS 18 fallbacks, icon and metadata). Produces a checklist report; doesn't submit anything.
disable-model-invocation: true
context: fork
---

# Release-readiness check

Produce a checklist with ✅ / ⚠️ / ❌ and a one-line note per item. Do not fix anything; list fixes at the end.

1. `scripts/check`, `scripts/lint`, then `scripts/ui-test` on iPhone and iPad (via the `test-runner` agent).
2. Privacy: `PrivacyInfo.xcprivacy` declares every required-reason API used (search the code for `UserDefaults`, file timestamps, disk space, system boot time) and no tracking; location usage string is accurate.
3. Attributions: Settings → Attributions lists every source in `.claude/skills/sources-reference/`; Wikipedia and Open-Meteo credits appear wherever their data does.
4. Secrets: `git grep` finds no keys; `Config/Secrets.xcconfig` is ignored.
5. Accessibility: run the `a11y-auditor` agent over `Eventify/Features/`.
6. Layouts: iPhone Duo closed/half-open/open, iPad split view and Slide Over, landscape, largest Dynamic Type.
7. iOS 18: every `#available` branch has a fallback; app launches and plans a day on an iOS 18 simulator.
8. Assets: app icon (light, dark, tinted), launch screen, display name, version/build numbers.
9. Localisation: no missing translations in `Localizable.xcstrings`.

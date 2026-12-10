---
name: new-feature
description: Scaffold a new Eventify feature the house way — decide which store owns its state, create views with all LoadState cases, strings, previews and tests. Use when starting a new screen or feature area.
argument-hint: "<feature name>"
---

# New feature: $ARGUMENTS

1. **Ownership.** Find the existing store that owns this state (`Eventify/Stores/`). Only add a new store if no existing one fits; explain why in the PR. Never create a ViewModel.
2. **Logic first.** Put non-UI logic in `Packages/EventifyKit` with Swift Testing tests (`swift test --package-path Packages/EventifyKit`).
3. **Store changes.** Add intent-named async methods and `LoadState` properties; inject dependencies as protocols. Add store tests with fakes in `EventifyTests/`.
4. **Views.** `Eventify/Features/$ARGUMENTS/`: a root view plus small subviews. Handle loading, empty, loaded and failed. Adaptive layout for iPhone, iPad and iPhone Duo. Accessibility identifiers on anything a UI test will touch.
5. **Strings.** Every user-facing string in `Localizable.xcstrings` with a translator comment.
6. **Previews.** `#Preview`s for loaded, empty and failed states using sample data.
7. **Gating.** Anything newer than iOS 18 behind `#available` with a fallback.
8. **UI test.** If this is a key flow, add one XCTest UI test in `EventifyUITests/` using `-UITestSampleData`.
9. Run `scripts/check`, then ask the `a11y-auditor` agent to review the new views.

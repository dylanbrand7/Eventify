# Eventify

Day-out planner for iPhone, iPad and iPhone Duo. SwiftUI only, iOS 18.6 minimum, built with the iOS 27 SDK (Xcode 27.2, Swift 6.4, Swift 6 language mode, complete strict concurrency).
The app's quality comes first; this repo is also a showcase of the Claude Code setup in `.claude/` (see `docs/agentic-workflow.md`).

## Commands

| Task | Command | Output |
|---|---|---|
| Build + all unit tests | `scripts/check` | `PASS`, or ≤25 lines of failures |
| Package tests only (fastest) | `swift test --package-path Packages/EventifyKit` | |
| UI tests (slow) | `scripts/ui-test` | Prefer the `test-runner` agent |
| Lint / format | `scripts/lint` / `scripts/format [files]` | A hook formats edited Swift files for you |
| Other simulator | `SIM_DESTINATION="platform=iOS Simulator,name=iPad Air 11-inch (M4)" scripts/check` | |

Run `scripts/check` before saying work is done; the Stop hook runs it anyway when Swift files changed.

## Layout

- `Eventify/` app target: `Features/<Feature>/` views, `Stores/`, `DesignSystem/`, `Resources/`.
- `Packages/EventifyKit/` everything that doesn't need UIKit/SwiftUI: models, source clients, networking, persistence, planning. Put logic here so it's testable with `swift test` on the Mac.
- `EventifyTests/` (Swift Testing) and `EventifyUITests/` (XCTest + XCUIAutomation).

## Architecture: MV, no ViewModels

- State lives in app-wide `@Observable` stores (`NowStore`, `PlanStore`, …) created in `EventifyApp` and injected with `.environment(_:)`. Views read them with `@Environment(Store.self)`.
- Never create a store per screen or a `…ViewModel` type. Screen-only state (selection, sheet presentation, text input) is `@State` in the view.
- Stores call sources/repositories in EventifyKit and publish `LoadState<Value>`. Each screen section loads and fails independently.
- Views never call `URLSession`, MapKit search or SwiftData directly.

## Concurrency (always)

1. App target is `@MainActor` by default; EventifyKit is not. Do not add `@MainActor` to EventifyKit types.
2. Models crossing actors are `Sendable` value types. No `@unchecked Sendable` without a comment explaining why it's safe.
3. Shared mutable state in EventifyKit is an `actor` (e.g. rate limiters, caches).
4. Use structured concurrency (`async let`, task groups, `.task {}`); no `Task.detached`, no `DispatchQueue`.
5. Never silence a concurrency diagnostic with `nonisolated(unsafe)` or `@preconcurrency` without asking.

## Availability (iOS 18.6 floor)

- APIs newer than iOS 18.6 (Foundation Models: 26; `MKGeocodingRequest`: 26; iOS 27 SwiftUI containers) must sit behind `if #available` / `@available`, with a working fallback.
- Check exact iOS 27 API names with the `apple-docs-researcher` agent; don't trust memory for them.

## Gotchas

- The Xcode project uses **synchronized folders**: create files on disk and they're in the target. Never edit the project file (`Eventify.xcodeproj/project.xcproj`, Xcode 27's text format; a hook blocks it); ask the user to change project settings in Xcode.
- No API keys are needed except Skiddle (optional, `Config/Secrets.xcconfig`, which you cannot read). Never hardcode keys.
- Tests, previews and UI tests use recorded responses in `Packages/EventifyKit/Tests/EventifyKitTests/Samples/`; nothing in tests calls a live API.
- Every source has attribution rules (Wikipedia CC BY-SA, Open-Meteo CC BY). Load the `sources-reference` skill before touching a source client.
- All user-facing strings go through `Localizable.xcstrings` (`String(localized:)` / `LocalizedStringKey`), with a comment for translators.

## Workflow

- Work on a branch (`feat/…`, `fix/…`, `chore/…`); `main` only changes through PRs.
- Use plan mode for anything touching more than one feature.
- Before a PR: `code-reviewer` agent, then `/open-pr`. Keep the PR template's "Agent involvement" honest.
- `/clear` between unrelated tasks; `/compact <focus>` in long sessions.

---
paths:
  - "Eventify/Stores/**/*.swift"
  - "**/*Store.swift"
---

# Stores (the "M" in MV)

- A store is `@Observable @MainActor final class` holding app-wide domain state for one area (`NowStore`, `ExploreStore`, `PlanStore`, `LibraryStore`, `LocationStore`). It is not tied to a screen.
- Before adding a store, check whether an existing one owns that state. New stores need a reason in the PR description.
- Dependencies (sources, repositories, clocks) are injected through `init` as protocols from EventifyKit, so tests and previews pass fakes.
- Public state is `private(set) var`; mutate through intent-named `async` methods (`refresh(for:)`, `add(_:to:)`), not setters.
- Publish loads as `LoadState<Value>`. Keep the previous value on reload and on failure.
- Cancel stale work: a new `refresh(for:)` supersedes the previous one (track the current task and cancel it).
- Map errors to `LoadFailure` at the store boundary; never show raw error descriptions.
- Unit test every store in `EventifyTests` with fake sources: success, empty, failure, and superseded refresh.

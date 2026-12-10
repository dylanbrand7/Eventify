---
paths:
  - "Packages/EventifyKit/Tests/**/*.swift"
  - "EventifyTests/**/*.swift"
  - "EventifyUITests/**/*.swift"
---

# Tests

- Unit tests use **Swift Testing** (`@Suite`, `@Test("readable description")`, `#expect`, `#require`). Parameterize with `arguments:` instead of copy-pasted tests.
- UI tests use **XCTest + XCUIAutomation** (Swift Testing UI tests are unreliable on current Xcode betas). Launch with `-UITestSampleData` so the app uses recorded samples and no network.
- Query UI elements by accessibility identifier or label, never by index or coordinates. Missing identifiers are a bug in the view.
- No live network, no real dates: inject a clock and fixed `Date`s. Tests must pass offline and in any time zone.
- Prefer testing logic in EventifyKit (fast `swift test`) over the app target.
- Run verbose suites through the `test-runner` agent so failures come back summarized.

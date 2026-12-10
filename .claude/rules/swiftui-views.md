---
paths:
  - "Eventify/Features/**/*.swift"
  - "Eventify/DesignSystem/**/*.swift"
  - "EventifyWidgets/**/*.swift"
---

# SwiftUI views

- A view reads stores with `@Environment(NowStore.self) private var now`; owns only screen state in `@State private var`. Use `@Bindable` to bind to a store's properties.
- Trigger loading with `.task(id:)` keyed on the input (region, date), never in `init` or `onAppear`.
- Render every `LoadState` case: `.loading` shows the previous value with a subtle progress indicator (or a redacted placeholder if none), `.empty` uses `ContentUnavailableView` with a helpful action, `.failed` explains what happened in plain language and offers Retry. Never a blank screen.
- Sections fail independently: weather failing must not hide places.
- Layout adapts by size class and available width (`NavigationSplitView`, `ViewThatFits`, `containerRelativeFrame`), never by device model. No fixed frame widths or heights for content; it must work on iPhone, iPad, and every iPhone Duo posture.
- Use semantic fonts (`.body`, `.headline`) and colors from `DesignSystem`. No hardcoded font sizes or hex colors in features.
- Motion: purposeful and short. Wrap non-essential animations with `accessibilityReduceMotion` checks; prefer `.contentTransition` and matched transitions over custom timing.
- Liquid Glass appears automatically on iOS 26+. Don't simulate it on iOS 18; the design must look right in both.
- Images from Wikipedia/Commons always show their attribution (author + licence) on the detail surface.
- Each new view gets a `#Preview` that uses sample data from EventifyKit, covering loaded, empty and failed states.
- Keep `body` small: extract subviews into private structs in the same file once a body exceeds ~40 lines.

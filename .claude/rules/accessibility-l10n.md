---
paths:
  - "Eventify/**/*.swift"
  - "EventifyWidgets/**/*.swift"
  - "**/*.xcstrings"
---

# Accessibility and localisation

- Every interactive element has a meaningful label; icon-only buttons use `Label("…", systemImage:)` so VoiceOver reads the title.
- Group related content with `.accessibilityElement(children: .combine)`; add `.accessibilityHint` only when the action isn't obvious.
- Support Dynamic Type up to accessibility sizes: no truncation of key content, switch `HStack` to `VStack` with `ViewThatFits` or `dynamicTypeSize` checks.
- Never convey meaning by colour alone (weather, categories): pair with an SF Symbol or text. Check contrast in light, dark and Increase Contrast.
- Respect Reduce Motion and Reduce Transparency.
- User-facing text uses `LocalizedStringKey` / `String(localized:comment:)` with a translator comment. No string concatenation for sentences; use format strings with plural variants in the String Catalog.
- Format dates, times, distances and temperatures with `FormatStyle` (`.formatted()`), never by hand.

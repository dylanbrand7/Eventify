---
paths:
  - "Packages/EventifyKit/Sources/EventifyKit/Planning/**/*.swift"
  - "Eventify/Features/Plans/**/*.swift"
---

# Planning and Foundation Models

- Foundation Models code is `@available(iOS 26, macOS 26, *)` and checks `SystemLanguageModel.default.availability` at runtime. Every path has a fallback to `RulePlanner`, which works on iOS 18 and without Apple Intelligence.
- Grounding: the model may only choose from places, events and forecasts returned by tools. Output is a `@Generable` type that references place IDs; validate every ID against the tool results and drop anything unknown. Never display model-invented facts about a place.
- Keep instructions short and in code (not in user-visible strings). Respect `contextSize`: pass summaries, not full API payloads, to tools' outputs.
- Show the user when a plan was AI-generated, and let them edit every stop.
- Test the grounding validator and the fallback with Swift Testing; model output itself is not unit-tested.

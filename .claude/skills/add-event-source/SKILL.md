---
name: add-event-source
description: Step-by-step procedure for adding a new events provider (e.g. a city open-data feed) behind EventSource — client, recorded samples, aggregator registration, attribution, tests. Use when asked to add or replace an event source.
argument-hint: "<source name>"
---

# Add an event source: $ARGUMENTS

1. **Check the terms first.** Confirm on the provider's site: self-serve key or none, rate limits, caching rules, attribution, non-commercial use allowed. If any is unclear or needs approval, stop and report to the user.
2. **Reference file.** Add `.claude/skills/sources-reference/references/<source>.md` (endpoints, limits, terms, checked date) and a row in that skill's table.
3. **Record samples.** Call the real API once (with the user's approval if it needs a key) and save responses to `Packages/EventifyKit/Tests/EventifyKitTests/Samples/<source>-<endpoint>-<case>.json`: a normal result, an empty result, and an error. Strip personal data; round coordinates. Use a new file name for each recording: the protect-files hook blocks overwriting an existing one.
4. **Client.** `Packages/EventifyKit/Sources/EventifyKit/DataSources/Events/<Source>EventSource.swift`: private DTOs mapped to `Happening`, attribution set on every item, requests through `HTTPClient`, region coverage declared via `coverage` so the aggregator only calls it where it has data.
5. **Register** it in `EventAggregator` and, if it needs a key, read the key from `Bundle.main` (Info.plist ← `Config/Secrets.xcconfig`), and add the key name to `Config/Secrets.example.xcconfig`.
6. **Tests.** Mapping from each sample, empty result, malformed JSON, 429 handling, and aggregator dedupe with an existing source.
7. **Attribution UI.** Add the source to Settings → Attributions.
8. Run `scripts/check`, then log the new source in `.claude/CHANGELOG.md` only if the setup itself changed.

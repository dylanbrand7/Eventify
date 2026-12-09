---
paths:
  - "Packages/EventifyKit/Sources/EventifyKit/DataSources/**/*.swift"
  - "Packages/EventifyKit/Sources/EventifyKit/Networking/**/*.swift"
---

# Source clients and networking

- Load the `sources-reference` skill for the source you're touching before changing it: limits, attribution and terms differ per source.
- Every source sits behind a protocol (`PlaceSource`, `StorySource`, `WeatherSource`, `EventSource`) so the app never depends on a concrete API.
- All HTTP goes through `HTTPClient`, which sets the shared User-Agent (`Eventify/<version> (iOS; github.com/dylanbrand7/Eventify)`) and goes through the per-host `RateLimiter` actor.
- Decode into private DTOs, map to public domain models in the same file. DTOs never leave the client.
- Handle 429 and 503: respect `Retry-After` or reset headers, back off with jitter, surface `LoadFailure.rateLimited`.
- Round coordinates to 2 decimal places (~1 km) before sending them to any third-party API.
- Carry attribution data (licence, author, source URL) on the domain model; the UI must be able to show it.
- Each client gets tests driven by recorded samples (success, empty, malformed, 429).

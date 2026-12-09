---
paths:
  - "Packages/EventifyKit/Sources/EventifyKit/Persistence/**/*.swift"
---

# Persistence (SwiftData + response cache)

- SwiftData stores only what the user created: saved places, plans, plan stops. Everything fetched from APIs goes in `ResponseCache` with a per-source time limit (weather 30 min, stories 7 days, events 1 hour, holidays 1 year).
- For MapKit places persist only the place ID plus a display snapshot (name, category, coordinate); refresh details from MapKit when shown.
- `@Model` types are not `Sendable`: never pass them across actors. Pass `PersistentIdentifier` or a value snapshot.
- Any change to a `@Model` after the first TestFlight-quality build needs a `VersionedSchema` + migration plan. Ask before changing a shipped schema.
- Saved plans must work fully offline.

---
name: sources-reference
description: Reference for Eventify's data sources (MapKit, Wikipedia/Wikimedia, Open-Meteo, Skiddle, Nager.Date, TheSportsDB) — endpoints, limits, attribution and terms. Load before writing or changing a source client, sample recording, or attribution UI.
user-invocable: false
---

# Data sources

Read only the file for the source you're working on:

| Source | Used for | File |
|---|---|---|
| Apple MapKit | Places, search, place cards, Look Around | [references/mapkit.md](references/mapkit.md) |
| Wikipedia / Wikimedia | Nearby stories, images, On This Day | [references/wikipedia.md](references/wikipedia.md) |
| Open-Meteo | Forecast, air quality | [references/open-meteo.md](references/open-meteo.md) |
| Skiddle | UK events (optional key) | [references/skiddle.md](references/skiddle.md) |
| Nager.Date, TheSportsDB | Holidays, fixtures | [references/minor-sources.md](references/minor-sources.md) |

Rules shared by all sources:
- No live calls in tests. Record a sample with the real API once, then replay it.
- Round coordinates to 2 decimal places before sending.
- Attribution travels on the domain model and appears in the UI and on Settings → Attributions.
- If a reference here contradicts the provider's current docs, the provider wins: update the reference file in the same PR and log it in `.claude/CHANGELOG.md`.

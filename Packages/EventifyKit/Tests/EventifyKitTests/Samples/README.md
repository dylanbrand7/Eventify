# Recorded sample responses

Real API responses, recorded once and replayed in tests, previews and UI tests, so no test calls a live API or needs a key.

- Name files `<source>-<endpoint>-<case>.json`, e.g. `openmeteo-forecast-london.json`.
- Strip anything personal. Round coordinates to 2 decimal places.
- Never edit a recording by hand to make a test pass: record a new case instead.

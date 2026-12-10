# Apple MapKit (places)

Checked 2026-12-09. Native framework; no key, no billing.

## APIs we use
- `MKLocalSearch` with `MKLocalSearch.Request(naturalLanguageQuery:)` and `pointOfInterestFilter`; results are `MKMapItem`.
- `MKLocalPointsOfInterestRequest(center:radius:)` for "what's near me" by category (`MKPointOfInterestCategory`).
- Place IDs: `MKMapItem.identifier` (iOS 18+). Re-fetch with `MKMapItemRequest(mapItemIdentifier:)`. **Persist only identifiers plus a display snapshot.**
- Place cards: `.mapItemDetailSheet(item:)` / `MapItemDetail` style presentation (iOS 18+). Confirm exact modifier names with `apple-docs-researcher` before use.
- Look Around: `MKLookAroundSceneRequest`, `LookAroundPreview` (iOS 17+).
- iOS 26+: `MKGeocodingRequest`, `MKReverseGeocodingRequest`, `MKAddress`, `PlaceDescriptor` (GeoToolbox). Gate with `#available(iOS 26, *)`; fall back to `CLGeocoder` on iOS 18–25.

## Limits
- Apple throttles requests but doesn't publish the limits (forum: developer.apple.com/forums/thread/654501). Debounce search input (≥300 ms), avoid re-querying on every map pan, cache identifiers.
- A search returns a limited result set; refine by category and region rather than paging.

## Terms
- Show Apple's map attribution (automatic in `Map`). Don't scrape or bulk-store place details.
- MapKit has no raw photos or reviews; images come from Wikipedia.

## Testing
- MapKit can't be replayed from JSON. Put MapKit behind `PlaceSource` and use `SamplePlaceSource` in tests and UI tests.

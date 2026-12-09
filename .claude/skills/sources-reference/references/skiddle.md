# Skiddle (UK events)

Partly verified 2026-12-09: details below come from skiddle.com/api; **confirm endpoints and parameters against the live docs when first implementing the client, then update this file.**

- Key: free, by application at https://www.skiddle.com/api/ (approval process not stated). Stored in `Config/Secrets.xcconfig` as `SKIDDLE_API_KEY`; the app hides Skiddle events when the key is empty.
- Data: UK events searchable by latitude/longitude and radius, venues, artists. Event images are reported but unverified. API is marked beta.
- Limits: none published; Skiddle may throttle. Cache event searches for 1 hour per rounded coordinate.
- Terms: non-commercial use. Link every event to its Skiddle page.

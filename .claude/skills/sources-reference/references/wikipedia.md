# Wikipedia / Wikimedia (stories and images)

Checked 2026-12-09. No key.

## Endpoints
- **Nearby articles (Action API):** `https://<lang>.wikipedia.org/w/api.php?action=query&format=json&formatversion=2&generator=geosearch&ggscoord=<lat>|<lon>&ggsradius=<m ≤10000>&ggslimit=20&prop=extracts|pageimages|coordinates|info&exintro=1&explaintext=1&exsentences=3&piprop=thumbnail&pithumbsize=640&inprop=url`
- **On This Day / featured:** `https://api.wikimedia.org/feed/v1/wikipedia/<lang>/onthisday/all/<MM>/<DD>` (Wikifeeds, marked active).
- Image licence/author: `action=query&prop=imageinfo&iiprop=extmetadata&titles=File:<name>` on commons.wikimedia.org.
- Prefer the Action API over the legacy REST API (RESTBase is being retired).

## Limits
- Must send a descriptive User-Agent with contact info, or you're limited to ~10 requests/min per IP. With a compliant User-Agent, ~200 requests/min (2026 limits, still marked experimental).
- Use `maxlag=5` on Action API requests; back off on `maxlag` errors and 429.

## Terms
- Article text: CC BY-SA 4.0. Show title, "From Wikipedia", and a link to the article wherever an extract appears.
- Images: licence varies per file. Show author and licence from `extmetadata` (`Artist`, `LicenseShortName`) on detail screens. Skip images with no licence metadata.
- Language: use the device's preferred language if that wiki exists, else English.

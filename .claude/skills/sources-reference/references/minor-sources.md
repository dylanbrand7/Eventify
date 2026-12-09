# Minor sources

Checked 2026-12-09 (third-party figures marked unverified).

## Nager.Date (public holidays)
- `https://date.nager.at/api/v3/PublicHolidays/<year>/<countryCode>`; no key, no hard limit.
- v3 may be retired around 2027-01-31 in favour of v4 (unverified): check https://date.nager.at/Api before implementing and prefer v4 if live.
- Cache per country per year.

## TheSportsDB (fixtures)
- Free key `123`; about 30 requests/min (unverified). Some endpoints are premium-only.
- Attribution: credit TheSportsDB where fixtures appear. Phase 2 only.

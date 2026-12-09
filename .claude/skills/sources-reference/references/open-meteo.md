# Open-Meteo (weather)

Checked 2026-12-09. No key on the free tier.

## Endpoints
- Forecast: `https://api.open-meteo.com/v1/forecast?latitude=<lat>&longitude=<lon>&hourly=temperature_2m,precipitation_probability,weather_code,wind_speed_10m,is_day&daily=sunrise,sunset,uv_index_max&timezone=auto&forecast_days=7`
- Air quality: `https://air-quality-api.open-meteo.com/v1/air-quality?latitude=<lat>&longitude=<lon>&hourly=european_aqi,pm2_5`
- Map `weather_code` (WMO codes) to our own `WeatherCondition` enum + SF Symbol.

## Limits
- Free: 600/min, 5,000/hour, 10,000/day, 300,000/month (counted per IP). Cache forecasts for 30 minutes per rounded coordinate.

## Terms
- Free tier is **non-commercial**. Fine while Eventify is unpublished, free, ad-free. Revisit before any monetisation.
- CC BY 4.0: show "Weather data by Open-Meteo.com" (linked) wherever weather appears, plus in Attributions.

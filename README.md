# Eventify

A day-out planner for iPhone, iPad and iPhone Duo: what to see, what's on and what the weather allows, near you or anywhere you're going.

Eventify is also a worked example of **agentic coding done well**: the Claude Code setup in this repo (`CLAUDE.md`, `.claude/`) is committed, documented and kept current. See [docs/agentic-workflow.md](docs/agentic-workflow.md).

## Requirements

- Xcode 27.2+ (Swift 6.4), selected with `xcode-select`
- iOS 18.6+ deployment target; iOS 18.6 and iOS 27 simulator runtimes for testing
- Apple Intelligence hardware to exercise the Foundation Models features (everything else works without it)

## Getting started

```bash
scripts/check        # build + unit tests, prints only failures
scripts/ui-test      # UI tests (slower)
scripts/format       # format Swift sources in place
```

No API keys are needed. To enable UK events from Skiddle, copy `Config/Secrets.example.xcconfig` to `Config/Secrets.xcconfig` and add your key.

## Data sources and attribution

Places: Apple MapKit · Stories: Wikipedia (CC BY-SA) · Weather: [Open-Meteo.com](https://open-meteo.com) (CC BY 4.0) · Events: Skiddle · Holidays: Nager.Date.

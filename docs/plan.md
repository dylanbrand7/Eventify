# Eventify: plan

*A day-out planner for iPhone, iPad and iPhone Duo, built with agentic coding. Plan dated 9 Dec 2026. No app code has been written yet.*

## 1. Goals and decisions

| Topic | Decision |
|---|---|
| Product | **Eventify**, a day-out planner: what to see, what's on and what the weather allows, near you or anywhere you're going |
| Publishing | Not planned. App Store quality, "release-ready" without submission. If it ships, it's free, with no ads and no purchases |
| Platforms | iPhone, iPad, iPhone Duo. **Minimum iOS 18.6** (the lowest Xcode 27.2 offered), built with the iOS 27 SDK and Xcode 27.2 (Swift 6.4) |
| Stack | Swift 6 language mode, strict concurrency, SwiftUI only, MV with `@Observable` stores and environment injection, a thin client layer |
| AI | Foundation Models where available (iOS 26+ and an Apple Intelligence device). Every AI feature has a non-AI fallback |
| CI | GitHub Actions on a public repo |
| Priority | If the app and the showcase conflict, the app wins |

## 2. Data sources

The core has no API keys, so the repo holds no secrets. Event sources plug in by region behind one `EventSource` protocol.

| Layer | Source | Auth / limits | Terms the app must follow |
|---|---|---|---|
| Places | **Apple MapKit**: `MKLocalSearch`, `MKLocalPointsOfInterestRequest`, place IDs (iOS 18+), place cards, Look Around | No key. Apple throttles but doesn't publish limits | Store place IDs only; re-fetch details. No photo URLs |
| Stories & images | **Wikipedia/Wikimedia** Action API (geosearch, extracts, page images), feeds (On This Day) | No key. 200 req/min with a descriptive User-Agent | Text CC BY-SA, so attribute and link. Check each Commons image licence |
| Weather | **Open-Meteo** (forecast, air quality, marine) | No key. 600/min, 10k/day | CC BY 4.0, so show "Weather data by Open-Meteo.com". Non-commercial is fine |
| Events (UK) | **Skiddle** | Free key via a form (approval process unclear). Non-commercial | Link to source |
| Events (Bay Area) | **ThingsToDo** | Keyless 50/day, or free key 1,000/month | Keep source links |
| Events (NYC/SF) | **Socrata open data** (NYC permitted events, SF "Our415") | No key; optional app token | Open licence |
| Fixtures | **TheSportsDB** (free key "123") | About 30/min (unverified) | Attribute |
| Holidays | **Nager.Date** | No key | Cache yearly; v3 may end Jan 2027, so use v4 |

Deliberately excluded: Ticketmaster (needs a company use case), Eventbrite (search shut down), Meetup/Luma (paid), Foursquare (500 free calls/month), Yelp (no free tier), WeatherKit (paid program), Overpass/Nominatim (policies discourage app use).

## 3. Platform facts (checked against Apple docs, Dec 2026)

- **Xcode 27.1** ships Swift 6.4 and the iOS 27.1 SDK, and needs macOS Tahoe 26.6+. 27.2 and 27.3 are in beta.
- **iOS 27 SwiftUI:** lazily loaded subviews that prefetch, reordering across lists and grids, faster state and layout. *Exact API names are still to be confirmed (WWDC26 session 269), and they need `if #available(iOS 27, *)`.*
- **iPhone Duo:** apps built with the iOS 27 SDK resize, and the 27.1 SDK runs edge to edge. Test in Device Hub's resizable simulator across closed, half-open and open postures. Xcode 27.1 includes Apple's "App Resizability" agent skill.
- **Foundation Models:** iOS 26.0+, needs Apple Intelligence; check `SystemLanguageModel.default.availability`. Supports `@Generable` guided generation and tool calling.
- **Testing:** Swift Testing for unit tests. **XCTest + XCUIAutomation for UI tests.** Swift Testing UI tests are reported unreliable on 27.3 beta (FB25692723).
- **MapKit:** iOS 18 added place IDs and place cards. iOS 26 added `MKGeocodingRequest`, `MKAddress` and `PlaceDescriptor`, all gated by availability. No developer-facing MapKit changes in iOS 27 were found.
- **Not confirmed:** default MainActor isolation in Xcode 27 templates, privacy manifest changes in iOS 27, and the exact `xcrun mcpbridge` flags (only third-party sources).

## 4. Features

| Feature | Description | Phase |
|---|---|---|
| **Now** | Nearby places by category, a weather strip, "what's on today", the best picks for the current conditions | MVP |
| **Explore map** | Search anywhere, category filters, place pins and event pins | MVP |
| **Place detail** | MapKit place card / Look Around, nearby Wikipedia stories, the weather at your planned time, a directions hand-off | MVP |
| **Plans** | Build a day: reorderable stops, a weather-aware timeline, saved offline | MVP |
| **Plan my day** | Foundation Models tool calling over places, weather and events produces a `@Generable` itinerary. Only real place IDs are accepted. Rule-based planner fallback | MVP (gated) |
| **Hidden history** | "What happened here": nearby articles plus On This Day | Phase 2 |
| **Rainy-day mode** | Indoor alternatives when the forecast turns | Phase 2 |
| **Widget** | "Today's day out" and the next plan stop | Phase 2 |
| **App Intents / Spotlight** | "Plan a day in Bath", saved places in Spotlight | Phase 2 |
| **Calendar** | Add a plan to your calendar with EventKit (write-only access) | Phase 2 |

## 5. Architecture

```
Eventify.xcodeproj            Synchronized folders: adding files never edits pbxproj
Eventify/
  EventifyApp.swift           Creates the stores and injects them with .environment
  Features/Now, Explore, Place, Plans, Settings/
  DesignSystem/               Tokens, RemoteImage, Loading/Empty/Error views, category styles, motion
  Resources/                  Localizable.xcstrings, Assets, PrivacyInfo.xcprivacy
Packages/EventifyKit/         Platform-neutral where possible; tests run fast on the Mac with `swift test`
  Models/                     Place, Story, Forecast, Happening, Region (Sendable values)
  DataSources/
    Places/                   MapKitPlaceSource
    Stories/                  WikipediaClient (Action API)
    Weather/                  OpenMeteoClient
    Events/                   EventSource protocol, Skiddle/ThingsToDo/Socrata/SportsDB/Holidays clients, EventAggregator
  Networking/                 HTTPClient, Endpoint, RateLimiter actor (per host), User-Agent, Backoff
  Persistence/                SwiftData SavedPlace, Plan, PlanStop; ResponseCache with a time limit per source
  Planning/                   RulePlanner (all iOS versions); AIPlanner (iOS 26+, LanguageModelSession + Tools)
  Tests/                      Swift Testing with recorded sample responses
EventifyWidgets/             Phase 2
EventifyUITests/                   XCTest + XCUIAutomation, run against sample data
```

**Data flow:**
1. A view reads a store from the environment and calls `await store.refresh(for: region)`.
2. The store asks a repository, which checks the cache first.
3. On a miss, the repository calls the source clients in parallel inside a task group, each behind its host's rate limiter.
4. Responses are mapped to domain values, and the store publishes `LoadState<Value>` (loading, loaded, empty, or failed).
5. Each section loads and fails on its own, so a weather failure never blanks the places.

**Resilience:**
- **Offline:** an `NWPathMonitor` banner, cached data, and saved plans that work fully offline.
- **Rate limits:** a 429 response triggers backoff using `Retry-After` or reset headers, with an explanation in plain language.
- **No location:** search-anywhere works without location permission.

**Privacy:**
- Location access only while in use.
- Coordinates are rounded to about 1 km before being sent to Wikipedia and Open-Meteo.
- No analytics and no account. An accurate privacy manifest, and an in-app Attributions & Privacy screen.

**Stores:** `LocationStore` (`CLLocationUpdate`), `NowStore`, `ExploreStore`, `PlanStore` (SwiftData), `LibraryStore`. Stores are app-wide domain state, never one per screen. Temporary screen state lives in `@State`.

**Layout:**
- `NavigationSplitView` driven by size classes, so it adapts across iPhone, iPad and the Duo postures.
- No fixed sizes, and `UIRequiresFullScreen` stays off.
- Liquid Glass on iOS 26+ and the classic look on iOS 18; both are tested.

## 6. Claude Code setup

```
CLAUDE.md                     Always loaded: scripts/* commands, MV rules, 5 concurrency rules, gotchas (<150 lines)
CLAUDE.local.md               Gitignored personal notes
.mcp.json                     Xcode MCP (`xcrun mcpbridge`): a Phase 0 trial, kept only if it beats the CLI scripts
.claude/
  settings.json               Permissions + hooks
  CHANGELOG.md                Dated log of setup changes and the reasons
  rules/                      Each loads only for files matching its `paths:`
    swiftui-views.md          Eventify/Features/**, Eventify/DesignSystem/**: state ownership, HIG, states, motion, size classes
    stores.md                 **/*Store.swift
    networking.md             Packages/EventifyKit/Sources/**: rate limits, User-Agent, mapping, attribution fields
    persistence.md            **/Persistence/**
    planning-ai.md            **/Planning/**: availability gating, grounding, fallbacks
    testing.md                **/Tests/**, EventifyUITests/**
    accessibility-l10n.md     Eventify/**/*.swift, **/*.xcstrings
  skills/
    sources-reference/        On-demand reference per data source (references/mapkit.md, wikipedia.md, ...)
    add-event-source/         Procedure: client, sample responses, aggregator registration, attribution, tests
    new-feature/              Scaffold a store, views, strings and tests
    design-system/            On-demand tokens, components, motion specs
    open-pr/                  disable-model-invocation: branch check, commit, `gh pr create` with template
    release-check/            disable-model-invocation: privacy manifest, attributions, accessibility, Duo layouts
    refresh-setup/            disable-model-invocation: `/doctor prompt-audit`, release notes, CHANGELOG entry
  agents/
    code-reviewer.md          Read/Grep/Glob + git diff; sonnet. Returns findings only
    test-runner.md            Bash(scripts/*) only; haiku. Returns failing tests, 20 lines or fewer
    a11y-auditor.md           Read/Grep; sonnet
    apple-docs-researcher.md  WebFetch limited to developer.apple.com; haiku. Checks current API names
  hooks/
    format-swift.sh           PostToolUse on *.swift: `swift format`, silent on success
    protect-files.sh          PreToolUse: block project.pbxproj, *.xcprivacy, Config/Secrets.xcconfig, signing files
    mark-dirty.sh             PostToolUse: flags Swift changes this turn
    stop-gate.sh              Stop: if flagged, run scripts/check; exit 2 with a short summary; honours stop_hook_active
scripts/check                 The single pass/fail command (build + unit tests), prints failures only
scripts/{format,lint,ui-test,record-samples}
Config/Secrets.example.xcconfig   Optional keys (Skiddle); the real file is gitignored
docs/agentic-workflow.md      Reader's guide to the setup and how to see it in commits and PRs
.github/pull_request_template.md  Includes an "Agent involvement" section
.github/workflows/ci.yml
```

**Permissions:**
- **Allowed:** `scripts/*`, `swift test`, `swift format`, `xcodebuild`, read-only git commands.
- **Ask first:** `git push`, `gh pr create`.
- **Denied:** reading `Config/Secrets.xcconfig`, `.env*`, `*.p8`, `*.p12` and `*.mobileprovision`; `git push --force`; `rm -rf`.

**Token-saving techniques** (all visible in the repo):
- Path-scoped rules, and on-demand skills and references.
- Subagents for verbose work.
- Hooks that stay silent on success, and one pass/fail script.
- `/clear` between tasks, `/compact <focus>` in long sessions, and `/context` checks.

**Staying current:** run `/refresh-setup` monthly and after major Claude Code or Xcode releases. It runs `/doctor prompt-audit` (Claude Code v2.1.283+), reads the release notes, opens a PR and logs the result in `.claude/CHANGELOG.md`.

## 7. CI (GitHub Actions)

| Trigger | Jobs |
|---|---|
| Every PR | Lint, build, unit tests (`swift test` + app unit tests) |
| Merge to `main` and nightly | UI tests on iPhone and iPad simulators, plus the iOS 18 runtime |

- Tests use recorded sample responses, so CI needs no keys and calls no live APIs.
- **To confirm in Phase 0:** that public-repo macOS minutes are free, and that GitHub's runner images include Xcode 27.1. Fallback: pin the newest available Xcode and still gate the iOS 27 APIs.

## 8. Roadmap

| Phase | Scope | Size |
|---|---|---|
| **0: Repo and setup** | Project, EventifyKit skeleton, scripts, CI, the full `.claude/` setup, docs, first CHANGELOG entry. Confirm the iOS 27 API names, the Xcode MCP trial, and the runner image. The setup is PR #1 | About 1 week |
| **1: MVP** | Now, Explore, Place detail, Plans, Plan my day (with fallback), all states, accessibility, English plus one more language, tests, privacy manifest | 4–5 weeks |
| **2: Depth** | Hidden history, rainy-day mode, more event sources, widget, App Intents/Spotlight, calendar export | 3 weeks |
| **3: Release-ready** | Icon, polish, audits (accessibility, Duo, iOS 18), attributions, screenshots from UI tests | About 1 week |

**Daily workflow:**
1. Pick an issue and create a branch (`feat/…`).
2. Use plan mode for anything non-trivial.
3. Implement. Rules load automatically, every edit is formatted, and the Stop gate keeps the branch green.
4. Run the `code-reviewer` subagent, then `/open-pr`. The PR template records agent involvement, and commits carry the co-author line.
5. CI runs, you review, and the PR is squash-merged.
6. `/clear` before the next task.

## 9. Risks

- **MapKit limits:** Apple's throttles aren't published, and search returns limited results per request. Debounce searches, cache place IDs, and stay within a small number of requests per screen.
- **Event coverage is patchy by region.** The UI must make "no events here" feel normal: places and weather always work.
- **Wikipedia attribution and image licences** need care on every surface that shows them.
- **Two looks to test:** iOS 18 and iOS 26+ (Liquid Glass) both need design and test passes.
- **Foundation Models testing** needs Apple Intelligence hardware. I believe the simulator uses the Mac's model, but this is unconfirmed.

## 10. Open questions before Phase 0

1. **Your home region**, so the MVP ships with the right event source (UK → Skiddle, Bay Area → ThingsToDo, NYC/SF → open data).
2. **Where the project folder should live** on your Mac, and your **GitHub account** for the public repo.
3. **Xcode 27.1 installed**, plus the iOS 18 simulator runtime and the iPhone Duo simulator?
4. **A Mac or iPhone with Apple Intelligence** for testing Foundation Models?
5. **Creating the Xcode project:** I'd ask you to make it in Xcode's New Project dialog, using settings I'll give you. Writing the project file by hand is fragile.

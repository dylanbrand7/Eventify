---
name: design-system
description: Eventify's design tokens, components, category styles, state views and motion specs. Load when building or restyling UI so new screens stay consistent.
user-invocable: false
---

# Eventify design system

*Phase 0 placeholder: fill this in as `Eventify/DesignSystem/` is built in Phase 1. Keep it the single source of truth; features never hardcode values.*

## Principles
- Content first: maps, places and stories carry the visual weight; chrome stays quiet.
- Follows Apple's HIG; system components before custom ones. On iOS 26+ the system applies Liquid Glass to bars and controls; don't fake it on iOS 18.
- Every state is designed: loading (redacted placeholders), empty (`ContentUnavailableView` with an action), failed (plain-language reason + Retry), offline (banner, cached data).

## Tokens (to define)
- Spacing scale, corner radii, semantic colors (light/dark/Increase Contrast), typography roles mapped to Dynamic Type styles.

## Category styles (to define)
- One SF Symbol + tint per place/event category; never colour alone.

## Motion (to define)
- Durations, springs, and the Reduce Motion alternative for each transition.

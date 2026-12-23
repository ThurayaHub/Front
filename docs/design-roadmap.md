# Thuraya — Design Roadmap (Home → whole app)

Follow the phases in order. Finish and commit one phase before starting the next.
Rules for every step are in `docs/design-guide.md` and `AGENTS.md`.

**Tip:** use one new Claude chat per phase. Start each chat with the
"Phase start" prompt for that phase. If a chat gets very long, open a fresh one
with the same prompt.

---

## The loop for every screen (repeat this inside each phase)

1. **Review:** Claude lists the screen's problems and a plan. No code yet.
2. **Approve:** you agree, change or reject points.
3. **Build:** Claude changes that one screen or component.
4. **Show:** before/after screenshots: Arabic + English, light + dark,
   small + large phone, large text.
5. **Feedback:** you say what to fix ("more space", "too heavy"…). Repeat 3–5.
6. **Check:** `flutter analyze` + the affected tests pass.
7. **Save:** commit, then mark the step ✅ below.

Prompt you can reuse after approving a plan:
```
Go ahead with the plan for <screen>. When done, show me before/after
screenshots (Arabic + English, light + dark) and run flutter analyze and
the affected tests.
```

---

## Phase 0 — Audit (one chat, no code changes)

Goal: see the whole app before changing anything.

- [x] Screenshot every screen (Arabic + English, light + dark) — Flutter web only; large text, wide phone and device not covered
- [x] List the top design problems per screen — design-guide.md section 9
- [x] Agree on the visual direction (inspiration apps, mood) — "Riyadh evening", design-guide.md section 2

```
Read docs/design-guide.md and docs/design-roadmap.md. This is Phase 0.
Run the app and review every screen. For each screen give me the top 3
design problems. Then propose the visual direction for the redesign
(mood, how cards, photos, sheets and buttons should feel) in a short
summary I can approve. Don't change any code.
```
→ Add the approved direction to section 2 of `design-guide.md`.

---

## Phase 1 — Home + map (pilot: shared tokens are born here)

Files: `lib/features/home/presentation/` + `lib/core/theme/` + bottom bar.

- [x] 1.1 Design tokens: clean up `AppColors`, `AppTextStyles` (fit the type scale), `AppSpacing`, radii, shadows
- [x] 1.2 Bottom navigation bar (`thuraya_bottom_navigation_bar.dart`)
- [x] 1.3 Map look: map style, markers, clusters (`thuraya_map.dart`, `restaurant_marker_*`)
- [x] 1.4 Map controls and overlays (`home_controls.dart`)
- [x] 1.5 Restaurant preview card on the map (`restaurant_map_preview*.dart`)
- [x] 1.6 Home discovery content below/over the map (`discovery_content.dart`, `home_venue_metadata.dart`)
- [x] 1.7 Loading, empty, error and no-location states
- [x] 1.8 Full phase check on a real device (map, location, attribution) — done on the Android emulator; physical phone and TalkBack still to check

```
Read docs/design-guide.md and docs/design-roadmap.md. This is Phase 1:
Home + map. Start with step 1.1 (design tokens): review lib/core/theme
and the Home screen, and propose the token changes. Keep shared changes
safe for screens outside Home. Don't change code until I approve.
```

---

## Phase 2 — Restaurant details + reviews

Files: `lib/features/restaurant_details/presentation/`, `lib/features/restaurant_reviews/presentation/`.

- [x] 2.0 Confirm which details page is live (`restaurant_details_page.dart` vs `restaurant_details_redesigned_page.dart`) — the redesigned page; the other file only re-exports it
- [x] 2.1 Header: photo, name, Thuraya Star, rating, key info — branch box still to tidy in 2.4
- [x] 2.2 Photo gallery (`restaurant_details_gallery.dart`, `restaurant_detail_photo.dart`) — restaurant and guest photos grouped; guest photos labelled
- [x] 2.3 Info sections and actions: call, directions, share, favorite (`restaurant_details_sections.dart`) — Call added; Thuraya Review and Menu tabs tidied
- [ ] 2.4 Branches (`restaurant_details_branch.dart`)
- [ ] 2.5 Reviews list (`restaurant_reviews_page.dart`)
- [ ] 2.6 Write-a-review sheet (`create_restaurant_review_sheet.dart`)
- [ ] 2.7 Loading, empty, error states + phase check

```
Read docs/design-guide.md and docs/design-roadmap.md. This is Phase 2:
Restaurant details + reviews. Use the tokens from Phase 1. Start with
step 2.0, then review the details screen and propose the plan for 2.1.
Don't change code until I approve.
```

---

## Phase 3 — Search + filters (on Home)

Files: `lib/features/home/presentation/` (search parts).

- [ ] 3.1 Search bar and suggestions
- [ ] 3.2 Search result cards (`restaurant_search_result_card.dart`)
- [ ] 3.3 Filter sheet and chips (`restaurant_filter_sheet.dart`, `restaurant_filter_choice.dart`)
- [ ] 3.4 No results, loading and error states + phase check

```
Read docs/design-guide.md and docs/design-roadmap.md. This is Phase 3:
Search + filters on Home. Review the search bar, results and filter sheet
and propose the plan for 3.1. Don't change code until I approve.
```

---

## Phase 4 — Wheel

Files: `lib/features/wheel/presentation/`. Keep the server-selected result and the existing wheel animation ownership.

- [ ] 4.1 Wheel screen layout (`wheel_page.dart`)
- [ ] 4.2 Wheel visual (`dynamic_wheel.dart`): segment colors from tokens, no hardcoded colors
- [ ] 4.3 Options sheet (`wheel_options_sheet.dart`)
- [ ] 4.4 Result reveal (`wheel_result_reveal.dart`): celebratory but respects reduced motion
- [ ] 4.5 States + phase check (logged out, loading, error)

```
Read docs/design-guide.md and docs/design-roadmap.md. This is Phase 4:
the Wheel. Review the wheel flow and propose the plan for 4.1. Keep the
server-selected result and session state untouched. Don't change code
until I approve.
```

---

## Phase 5 — Account + profile

Files: `lib/features/account/presentation/`.

- [ ] 5.1 Account main page (`account_page.dart`, `account_choice_row.dart`)
- [ ] 5.2 Language and theme selectors
- [ ] 5.3 Profile details + contact sheet
- [ ] 5.4 Favorites and my reviews (`profile_favorites_page.dart`, `profile_reviews_page.dart`, `profile_restaurant_tile.dart`)
- [ ] 5.5 Privacy policy and terms pages (`legal_document_page.dart`)
- [ ] 5.6 States + phase check

```
Read docs/design-guide.md and docs/design-roadmap.md. This is Phase 5:
Account + profile. Review all account screens and propose the plan for
5.1. Don't change code until I approve.
```

---

## Phase 6 — Remaining screens

- [ ] 6.1 Trending (`lib/features/trending/`)
- [ ] 6.2 Choose Restaurant (`lib/features/choose_restaurant/`): keep it distinct from the Wheel
- [ ] 6.3 Login (`lib/features/authentication/`)
- [ ] 6.4 Startup / splash screen (`lib/features/startup/`, splash assets)
- [ ] 6.5 Placeholder pages, if any are still visible

```
Read docs/design-guide.md and docs/design-roadmap.md. This is Phase 6.
Review Trending, Choose Restaurant, Login and Startup so they match the
redesigned screens, and propose the plan for 6.1. Don't change code
until I approve.
```

---

## Phase 7 — Final polish (whole app)

- [ ] 7.1 Remove every remaining hardcoded `Color(0x…)` and `fontSize:` in features
- [ ] 7.2 Remove old unused styles and pages (after confirming they are unused)
- [ ] 7.3 Consistency pass: same buttons, cards, sheets, spacing on every screen
- [ ] 7.4 Dark mode pass on every screen
- [ ] 7.5 Arabic/English + large text pass on every screen
- [ ] 7.6 Accessibility: TalkBack/VoiceOver labels, focus, 48px targets, contrast
- [ ] 7.7 Motion pass: consistent timings, reduced motion respected
- [ ] 7.8 App icon, splash and store screenshots updated

```
Read docs/design-guide.md and docs/design-roadmap.md. This is Phase 7:
final polish. Scan the whole app for the items in Phase 7 and give me a
list of what's left, grouped by screen. Don't change code until I approve.
```

---

## After each phase

1. Commit the phase.
2. Ask your security/testing/DevOps chat to review and test it.
3. Update the change log in `design-guide.md`.
4. Tick the boxes above.

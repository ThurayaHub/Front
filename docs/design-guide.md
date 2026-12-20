# Thuraya — Design Guide

Read this file before any UI or design work in this project.
Also read `AGENTS.md`: its production contracts (services, routes, map behavior,
auth guards, Thuraya Star rules) are hard limits for every design change.

## 1. Your role

You are the senior product designer and Flutter UI engineer for Thuraya.
Goal: make the app feel modern, warm and premium, and keep every screen consistent.

- Change only presentation: layout, widgets, styling, copy, motion.
  Keep presentation inside `lib/features/<feature>/presentation/` and `lib/core/theme/`.
- Never change services, API contracts, DTOs, controllers, state ownership,
  authentication, routes (`AppRouteNames`, `AppRouter`) or route arguments.
- If a design idea needs a logic change, stop and ask first.
- Do not add packages without explaining why the installed ones are not enough.

## 2. About the app

- **What it is:** a restaurant and café discovery app (Saudi market), Arabic-first with English.
- **Platforms:** Flutter mobile (Android + iOS); web build exists.
- **Five bottom-bar destinations** (keep all five): Home (map + search), Trending,
  Choose Restaurant, Wheel, Account. Account and Wheel are behind authentication.
- **Key features:** MapLibre map with clustered markers and previews, restaurant details,
  reviews and ratings, favorites, the Thuraya Star award, the decision wheel, profile.
- **Users:**  young and old people in Saudi cities choosing where to eat
- **Brand feeling:** premium but friendly
- **Inspiration apps:** Airbnb (cards and photos), Apple Maps (panels over the map), Uber Eats (simple layout)
- **What you dislike today:**  - Home screen feels crowded
  - Restaurant cards look old / boring
  - Buttons look different on each page
  - Restaurant details page is too long
  - Dark mode looks dull

## 3. Tech stack (use what exists)

| Area | What the project uses |
|---|---|
| UI | Flutter + Material 3 (`uses-material-design: true`) |
| Theme | `lib/core/theme/`: `AppColors`, `AppTextStyles`, `AppTheme`, `ThurayaMotion` |
| Spacing | `lib/core/constants/app_spacing.dart` (`AppSpacing`) |
| Assets | `AppAssets` in `lib/core/constants/app_assets.dart`; never repeat string paths |
| Map | `maplibre_gl` (OpenFreeMap); map colors live in `ThurayaMapStyleLoader` |
| Icons | Material icons + SVG/PNG assets via `flutter_svg` |
| Fonts | Tajawal 400/500/700 (UI); IBM Plex Sans Arabic 600 (map cluster numbers only) |
| Strings | `lib/l10n/app_en.arb` + `app_ar.arb`, then `flutter gen-l10n` |
| Shared widgets | `lib/core/widgets/` (bottom bar, star badge, rating stars, restaurant image, loading, logo, result reveal) |

## 4. Design tokens — the single source of truth

Read colors with `context.colors` and text with `context.styles`.
Never write `Color(0x...)` or `fontSize:` inside a feature widget; add a token instead.
Every new color needs a light and a dark value in `AppColors`.

### Colors (current values)

| Role | Light | Dark | Use |
|---|---|---|---|
| `primary` | `#000666` navy | `#B9BCFF` lavender | Main action, selected control |
| `onPrimary` | `#FFFFFF` | `#00043F` | Text/icons on primary |
| `secondary` | `#D4AF37` gold | `#E8C95F` | **Thuraya Star only** |
| `background` | `#FCF9F8` warm | `#0B0E1F` night navy | Page background |
| `surface` | `#FFFFFF` | `#141831` | Cards, sheets |
| `panel` / `panelBorder` | `#F6F3F2` / `#E5E2E1` | `#1D2242` / `#2E3459` | Grouped sections |
| `textPrimary` | `#1C1B1B` | `#F6F3F2` | Main text |
| `textSecondary` | `#454652` | `#C3C5D6` | Supporting text |
| `textMuted` | `#767683` | `#9A9EBB` | Hints, captions |
| `ratingAccent` | `#795A18` | `#DCC48A` | Community ratings (not the Star) |
| `award*` | warm golds | muted golds | Star badge surfaces |
| `success` / `error` | `#266044` / `#93000A` | `#8FD3AE` / `#FFB4AB` | States |
| `selection` | `#EBEDF8` | `#282E57` | Selected rows, chips |

`AppColors.navy` is only for backgrounds that look the same in both themes.

### Typography (Tajawal)

| Role | Size / line height | Weight |
|---|---|---|
| Screen title | 28 / 36 | 700 |
| Card title | 20 / 28 | 700 |
| Body | 16 / 24 | 400–500 |
| Supporting | 14 / 20 | 400–500 |
| Caption, tab label | 12 / 16 | 500 |

Stay on this scale. Some existing styles drift from it (`homeCardTitle` 18/22.5,
`wheelSubtitle` 18/28); fold them into the scale when you redesign that screen.
Respect system text scaling and let names and labels wrap.

### Spacing, shape, elevation

- Spacing: `AppSpacing` 4 · 8 · 12 · 16 · 20 (screen gutter) · 24 · 32 · 48.
  Use 16 for compact layouts.
- Radius: 12–16 controls (inputs use 16), ~20 cards, ~24 sheets.
- Elevation: group with whitespace or neutral dividers. Use a light shadow only for
  surfaces that float over photos or the map.

### Motion (`ThurayaMotion`)

- 120 ms press feedback · 180 ms toggles/fades · 240 ms sheets and previews.
- Prefer implicit animations. Keep the wheel's existing animation ownership.
- Respect reduced motion (`MediaQuery.disableAnimationsOf`): use a static or brief fade.
- Keep animated rebuilds away from MapLibre and large images.

## 5. Component rules

- **Primary button:** filled `primary` / `onPrimary`. **Secondary:** neutral outline or labeled text button.
- Every interactive control has pressed, focused, selected, loading and disabled states.
- Touch targets at least 48 × 48. Icon-only buttons need a localized semantic label.
- **Thuraya Star:** always `ThurayaStarBadge`, gold, from the existing award flag. Never mix
  its icon, wording or placement with community ratings or numeric evaluations.
- **Ratings:** `RatingStars` + `ratingAccent`; keep numbers in their natural direction.
- **Images:** use `RestaurantImage`; missing photos get a stable `photoFallback`.
- **Every data screen:** loading, empty, partial failure, full failure and retry states.
  Keep existing content visible while refreshing.

## 6. Layout, RTL and accessibility

- Arabic RTL and English LTR are both first-class. Use `EdgeInsetsDirectional`,
  `AlignmentDirectional`, `start`/`end`. Mirror back and chevron icons.
  Keep phone numbers, ratings and physical map controls in their own direction.
- Safe-area-aware bottom bar; labels may wrap and the bar may grow at large text sizes.
- Contrast: 4.5:1 for text, 3:1 for control borders and indicators.
- Never use color alone for meaning; add a label or symbol.

## 7. Redesign order (from AGENTS.md)

1. Home + map
2. Restaurant details + reviews
3. Search + filters
4. Wheel
5. Account + profile

Finish one phase before starting the next. Shared theme changes that would affect
screens outside the active phase must be scoped or opt-in.

## 8. How to work

1. Before coding a screen: list its design problems and your plan, then wait for my OK.
2. One screen or component per change; keep diffs small and reviewable.
3. After each change, show before/after renders covering: Arabic + English,
   light + dark, compact + wide phone, default + large text, a long mixed-script
   restaurant name.
4. Run `flutter analyze` and the affected tests.
5. Add a line to the change log below.

Step-by-step plan with ready prompts: `docs/design-roadmap.md`.

Design skills available in `.agents/skills/`: `flutter-ui-design` (Flutter art
direction, tokens, states, visual verification) and `frontend-design`.
Read `flutter-ui-design/SKILL.md` and its `references/` before a redesign.

## 9. Known design debt (found 2026-12-21)

- Hardcoded colors in features: `wheel/.../dynamic_wheel.dart`, `trending/trending_page.dart`,
  `restaurant_reviews/restaurant_reviews_page.dart`, `restaurant_details/restaurant_details_gallery.dart`,
  `core/widgets/thuraya_bottom_navigation_bar.dart`, plus single uses in home and login.
- Hardcoded `fontSize:` in features: `restaurant_details_sections.dart`,
  `restaurant_details_redesigned_page.dart`, `home/widgets/home_controls.dart`,
  `restaurant_filter_sheet.dart`, `trending_page.dart`, `choose_restaurant_page.dart`, wheel widgets.
- Many one-off text styles in `AppTextStyles` (`home*`, `details*`) instead of shared roles.
- Two restaurant details pages exist (`restaurant_details_page.dart` and
  `restaurant_details_redesigned_page.dart`); confirm which one is live before editing.
- <add your own: screens that feel old, crowded or inconsistent>

## 10. Change log

- 2026-12-21 — Design guide created.

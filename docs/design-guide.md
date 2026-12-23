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

### Approved visual direction — "Riyadh evening" (approved 2026-12-21, Phase 0)

**Mood:** warm, calm, photo-led hospitality. Navy is the ink (text and the one
primary action), warm sand neutrals are the base, photos bring the colour,
gold appears only on the Thuraya Star.

- **Cards:** photo first. Large photo (about 16:10, ~20 radius) with the text on the
  page background below it, not inside a boxed card. One rating line per card.
  The Star is a small gold label on the photo corner. Group a restaurant's branches
  instead of repeating the same photo per branch. Search keeps a compact row variant
  with a larger rounded thumbnail.
- **Photos:** full-width swipeable hero on details with page dots and floating round
  icon buttons over it. No duplicate thumbnail strip, no watermark on every photo.
  Missing photos get a warm `photoFallback` with a cuisine icon.
- **Sheets:** Apple Maps style. The map preview becomes a bottom sheet with a peek and
  a half detent. Filters, wheel options and results use the same sheet: ~24 radius,
  grab handle, neutral dark scrim (not lavender).
- **Buttons:** three kinds only, defined once in `AppTheme` component themes:
  - Primary: filled `primary`/`onPrimary`, 52 high, 16 radius, at most one per screen.
  - Secondary: soft tinted fill (`selection` background, `primary` label and icon).
  - Tertiary: labeled text button.
  - Icon buttons are 48 px circles; on photos they get a light surface behind them.
  - Chips are pills; selected = filled `primary` + check mark.
- **Layout:** Home has one floating search pill with the filter inside it and the
  Map/List toggle on the same row (no separate count row). Top-level tabs use a large
  title and no back arrow (only where this keeps `AppRouter` back behavior unchanged).
  More breathing room, fewer visible boundaries.
- **Dark mode:** warm night tones with clear steps between background, card and sheet.
  Lavender only for the primary action and selection. Muted map so markers and
  photos stand out.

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
| `background` | `#F7F3EE` warm sand | `#0A0B14` night | Page background |
| `surface` | `#FFFFFF` | `#1B1D2F` | Cards, list rows |
| `surfaceRaised` | `#FFFFFF` | `#282A40` | Sheets, dialogs, controls over the map or photos |
| `panel` / `panelBorder` | `#F1ECE6` / `#E6E0D9` | `#232538` / `#34374F` | Grouped sections, dividers, outline variant |
| `controlBorder` | `#857E79` | `#7F85B0` | Control boundaries (3:1), theme `outline` |
| `textPrimary` | `#1C1B1B` | `#F6F3F2` | Main text |
| `textSecondary` | `#454652` | `#C3C5D6` | Supporting text |
| `textMuted` | `#686875` | `#A3A5BC` | Hints, captions |
| `ratingAccent` | `#795A18` | `#DCC48A` | Community ratings (not the Star) |
| `award*` | warm golds | muted golds | Star badge surfaces |
| `success` / `error` | `#266044` / `#93000A` | `#8FD3AE` / `#FFB4AB` | States |
| `selection` | `#EBEDF8` | `#303459` | Secondary button fill, selected rows |
| `barrier` | warm dark 35% | black 60% | Scrim behind sheets and dialogs (neutral, never tinted) |
| `shadow` | warm dark 10% | black 40% | Floating shadows via `AppElevation` |

Every text colour reaches 4.5:1 and `controlBorder` 3:1 on `background`, `surface`,
`surfaceRaised` and `panel` in both themes; `test/core/theme/app_colors_test.dart`
enforces it. Dividers and outlines are neutral; gold never appears outside the Star.

`AppColors.navy` is only for backgrounds that look the same in both themes.

### Typography (Tajawal)

| Role | Size / line height | Weight |
|---|---|---|
| Screen title | 28 / 36 | 700 |
| Card title | 20 / 28 | 700 |
| Body | 16 / 24 | 400–500 |
| Supporting | 14 / 20 | 400–500 |
| Caption, tab label | 12 / 16 | 500 |

Use the role getters on `context.styles`: `titleScreen`, `titleCard`, `titleCompact`
(16/24 bold, for list rows and preview cards), `body`, `bodyStrong`, `supporting`,
`supportingStrong`, `caption`, `buttonLabel`. The older styles (`homeCardTitle`,
`detailsBody`, `screenTitle`…) are marked "Legacy" in `AppTextStyles`; switch a
screen to the role styles when you redesign it.
Respect system text scaling and let names and labels wrap.

### Spacing, shape, elevation

- Spacing: `AppSpacing` 4 · 8 · 12 · 16 · 20 (screen gutter) · 24 · 32 · 48.
  Use 16 for compact layouts.
- Radius (`AppRadius`): `sm` 12 chips/thumbnails · `md` 16 buttons/inputs · `lg` 20
  cards/photos · `xl` 24 sheets · `pill`.
- Sizes (`AppSizes`): `minTarget` 48 · `buttonHeight` 52 · `iconButton` 48.
- Elevation: group with whitespace or neutral dividers. Only surfaces that float over
  photos or the map get `AppElevation.floating` (a soft shadow in light mode; in dark
  mode no shadow, use `AppElevation.floatingBorder`).
- Buttons and chips: `ThurayaButtonStyles.primary` / `secondary` / `tertiary` /
  `iconCircle` and `ThurayaButtonStyles.chips`. Opt-in per widget until Phase 7.

### Motion (`ThurayaMotion`)

- 120 ms press feedback · 180 ms toggles/fades · 240 ms sheets and previews.
- Prefer implicit animations. Keep the wheel's existing animation ownership.
- Respect reduced motion (`MediaQuery.disableAnimationsOf`): use a static or brief fade.
- Keep animated rebuilds away from MapLibre and large images.

## 5. Component rules

- **Primary button:** filled `primary` / `onPrimary`. **Secondary:** tinted fill (`selection` / `primary` label).
  **Tertiary:** labeled text button for minor actions.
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
- Restaurant details: `restaurant_details_page.dart` only re-exports
  `restaurant_details_redesigned_page.dart`, so the redesigned page is the live one.

Phase 0 audit findings (2026-12-21, Flutter web 375×812, EN/AR, light/dark):

- No shared button theme: 29 `FilledButton`, 6 `OutlinedButton`, 46 `TextButton`,
  each styled locally. The same "Write your review" action is outlined in the details
  header and filled in the Reviews tab.
- Light theme sets `outline`/`dividerColor` to `secondary` (Star gold) in `app_theme.dart`.
- Modal scrim (`barrier`, navy 22%) reads as muddy lavender over content.
- Rating stars render near-black/grey instead of `ratingAccent`; community average
  shows "4" next to "4.7".
- Home: three stacked header rows (~135 px) before the map; search, locate button and
  bottom bar use three different floating styles; dark map is saturated blue.
- Map preview card: three action styles, three competing quality signals, overlaps the
  locate button.
- List/search: same restaurant repeated per branch with identical photo; small thumbnails.
- Filters vs Pick for me: same chips, different price labels (`$$` vs "Moderate").
- Details: ~700 px of metadata before content; inset hero + duplicate thumbnail strip +
  watermark on every photo; Menu tab is a small unreadable image.
- Trending: back arrow on a top-level tab, pointing right in English; rank badges use
  hardcoded gold/silver/bronze; in Arabic, names and descriptions show in English.
- Bottom bar: the Trending icon is mirrored in RTL. Correction (Phase 1.2): this is
  Material's intended RTL mirroring (the line still rises in reading order); keep it.
- Wheel: empty state is a grey disc; pastel segments with vertical labels; plain reveal.
- Login: chevron back icon (arrow everywhere else); gold sparkles in the logo; shadowed card.
- Account: avatar initials render "م0" for names ending in digits; small red "Log out"
  link; email wraps mid-word on My details.
- Not covered in Phase 0: large text, wide phone, real device, loading/error states.

## 10. Change log

- 2026-12-21 — Design guide created.
- 2026-12-21 — Phase 0 audit done; "Riyadh evening" visual direction approved (section 2),
  findings added to section 9.
- 2026-12-21 — Secondary button changed from neutral outline to tinted fill
  (`AGENTS.md` and section 5 updated).
- 2026-12-21 — Phase 1.1 tokens: new light/dark palette values app-wide (contrast
  fixes, warm sand background, stepped dark layers, neutral scrim and dividers),
  `surfaceRaised`, `shadow`, role text styles, `AppRadius`, `AppSizes`,
  `AppElevation`, opt-in `ThurayaButtonStyles`; 9 unused text styles and
  `inputHint` removed.
- 2026-12-21 — Phase 1.2 bottom navigation bar: `surfaceRaised` + `AppElevation`,
  `AppRadius` 24/16, `caption` labels (12/16), 24 px icons, `ThurayaMotion.surface`,
  pie-chart Wheel icon, 2 px focus ring, bottom gap = max(safe area, 12) instead of
  safe area + 14.
- 2026-12-21 — English tab label "Pick for me" → "Pick one": at 12 px the old label
  wrapped on 360–375 px phones (needs 59.6 px bold; a tab has ~56–60 px). A dock test
  now loads Tajawal and checks every English label fits on one line at 360 px.
- 2026-12-21 — Phase 1.3 map look: pin and cluster art now built per theme in
  `restaurant_marker_artwork.dart` (old `assets/map_markers/*.svg` removed). One pin for
  restaurants and cafés (glyph differs); `surfaceRaised` fill, `controlBorder` outline;
  selected = `primary` fill (navy / lavender). Thuraya Star badge is solid gold (17 px);
  Star clusters get a gold ring. Cluster counts in `primary`, larger size steps (10+, 100+,
  1000+). Pins and clusters no longer ignore placement, so base-map names move aside; venue
  names are the top layer and keep their spot beside their pin (12–14 px). Light style:
  darker minor and secondary road casings. Dark style: background `#0D1021`, land `#0F1328`
  (`mapCanvas` follows).
- 2026-12-21 — Dark map pins and clusters brighter: `selection` fill, 1.4 px
  `textSecondary` rim (4.9:1 against major roads), `textPrimary` glyph (10.8:1). A brighter
  fill alone blends with the major roads. Light pins unchanged.
- 2026-12-21 — Phase 1.4 Home header: map runs edge to edge under one floating search
  bar (`surfaceRaised`, `AppElevation`, radius 16) with the Thuraya mark at its start
  (magnifier while searching). Logo row, "Riyadh" label and the browsing count removed;
  the count and inline Map/List switch stay only while searching. Browsing uses one
  floating Map/List button (filled `primary`, 48 px) level with a 48 px circular
  location button, 28 px above the dock. Map credits are plain caption text with a
  page-color halo (no pill), bottom-start on phones and web. Lists keep room for the
  floating button.
- 2026-12-21 — Map credits fold away: the full "© OpenMapTiles · © OpenStreetMap" line
  shows for five seconds (or until the first tap/drag), then folds into a quiet (i)
  button (`textSecondary`) that opens the credits, as OSM's attribution guidelines allow.
  Web pins the credits to the bottom-start corner whichever corner the binding picks.
- 2026-12-21 — Phase 1.5 map preview: a peek sheet (`surfaceRaised`, radius 24, grab
  handle) just above the dock, clear of the (i) credits. 96 px photo with the Star on a
  white chip in its corner; name (`titleCompact`, 2 lines) with a 48 px close; facts line
  (cuisine or café/restaurant · price) instead of the description; one rating line with
  the community star in `ratingAccent`. "View details" is the one primary button, the
  heart a tinted 48 px circle. Swipe down closes, swipe up opens details. Loading and
  error use the same frame (tinted Retry). Location and Map/List buttons hide while it is
  open; the camera offset uses the sheet height.
- 2026-12-22 — Phase 1.6 Home discovery: list rows use the peek sheet's look
  (`surfaceRaised`, radius 20, `panelBorder`, 12 padding and gap), an 88 px square photo
  with the Star on the shared white `HomeStarChip`, a `titleCompact` name, one facts line
  from the shared `homeVenueFacts` (cuisine · district if not already in the name ·
  distance · price) and one rating line with a `ratingAccent` star. The chevron is gone.
  Loading placeholders match the row. Search start: 16 px section headings, the two
  shortcuts as bordered cards with the icon in a tinted circle, "Explore this map area" as
  a compact tinted pill, cuisine chips on `surfaceRaised` with "Other" last and muted.
  "Search this area" / "More pins" are floating pills like the search bar.
- 2026-12-22 — Phase 1.7 Home states: one `HomeStateMessage` for empty and error
  states (icon in a tinted circle, `titleCompact` title, optional hint, tinted pill
  action; errors use a soft `error` tint). Inline in lists, a raised card over the map,
  spaced below the "Search this area" row. Map and list now share the same copy; while
  browsing, a map failure says the map's restaurants couldn't load, not "search
  results". Location and marker messages are a light floating card with an icon, placed
  above the location and Map/List row, and close after 5 s even with a Settings action.
  The list shows loading rows until the first results arrive; "Load more" and the
  cuisine-options error use the tinted retry.
- 2026-12-22 — Phase 1.8 device check (Pixel 7 emulator, Android 16). Fixed three
  issues: Arabic map labels drew reversed on Android, so Android now uses the PBF
  glyph path like iOS; at large text the camera measures the real preview height
  and refocuses so the pin stays above the sheet (only if the map wasn't moved since
  the tap); bottom bar labels shrink just enough to keep each word on one line and
  wrap only between words. Not yet checked: a physical phone and TalkBack.
- 2026-12-23 — Phase 2.0/2.1 details header. 2.0: `restaurant_details_page.dart` only
  re-exports `restaurant_details_redesigned_page.dart`; that is the one live page. 2.1:
  the photo is a full-width 16:10 swipeable hero (first five photos, page dots, "1 / 8"
  count on the physical left so the lower-right watermark stays clear; the count opens
  the Photos tab, a tap opens the viewer); no thumbnail strip. Back, favourite and share
  use `ThurayaButtonStyles.iconCircle`. Below it: the gold `ThurayaStarBadge` above the
  name (opens the Thuraya tab), the name at `titleScreen`, one line for cuisine · price ·
  neighbourhood (neighbourhood dropped when the branch address names it), one rating
  line with a `ratingAccent` star and one decimal (opens Reviews), then Directions and
  Write review as matching secondary buttons of equal height. The branch box and hours
  move below the actions, unchanged until 2.4. The loading placeholder matches. On a
  390×844 phone the tabs start at ~650 px instead of ~700; the rest sits in the branch
  box (2.4). Photos tab, viewer and watermark are left for 2.2.
- 2026-12-23 — Phase 2.2 photo gallery. The Photos tab has two groups with counts:
  "Restaurant photos" (venue listing and Thuraya photos; the cover full width at 16:10,
  then a grid) and "Guest photos" (community and review photos). The Terms promise guest
  photos never pass as official, so they are marked by where they come from, not by
  the official flag, and the viewer shows a "Guest photo" label on them. The viewer
  pages in the same order as the tab. Viewer colours and caption text use tokens
  (dark in both themes). The watermark is kept on official photos. Menu images and
  review-card strips are unchanged (2.3, 2.5). New strings: `detailsRestaurantPhotos`,
  `detailsGuestPhotos`, `detailsGuestPhoto`.

- 2026-12-23 — Phase 2.3 info sections and actions. The header actions are equal tiles,
  icon above label: Directions, Call (only when the branch has a phone; same phone action
  and error as the contact list) and Write review (new short label
  `detailsWriteReviewAction`, so three fit on a 360 px phone). When a label would not fit
  its tile on one line (large text), the actions stack as full-width buttons, so no word
  breaks. Thuraya Review tab: the visit note is quiet text with a place icon, not blue;
  12 px under every section title; dish names `titleCompact` and dish photos 16:10; the
  Star card uses tokens with a 40 px mark; the Thuraya rating is one panel (average at
  `titleScreen`, "out of 5" said once and still read out on each row, 6 px bars on a
  visible track). Menu tab: "Open menu" is a secondary button and a single menu page
  has no grey frame. "Not reviewed yet" and "Read more" use the type scale and the
  tertiary button. Still for 2.4: opening hours read jumbled in Arabic and show the raw
  time zone ("Asia/Riyadh").

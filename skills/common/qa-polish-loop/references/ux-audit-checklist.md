# Real-User UI/UX & Functional Audit Checklist

When executing **Phase A (QA Exploration)**, visually inspect **every** screenshot through the eyes of a picky real-world user. Do NOT just verify "no crash." Actively hunt for defects across all 8 dimensions below.

---

## 1. Visual Contrast & Theme Polish (Light + Dark Mode)
- [ ] **Text legibility**: Is every label, badge, pill, subtitle, and placeholder readable with clear contrast? (Watch out for hardcoded light backgrounds `#f1f5f9` / white pills with light text in dark mode, or dim grey placeholders `#64748b` on dark cards.)
- [ ] **Status bar & safe areas**: On full-bleed maps, hero images, or headers, is the top status bar (time, battery, icons) legible in both Light and Dark mode? Add a subtle scrim if needed.
- [ ] **True dark mode**: Are embedded maps, charts, modals, bottom sheets, and system inputs actually themed dark — not blinding white boxes inside a dark UI?
- [ ] **Active / Selected states**: Can a user tell at a glance which tab, filter chip, card, or saved/bookmarked item is active?

## 2. Layout, Layering & Information Density
- [ ] **No overlaps or clipping**: Are icons, badges, map pins, floating buttons, or tooltips occluded by lines, drawers, or adjacent text? (e.g., active markers/icons should always sit above paths/lines.)
- [ ] **No redundant clutter**: Are duplicate options collapsed cleanly instead of repeating near-identical cards? When a specific item/variant is selected, does the canvas/map filter out unrelated noise?
- [ ] **Long text & CJK wrapping**: Do long titles, Chinese/Japanese/English strings, prices, or timestamps truncate gracefully without breaking card alignment or pushing buttons off-screen?
- [ ] **Visual hierarchy**: Is the primary action and key metric (e.g., ETA, price, total, status) scannable within 1 second?

## 3. Ergonomics & Interaction Flow
- [ ] **Thumb reach & natural placement**: Are frequent controls (swap origin/destination, back, primary CTA, clear) placed ergonomically with comfortable touch targets (≥ 44×44pt mobile)?
- [ ] **Minimal friction**: Does the flow hide irrelevant details when they don't apply (e.g., hiding transfer walk time on a direct non-transfer trip)?
- [ ] **Immediate feedback**: Do taps, toggles, bookmarks, and form submissions give instant visual confirmation (pressed state, loading indicator, updated badge/toast)?
- [ ] **Keyboard & drawer behavior**: Does the keyboard avoid covering inputs/submit buttons, and can drawers/modals be dismissed smoothly?

## 4. State Consistency & Round-Trip Persistence
- [ ] **Bookmark / Save round-trip**: Save/favorite an item → clear search / navigate away / shift context slightly (e.g., adjacent stop or refresh) → search or open the same item again. Does the saved/bookmarked indicator STILL reflect saved state accurately?
- [ ] **Reload / Cold restart persistence**: Do preferences (language, theme, saved items, filters) survive app restart?
- [ ] **Cross-screen sync**: Mutating an item in Screen A immediately reflects in Screen B without stale caches.

## 5. Copy, Localization & Data Accuracy
- [ ] **Natural wording**: Look closely for awkward concatenated strings (e.g., `約即將` instead of `即將到達`), raw i18n keys, `undefined`/`NaN`/`null`, or mixed languages on the same screen.
- [ ] **Real-time & domain correctness**: Do calculations, totals, timestamps, ETAs, and filter sorts actually match the underlying data?
- [ ] **No stale/expired entries**: Are expired items, past-cutoff schedules, or invalid options properly filtered out or clearly marked?

## 6. Empty, Loading, Error & Boundary States
- [ ] **Empty states**: Helpful message and next action (not a blank white/black void).
- [ ] **Loading states**: Skeleton or spinner that does not flash jarringly or block unrelated UI forever.
- [ ] **Error / Offline recovery**: Clear user-friendly error message with a working Retry action.
- [ ] **Zero / Maximum / Extreme inputs**: Test 0 items, 1 item, many items, rapid double-taps, and invalid characters.

## 7. Platform & Runtime Hygiene
- [ ] **Zero uncaught errors**: No console errors, redbox warnings, failed network requests (`4xx`/`5xx`), or React key/layout warnings.
- [ ] **Clean navigation stack**: Back button / swipe-back returns to the expected screen without loops or blank screens.

## 8. Severity Calibration Guide

| Severity | Criteria | Blocks Done-When? |
| :--- | :--- | :---: |
| **`P0-Blocker`** | Crash, freeze, blank screen, data loss, core user journey impossible | **Yes** |
| **`P1-Bug`** | Wrong behavior/data, broken button, failed persistence, wrong copy/concatenation bug, stale/expired data shown as valid | **Yes** |
| **`P2-UI/UX`** | Hard-to-read contrast, dark mode defect, overlapping/clipped elements, confusing clutter, poor ergonomics, missing active/saved visual cue | **Yes** |
| **`P3-Polish`** | Subjective aesthetic tweak, nice-to-have micro-animation, optional convenience idea | No (logged for human review) |

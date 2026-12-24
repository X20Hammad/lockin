# Components and screen patterns

This document translates the foundations into reusable interface patterns. A screen should be assembled from these patterns, not from one-off containers.

## 1. Component principles

1. **Flat before contained.** Use whitespace and hairlines first. Add a surface only when content is a distinct tool or overlay.
2. **One primary action.** A screen has one visually dominant action. Everything else is secondary or tertiary.
3. **Rows are rows.** Tasks, habits, settings, links, and search results share the same alignment and divider logic.
4. **Text carries hierarchy.** Do not use colour, badges, or containers to compensate for weak typography.
5. **States are explicit.** Loading, empty, error, disabled, selected, and completed states are designed, not left to defaults.
6. **No decorative variants.** If two components differ only by colour or radius, they are the same component with a state.

## 2. Page scaffold

Use a shared `LockinPage` pattern for every screen. It owns the app bar, page header, content width, and bottom padding. Exact tokens, page margins, component dimensions, touch targets, responsive rules, and per-screen layouts are specified in `FOUNDATIONS.md` section 4; keep this document aligned with it.

**Module 1.6 implementation status (recovery-verified 22 December 2026):** `lib/core/widgets/lockin_page.dart` now provides `LockinPage`, `LockinPageHeader`, `LockinPageContentWidth`, `LockinPageBottomClearance`, and the shell-to-page navigation measurement scope/reporter. `LockinPage` supports standard or detail app-bar titles, optional actions, overline/title/context/trailing header content, scrollable or fixed bodies, optional `sections` after the body, reading/data/form/auth/fluid widths, sticky footers, keyboard resize, and navigation/full-screen/none bottom clearance with the bottom system inset consumed once. Feature screens remain unmigrated until later explicit screen modules.

```
LockinPage
├── AppBar: back/close + actions only
├── Page header: optional overline, display title, optional context line, optional action
├── Content: slivers or list
└── Bottom padding: navigation height + 24
```

### Standard page

Use for top-level tabs and primary destinations.

- App bar: 56px, `canvas`, elevation 0, no title, actions only; the app bar consumes the top status-bar inset.
- Header: content top padding 20 compact / 24 medium and expanded; optional context overline (`overline`) 4 above the title; display title (`displayL`, or `displayXL` for the Today greeting), optional context line (`bodyM`, `inkSecondary`) 8 below; optional primary action aligned right on the title row.
- Header bottom: 24px gap, then content.
- No eyebrow above the title unless it carries real context (for example, the date on Today).
- Page title may be serif (`Newsreader`). Detail/form screens use an Archivo title in the app bar instead.
- Page margin: 20 compact / 24 medium / 32 expanded. Content width: reading 720, data 960, form 560, centered on medium/expanded.
- Bottom padding: rendered bottom-navigation height + 24 on tab screens; safe bottom inset + 32 on full-screen routes outside the shell.

### Detail/form page

Use for task/habit editors, auth, and settings sub-pages.

- App bar: 56 high; back/close 48×48; screen title (`titleM` or `titleL`); actions 48×48; no duplicate page header in the body.
- Body top padding: 16 compact / 20 medium and expanded below the app bar.
- Form content max width 560 (auth forms 400), single column, centered; page margin 20/24/32.
- Field gap 16; label → field 4; field → helper/error 4; 32 between form sections.
- Save action is a text button in the app bar or a primary button at the bottom; destructive action is separated by 32.
- Sticky footer (if used): 1px `border` top edge, horizontal padding equal to page margin, 12 vertical padding, bottom safe inset; grows with text scale; scroll content includes footer height + 16.

### Rules

- Content never sits under the bottom navigation, system navigation inset, or keyboard without bottom padding. Use the shared navigation clearance value (rendered bar height + 24); never hardcode 80 or 100.
- The page background is `canvas`; the app bar is the same colour (no separate surface).
- Do not nest a `Scaffold` inside a tab unless required for a full-screen route. The shell owns the bottom navigation; tab screens own their app bar and body.
- On medium/expanded windows, center the content and cap width. Do not stretch a phone layout edge to edge.
- Let the scaffold resize for the keyboard inset; scrollable forms dismiss the keyboard on drag; the focused field and sticky actions stay above the keyboard.
- Dialogs, bottom sheets, and snackbars include safe-bottom insets and remain scrollable when height is constrained.

### Today composition (target)

```
SUN, DEC 20                              [focus]  [tasks]
Good morning
One clear next step.
Level 4 · 1,280 XP  ────────────────────────────────────
3 of 7 commitments complete  ───────────────────────────

Top 3                                    Choose tasks
01  ☐  Write the weekly report
02  ☐  Review budget
03  ☐  Plan tomorrow

Habits                                     All habits
    Read                                         12 day streak        −  1 / 1  +
    Walk                                                               −  0 / 1  +

Tasks                                       All tasks
Overdue
    Renew insurance          Overdue
Due today
    Call the clinic
```

The Today screen has no panels, no circular progress ring, no coloured number badges, and no cards. Hierarchy comes from the date overline, serif greeting, hairline-separated progress lines, numbered Top 3, and flat rows.

**Module 1.8 implementation status (22 December 2026):** Today is migrated in `lib/features/today/presentation/today_screen.dart` using `LockinPage` (reading width and measured navigation clearance), an editorial date-overline/greeting header, quiet XP/progress metadata with 2px rules, flat numbered Top 3 rows, 72px habit rows, 64px task rows, and inline skeleton/empty/error states. A local `_TodaySectionHeading` stacks its action below the title at content widths below 320px or text scale above 1.4 to avoid the shared `LockinSectionHeading` overflowing at 320px/200% text; the shared component is unchanged. `TopThreePickerSheet` and `HabitCompletionButton` are restyled to Quiet Ledger tokens, and the habit stepper no longer uses the completion scale bounce. Meaningful haptics use the shared `lockinHaptic` helper for completion, Top 3, habit stepper, refresh, and navigation actions, honouring the persisted haptic preference with no duplicate triggers. No route, provider, database, or business-rule change was made.

**Module 1.11 implementation status (23 December 2026):** Today now reuses shared `HabitStreakBadge` for streak display, exposes `Complete <title>` / `Mark <title> open` checkbox semantics, wraps group labels with header semantics, emits the shared selection haptic once on every inline retry, and aligns the stacked section-heading action with the content edge. `TopThreePickerSheet` uses shared relative `dateLabel` copy with a `No due date` fallback and selection haptic on retry.

## 3. App bar

| Property | Value |
| --- | --- |
| Height | 56 |
| Background | `canvas` |
| Elevation | 0 |
| Title | None on standard pages; `titleM`/`titleL` on detail pages |
| Actions | 48x48 targets, 24px icons, 8px gap |
| Back icon | `arrow_back` |
| Divider | None by default; a 1px `border` appears only when content scrolls under it |

Rules:

- No two-line title inside the app bar. The old eyebrow + title column is removed because it clips at large text scales and repeats the page name.
- Maximum two visible actions plus an overflow menu. Move secondary actions into the menu.
- Use `tooltip`/semantics on every icon-only action.
- The primary create action ("New task", "New habit") lives here as a `+` icon with a tooltip, or as a labeled text action when space allows.
- Do not use a colored app bar or a gradient.

## 4. Bottom navigation

| Property | Value |
| --- | --- |
| Items | 5: Today, Tasks, Habits, Stats, Settings |
| Height | Minimum 64 + bottom safe inset; grows with text scale rather than clipping |
| Background | `canvas` |
| Top border | 1px `border` |
| Selected | `ink` icon + `ink` label + 24×2 `ink` indicator above the item |
| Unselected | `inkSecondary` icon + label |
| Icon | 24, 4 gap to label (`space1`) |
| Label | `labelM` (12/16), always visible; same weight selected and unselected |
| Touch target | Full item width, at least 48 high |
| Item padding | 4 horizontal, 8 vertical |
| Shadow | None |
| Radius | 0 |
| Margin | None; edge to edge, max width 720 centered on medium/expanded |

Rules:

- No floating bar, no rounded container, no gradient pill, no scale animation on selection.
- Selection changes colour and the indicator; the icon may swap to its filled pair.
- Preserve the existing five destinations and their order.
- Use Material `NavigationBar` if the flat treatment can be achieved through its theme; otherwise keep a custom bar with equivalent semantics. Remove the unused `navigationBarTheme` if the custom bar remains.
- The bar must not overlap the last row or the keyboard. Tab scroll views include bottom padding equal to the rendered bar height + 24.
- At 200% text scale the bar grows vertically; labels are never hidden, ellipsised, or shrunk. If labels cannot fit at 320px, destinations scroll horizontally with the selected item in view.

## 5. Section headers

A section header is typographic, not a decorated bar.

| Element | Style |
| --- | --- |
| Title | `titleL` (20/26), `ink` |
| Count / context | `bodyS`, `inkSecondary`, aligned right or after the title |
| Action | Text button, `labelL`, `ink`, 48 target |
| Divider | Optional 1px `border` below, aligned with content |
| Eyebrow | Removed by default; allowed only for real context |

Rules:

- No cyan bar, no glow, no uppercase eyebrow on every section.
- If the section is a distinct block, use a 1px top rule and 16px padding above/below. Do not wrap the section in a card.
- Section spacing: 32px before the header, 12px after.
- Actions are sentence case: "Choose tasks", "All tasks", "All habits".

**Module 1.7 implementation status (22 December 2026):** `LockinSectionHeading` in `lib/core/widgets/lockin_components.dart` is migrated to the Quiet Ledger. It removes the cyan bar and glow, renders the title in `titleL`/`ink` with header semantics, renders the optional `eyebrow` value as a sentence-case `bodyS`/`inkSecondary` context line after the title (allowed only for real context; call sites still need screen-by-screen removal of decorative labels), uses the 32-before/12-after section spacing, and keeps the existing optional text action (48px minimum target, `labelL`/`ink` through the theme). `LockinEyebrow` uses the uppercase `overline` token with `inkSecondary` and no accent colour; existing page-header usages still need to be removed or retained only for real context during screen migration.

**Module 1.11 implementation status (23 December 2026):** `LockinSectionHeading` horizontal padding is corrected to `EdgeInsets.fromLTRB(0, 32, 0, 12)` so titles and trailing actions align with the content edge rather than the previous 20px left / 12px right inset. Shared `LockinFormSectionLabel` and `lockinChoiceChip` were added to `lockin_components.dart` for the migrated forms and filter lanes.

## 6. Surfaces

A surface is a bounded area that needs to read as a distinct tool. It is not the default wrapper for content.

| Property | Value |
| --- | --- |
| Background | `surface` |
| Border | 1px `border` |
| Radius | 8 (12 for a large tool surface) |
| Padding | 20 |
| Shadow | None |
| Max per screen | One, excluding overlays |

Allowed uses:

- Focus timer.
- Weekly review editor.
- Auth form (optional; the form may sit directly on canvas).
- A single high-priority Today block, if it genuinely needs separation.

Not allowed:

- Every task/habit row.
- Every settings row.
- Every stats metric.
- Every list section.
- Decorative hero panels.

Emphasis: a surface may use a 1.5px `ink` border to indicate primary focus. It must not use a coloured border or glow.

**Module 1.7 implementation status (22 December 2026):** `LockinPanel` is migrated to a flat `surface` fill with a 1px `border` or 1.5px `ink` emphasis border, 8px radius, 20px (`space5`) default padding, and no gradient or shadow. The public `accent` flag is retained for compatibility and now maps to the ink emphasis border only; renaming it to `emphasis` is deferred until the existing feature-screen call sites are migrated. Legacy screens still place multiple panels on one screen; screen migration modules must reduce them to the allowed maximum of one surface per screen.

## 7. List rows

### 7.1 Task row

| Element | Specification |
| --- | --- |
| Height | Min 64, grows with text (use `minHeight`, never a fixed height) |
| Horizontal padding | Page margin: 20 compact / 24 medium / 32 expanded |
| Vertical padding | 8 |
| Leading | Checkbox 20px inside a 48×48 target, 4 gap to text (`space1`) |
| Title | `bodyL` (16/24), `ink`, wraps to 2 lines; completed: `inkSecondary` + strikethrough |
| Metadata | `bodyS` (13/18), `inkSecondary`; due date, category, priority; 4 below title; 8 gap between metadata items |
| Category | 6px dot + name, no chip |
| Priority | Flag icon 16 + label; functional colour allowed |
| Overdue | Danger text + warning icon + "Overdue" label |
| Trailing | Focus icon button 20 in a 48×48 target when open |
| Divider | 1px `border`, inset to text start (72px) |
| Background | `canvas` |
| Card | None |
| Swipe | Destructive swipe reveals `dangerTint` with delete icon; confirmation dialog |

Rules:

- No coloured 3px rail on the left.
- No card wrapper, no category chip, no shadow.
- The checkbox is the completion control; tapping the row opens the task. Do not make the whole row toggle completion.
- Independent controls (checkbox, trailing action) are separate 48×48 targets; metadata wraps before it squeezes the trailing target.
- Completed rows remain in place under their filter; they do not animate to a different section unless the filter changes.

**Module 1.9 implementation status (22 December 2026):** `TaskTile` implements this row flat on `canvas`: 64 minimum height growing with text, 48 target checkbox, `bodyL` title (completed `inkSecondary` + strikethrough), wrapping `bodyS` metadata (due label, 6px category dot + name, priority flag icon with coloured icon and `inkSecondary` label, danger overdue label/icon), 48 `Focus` action when open, and a 1px divider inset inside row content; trailing metadata text is `Flexible` so 320px/200% text scales without overflow. Swipe-to-delete uses `dangerTint` and the existing confirmation dialog. `TaskSectionHeader` renders due-date group labels as `titleL` ledger headings. Meaningful haptics use `lockinHaptic` for completion (`success`), uncompletion, open/focus, swipe, and delete confirmation.

### 7.2 Habit row

| Element | Specification |
| --- | --- |
| Height | Min 72, grows with text |
| Horizontal padding | Page margin: 20/24/32 |
| Vertical padding | 12 |
| Leading | None; title starts at page margin |
| Title | `bodyL`, `ink` |
| Schedule | `bodyS`, `inkSecondary`; 4 below title |
| Streak | `bodyS`, `inkSecondary`; "12 day streak" or "12 days" |
| Category | 6px dot + name, 8 gap to title (`space2`) |
| Progress | `bodyS` "2 of 3" when target > 1 |
| Trailing | Stepper: minus 48×48 target, count `numericM`/`titleM` min width 32, plus 48×48 target; icons 20 |
| Divider | 1px `border`, inset to text start |
| Card | None |

Rules:

- The stepper is the completion control. Both decrement and increment remain available; do not remove decrement.
- The two stepper targets never shrink below 48×48; the read-only count separates them so adjacent hit areas do not touch. Metadata wraps before the stepper squeezes.
- At full completion, the count uses `success` plus a check icon; the row does not change height.
- No circular completion button with a coloured fill.
- No category chip.

**Module 1.10 implementation status (22 December 2026):** `HabitTile`, `HabitScheduleLabel`, and `HabitStreakBadge` implement this row flat on `canvas`: 72 minimum height growing with text, `bodyL` title, wrapping `bodyS` metadata (schedule, 6px category dot + name, streak, `x of y` when target > 1), `InkWell` details target, 48px completion stepper reusing the existing `HabitCompletionButton`, and a 1px divider aligned to content. At content widths below 300px or text scale above 1.4 the stepper stacks below the row info; no `Card`, category `Chip`, or circular button remains. Haptics use `lockinHaptic` with the persisted preference: light on open, selection on step/uncompletion, and completion (`success`) at the target.

### 7.3 Settings row

| Element | Specification |
| --- | --- |
| Height | Min 64, grows with text |
| Horizontal padding | Page margin: 20/24/32 |
| Vertical padding | 12 |
| Leading | 20px icon in `inkSecondary`, optional; 8 gap to text (`space2`) |
| Title | `bodyL` or `titleM`, `ink` |
| Subtitle | `bodyS`, `inkSecondary`, max 2 lines, 4 below title |
| Trailing | Chevron 20px, switch, value, or action inside a 48×48 target |
| Divider | 1px `border`, inset 48 with a leading icon, page margin without |
| Card | None |

Group settings under plain section labels ("Account", "Appearance", "Motion & feedback", "About"). Do not wrap each row in a card. A group may have a single 1px top rule and bottom rule. Groups are separated by 32; the group label sits 24 above the group and 8 below the label (the first label after the page header uses only the page header gap). Rows grow vertically at 200% text; title and subtitle wrap rather than clip, and the trailing target stays at least 48×48.

### 7.4 Link row

Same as a settings row, with a trailing `chevron_right` and no switch. Use for Smart Calendar, Weekly review, Study Hub, Money Manager, Accountability, and More Tools.

**Module 1.12 implementation status (23 December 2026):** Statistics uses flat 72px `Smart Calendar` and `Weekly review` link rows with hairlines, `LockinPage` clearance, and preference-aware light haptics before pushing the preserved routes; no card wrapper remains.

### 7.5 Group headers

- `overline` style, `inkSecondary`, 24px above, 8px below.
- Use only when a group needs a label; do not repeat the page title.

## 8. Buttons

| Variant | Height | Fill | Border | Text | Use |
| --- | --- | --- | --- | --- | --- |
| Primary | 48 | `ink` | None | `onPrimary` (`canvas`) | One main action: Save, Start focus, Create |
| Secondary | 48 | Transparent | 1px `borderInteractive` | `ink` | Alternative action: Cancel, End session |
| Tertiary/text | 48 target | Transparent | None | `ink`, `labelL` | Inline actions: Retry, Choose tasks, All tasks |
| Destructive | 48 | `danger` | None | `onDanger` | Confirmed destructive action only |
| Destructive text | 48 target | Transparent | None | `danger` | Delete action in a menu/dialog trigger |
| Icon | 48x48 | Transparent | None | `ink`/`inkSecondary` | App bar and row actions |

Button labels use `labelL` (14/18, 600, tracking +0.1) in sentence case, never uppercase or italic. Use a minimum height of 48 and allow the button to grow with text scale rather than clipping; full-width form buttons may wrap to two lines at 200% text scale.

Dimensions across variants:

- Primary/secondary/destructive: min height 48, min width 48, horizontal padding 20 (`space5`), vertical padding 12 (`space3`); optional 20 icon with 8 gap to the label.
- Text/destructive text: 48-high tap lane (12 horizontal/vertical padding), optional 20 icon with 8 gap; inline, wrap in footers and dialogs.
- Icon-only: 48×48 target, icon 24 in the app bar/primary contexts or 20 in compact row contexts; icon centred; tooltip and semantics required.
- Keep at least 8 between independent adjacent buttons; keep 16 between a destructive action and a primary action in a menu/dialog, and 32 in forms. Destructive actions are separated from Cancel/Save.

Rules:

- Radius 8 for all buttons. No pills, no gradients, no elevation.
- Primary buttons may be full-width on auth/forms; otherwise they size to content with 20px horizontal padding.
- Do not place two primary buttons on one screen.
- Disabled: `disabledSurface` fill, `inkDisabled` text/icons, `borderDisabled` on outlined controls; no hover, press, or focus response. Outlined and text buttons remain transparent with `inkDisabled` text and no decorative hue shift.
- Hover and pressed: `stateHover`/`statePressed` overlays; on filled ink or destructive controls apply the same alpha byte to `onPrimary`/`onDanger`. No scale above 0.99.
- Icon buttons have tooltips and semantics. Do not use icon-only buttons for ambiguous actions.
- Retire the floating action button. Creation lives in the app bar or as an inline primary action in an empty state.

## 9. Inputs and forms

### 9.1 Text fields

| Property | Value |
| --- | --- |
| Height | 48 single-line, grows with text; multiline min 3 lines (~96), grows, no max fixed height |
| Fill | `inputBackground` (same value as `surface`) or transparent on `canvas` |
| Border | 1px `inputBorder` (same value as `borderInteractive`) |
| Radius | 8 |
| Focus | 2px `inputBorderFocus` (same value as `focusRing`) border, no glow |
| Label | `bodyS`, `inkSecondary`, above the field (4 gap), or floating label |
| Placeholder | `inputPlaceholder` (same value as `inkSecondary`) |
| Helper / error | `bodyS`, `inkSecondary`/`danger`, 4 below the field; error adds a `danger` border + error icon |
| Disabled | `inputBackgroundDisabled` fill, `inkDisabled` text, `borderDisabled` border, no focus ring |
| Padding | 12 vertical, 12 horizontal (`space3`) |
| Icons | Leading/trailing 20, 12 inset; icon ↔ text gap 8 |

Rules:

- Avoid filled grey blocks for every field; a bordered field on canvas is lighter and more editorial.
- Multiline fields have a minimum of 3 lines and 12px padding; scroll internally only beyond a sensible max height.
- Do not use a fixed height for single-line or multiline fields; the field grows with text scale and wraps/scales its internal content without clipping.
- Group related fields with 16px spacing; separate form sections with 32px.
- Labels are sentence case; hints are optional and never replace labels.
- Validation appears inline, next to the field, not only in a snackbar.

### 9.2 Form layout

- Max width 560 (auth forms 400), centered; page margin 20/24/32.
- One column on compact screens; forms remain single column on medium/expanded (labels may sit left of fields with a 24 gap on expanded).
- Section headings use `titleL`, not cards; 32 between sections, 16 between fields.
- Primary save action at the bottom, full width on compact screens; sticky footer per section 2.
- Destructive action (delete) is separated by 32px and uses `danger` text, never adjacent to Save without separation.
- Unsaved changes prompt on back/navigation if the form is dirty.
- Keep fields and primary actions reachable above the keyboard; scroll the focused field into view.

### 9.3 Search

- Search field 48 high, 8 radius, leading 20 search icon (12 start padding), trailing clear button 20 in a 48×48 target (4 end padding), 8 gap between icons and text; grows with text scale.
- Results update inline 16 below the field; no separate search button.
- Empty search state: "No results for 'query'." + a 48-high way to clear.
- Search is not a primary action; do not give it a filled primary style.

**Module 1.9 implementation status (22 December 2026):** `TaskFormScreen` is migrated to `LockinPage` form-width layout with a 56-high app-bar (`New task`/`Edit task`, back, save, and existing actions menu), flat section labels, bordered text fields, due-date chips in a 48-high lane, responsive start/duration time block, horizontally scrolling priority segmented control (`inkSecondary` labels, coloured flag icon), existing category picker and reminder controls, local skeleton and unavailable-error states, and preference-aware haptics for selection/save/archive/delete/discard/completion actions. New-form dirty tracking now compares controller text against the loaded baseline so focus/selection changes do not trigger the discard prompt; all save, validation, reminder-permission, archive, delete, completion-toggle, and discard flows are preserved.

**Module 1.10 implementation status (22 December 2026):** `HabitFormScreen` is migrated to `LockinPage` form-width layout with a 56-high app-bar (`New habit`/`Habit details`, back, save, and existing actions menu), flat `titleL` section labels, bordered text fields, a 48-high start-date control, horizontally scrolling schedule and priority segmented controls, wrapping weekday chips, existing category picker and reminder controls (including permission dialog/settings action), consistency and recent-history sections, local skeleton and unavailable-error states, and preference-aware haptics for selection/save/archive/delete/discard/back actions. Dirty tracking compares controller text against the loaded baseline and waits for the detail load, so focus or selection changes do not trigger spurious discard prompts; all create, edit, validation, weekday/frequency/target rules, reminder, archive, delete, and discard flows are preserved.

**Module 1.11 implementation status (23 December 2026):** `TaskFormScreen` and `HabitFormScreen` now reuse shared `LockinFormSectionLabel`, `lockinChoiceChip` (TaskForm due-date chips), and `LockinEmptyState` (load/unavailable states) instead of duplicated local widgets and chip styling. Weekday `FilterChip` controls and all form layouts/flows remain unchanged.

## 10. Selection controls

### Checkbox

- 20px box, 4px radius, 1.5px `borderInteractive`.
- Checked: `ink` fill, `onPrimary` check.
- Disabled: `disabledSurface` fill, `inkDisabled` check, `borderDisabled` border.
- Touch target 48x48; the visual box is centred in the target. 4 gap to a task-row title, 8 to a standalone label.
- Label is part of the row, not a separate text node with a tiny target.

### Switch

- Material 3 switch (~52×32 visual) with `ink` selected track and `onPrimary` thumb when on; 48×48 target.
- Unselected: `surfaceMuted` track, `borderInteractive` outline, `ink` thumb.
- Disabled: `disabledSurface` track, `inkDisabled` thumb, `borderDisabled` outline.
- No accent colour.
- Row tap toggles the switch; the switch itself remains a 48x48 target; 8 spacing before/after. Rows grow with text.

### Segmented control

- Visual height 40, 48-high interactive target, radius 8, 1px `borderInteractive`; 12 horizontal padding per segment, optional 16 icon with 4 gap to label.
- Selected: `ink` fill, `onPrimary` text (same value as `canvas`).
- Unselected: transparent, `inkSecondary` text.
- Disabled: `disabledSurface` fill, `inkDisabled` text, `borderDisabled` border.
- No pastel `primaryContainer`.
- Use for 2–4 mutually exclusive options (theme mode, stats period, task filter).
- Segments are contiguous but tap lanes never overlap; on narrow screens or 200% text, allow horizontal scroll or replace with a menu; never squeeze labels.

### Chips

- Visual height 32 (grows with text), 48-high touch lane, radius 8, 1px `borderInteractive`; 12 horizontal padding, optional 16 icon with 4 gap to label; 8 gap between chips.
- Selected: `ink` fill, `onPrimary` text (same value as `canvas`).
- Unselected: transparent, `ink` text.
- Disabled: `disabledSurface` fill, `inkDisabled` text, `borderDisabled` border.
- Use only for filters (task completion, category, habit filter).
- Do not use chips for categories in rows; use a dot + text.
- Do not use chips for decorative metadata.
- Filter rows scroll horizontally when needed; tap lanes are 48 high and never overlap.

### Sliders

- Track 4px, `borderInteractive` inactive, `ink` active; thumb 20px, `ink`; track inset 10 at both ends.
- 48-high touch band; thumb hit area at least 48×48.
- Disabled: `borderDisabled` inactive track, `inkDisabled` active track and thumb.
- Value label uses tabular figures; 8 gap above the slider; the value label is not interactive.

## 11. Progress and data display

### Linear progress

- Height 2px in rows, 4px for a hero/progress summary.
- Fill `ink`; track `surfaceMuted`.
- Radius 2.
- No gradient.
- Label the value in text: "3 of 7", "42%"; label sits 8 above the bar.
- Expose semantics: label + value.

### Circular progress

- Only for the focus timer or a single daily ring; initial load 24 diameter, action loading inside a button 16 diameter, stroke 4px (6px maximum), `ink`; track `border`.
- No glow, no gradient, no multi-colour sweep.
- Center label uses tabular figures.
- Focus ring is a special case: diameter = `clamp(min(content width, available height × 0.48), 160, 320)`, max 320, stroke 4, inner padding 16.

### Metric display

- Value: `numericL` or `numericM`, `ink`, tabular.
- Label: `bodyS`, `inkSecondary`, 4 below the value.
- Optional detail: `bodyS`, `inkSecondary`, max 2 lines, 4 below the label.
- Metric grid: 2 columns on compact/medium, 4 on expanded; falls back to fewer columns when text scale ≥1.5×; cells separated by 1px hairlines rather than cards; cell padding 12 horizontal/vertical, min height 88.

### Bar chart

- Bars: `ink` or a neutral step, 2px top radius, 8–16px wide.
- Plot height min 160, full content width; baseline 1px `border`.
- Labels: `overline` or `bodyS`, `inkSecondary`.
- No gradient, no 3D, no shadows.
- Provide a text summary and per-bar tooltip/semantics.
- Empty state: "No activity in this period." Do not render zero-height bars without explanation.

### Heatmap

- Cell 10–12px, gap 3px, radius 2.
- Five neutral levels from the data-visualisation scale.
- Legend row 24 high: "Less" → five swatches → "More".
- Tap/focus a cell to show date + count.
- Provide a text summary ("42 active days in the last 12 months").
- Horizontal scroll on compact screens (8 bottom padding on the scroll lane); do not shrink cells below 10px.

### Gamification

- Present as quiet metadata, not a panel:
  - "Level 4 · 1,280 XP" in `bodyS`/`labelM`.
  - A 2px progress rule beneath, `ink` on `surfaceMuted`.
- Achievements may appear in Stats as a small count or a short list. No trophy illustrations, no glow, no confetti.
- Keep the existing XP and achievement logic unchanged.

**Module 1.12 implementation status (23 December 2026):** Statistics (`lib/features/stats/presentation/stats_screen.dart`) implements the Quiet Ledger data-display patterns with `LockinPage` data width: a 2/4-column hairline metric grid (1/2 columns at >=1.5x text scale and 320px), quiet gamification metadata with a 2px ink-on-surfaceMuted rule, flat `chartPrimary` bar charts for Focus/task/habit trends (2px top radius, 1px border baseline, plot min height 160, `bodyS` labels, summaries, per-bar tooltips/semantics, `No activity in this period.` empty copy, no passive animation), and a neutral 5-level 12-month heatmap (12px cells, 3px gap, 2px radius, keyed legend, active-day summary, horizontal scroll lane, per-cell date/count semantics and tap snackbar/haptic). All existing values, calculations, providers, and copy are preserved.

## 12. Overlays

### Dialog

- Max width 480; min side inset 20 compact / 24 medium and expanded; width never exceeds available width minus safe insets.
- Background `surface`, 1px `border`, radius 12.
- Padding 24 (`space6`); optional 24 icon and 48×48 close target.
- Title `titleL` (20/26) with 12 gap to body; body `bodyM` (14/22).
- Body scrolls when height is constrained; clamp height to available space minus safe insets.
- Actions right-aligned, 8px gap, min 48 high; wrap or stack when labels do not fit; destructive action uses `danger` fill and is separated from Cancel by at least 16.
- Scrim `scrim`.
- No shadow beyond a minimal overlay shadow.

### Bottom sheet

- Background `surface`, radius 16 on top corners only; 1px `border`.
- Full width on compact; max width 640 centered on medium/expanded.
- Drag handle 32×4, `borderStrong`; 8 top offset, 16 to content.
- Padding 20 sides and top, bottom safe inset + 20; optional close/dismiss 48×48 target.
- Content scrolls when taller than available height; clamp height to available space minus top safe inset; lifts above the keyboard inset; grows with text scale.
- Use for pickers, filters, and short forms. Use a full-screen page for long forms.
- No full-width rounded floating sheet with a shadow.

### Menu

- Background `surface`, 1px `border`, radius 8.
- Item min height 48, 12 horizontal/vertical padding; optional 20 icon with 8 gap; `bodyM`/`titleS`; grows with text.
- Min width 160, max width 320 or field width; width at least the anchor field width.
- Destructive item uses `danger` text; separated from ordinary items when adjacent.
- No coloured icons by default.

### Snackbar

- Background `surfaceInverse`, text `onSurfaceInverse`, radius 8, min height 48; padding 16 horizontal / 12 vertical.
- `bodyM` (14/22), action `labelL` (14/18) with 8 gap from text and a 48×48 target; grows vertically at 200% text.
- Side margin 20 compact / 24 medium+, max width 560 centered on expanded.
- Positioned 8 above the bottom navigation/safe area, or 16 above bottom safe area with no navigation; grows with text scale.
- No floating shadow; the inverse surface provides contrast.
- Use for transient confirmations and errors. Do not use a snackbar as the only validation for a form.

## 13. Empty, error, and loading states

### Empty state

Two variants:

**Full-page**

- Centered, max width 360.
- Vertical padding 48 (`space12`); large centered states on expanded widths may use 64 (`space16`); no horizontal padding beyond the page margin.
- Icon: 32px outlined, `inkSecondary`; no circle, no coloured background; 16 gap to title.
- Title: `titleL` (20/26), `ink`; 8 gap to message.
- Message: `bodyM` (14/22), `inkSecondary`; wraps freely (no fixed line cap); 24 gap to action.
- Action: text button or primary button, 48 target.
- Scrolls with the page when taller than the viewport (for example at 200% text).

**Inline**

- Left-aligned at page margin; vertical padding 8–12.
- Icon 20px, `inkSecondary`/`danger`, 8 gap to message.
- Message `bodyM`, `inkSecondary`; 8 gap to an inline text action with a 48-high tap lane.
- No card.

### Error state

- Same layout as empty, with a `danger` icon.
- Title: what failed ("Tasks couldn't load.").
- Message: what to do ("Try again. Your data is stored on this device.").
- Action: "Retry".
- Do not use a red background or a full red panel.

### Loading

- List/detail loading: skeleton blocks (`surfaceMuted`, radius 8) matching the final layout and target row minimum heights. Text bars 16 (title) / 12 (meta) high, 8 gap between bars; placeholders grow with the row. Static or a 1.2s opacity pulse; no shimmer gradient; static under reduced motion.
- Action loading: 16px circular indicator inside the button, or a disabled button with a label.
- Initial app load: centered 24px indicator on `canvas`; no logo animation.
- Do not show a spinner for content that can use a skeleton.

**Module 1.7 audit status (22 December 2026):** `EmptyState` and error-state patterns were audited only; they were intentionally not redesigned in Module 1.7. Findings:

- `lib/core/widgets/empty_state.dart` still renders the legacy 80px `primaryContainer` circle with a 36px primary icon and a 24px uniform padding; it has no 360px max-width/48px vertical padding contract, no inline variant, no danger error icon treatment, and no loading skeleton substitution. Its title uses `titleLarge`; copy and spacing vary from section 13.
- `EmptyState` is used only in Habits (error + empty), Tasks (error + empty), and the habit/task detail-form error states. Many screens bypass it: Accountability and Profile use bare `Text`/`Center(Text)` errors, Money Manager and Study Hub use simple centered text, Stats/Calendar/Focus/Today use custom text-button retry labels, and Weekly Review uses a private `_InlineMessage`. Empty and loading copies are inconsistent across screens.
- Required follow-up: introduce the shared full-page and inline empty/error patterns from this section, retire the coloured circle, standardise copy/action placement, and migrate call sites during the feature-screen modules. No new error-state abstraction was added in Module 1.7.

**Module 1.8 status (22 December 2026):** Today implements the section 13 inline empty/error and skeleton loading patterns locally with Quiet Ledger tokens and copy (no shared `EmptyState` change). The shared `EmptyState` and error/loading components remain legacy for other screens.

**Module 1.9 status (22 December 2026):** Tasks list, its create/edit form, and `TaskSectionHeader` use local Quiet Ledger skeleton and full-page empty/error treatments (max width 360, 48 vertical padding, danger icon, retry/clear-filter actions) matching this section; no shared `EmptyState`/`LockinEmptyState` change was made, so the shared component remains legacy for later screens.

**Module 1.10 status (22 December 2026):** Habits list and its create/edit form use local Quiet Ledger skeleton and full-page empty/error/unavailable treatments (max width 360, 48 vertical padding, 32 icon, standard copy and retry/back/create actions) matching this section; no shared `EmptyState`/`LockinEmptyState` change was made, so the shared component remains legacy for later screens.

**Module 1.11 status (23 December 2026):** The full-page Quiet Ledger empty/error treatment is extracted as shared `LockinEmptyState` in `lockin_components.dart` (max width 360, 48 vertical padding, 32 outlined icon with `inkSecondary`/`danger`, `titleL`/`bodyM` copy, optional 48-high action) and used by the Tasks and Habits lists and forms. Inline states and skeletons remain local to each screen for now; legacy `EmptyState` remains for other screens until their modules migrate.

**Module 1.12 status (23 December 2026):** Statistics uses a local `LockinSkeleton` loading layout and the shared `LockinEmptyState` error/retry state (`Statistics could not load` / `Try loading your statistics again.` / `Retry`). Inline states and skeletons remain local to each screen; legacy `EmptyState` remains for later screens.

## 14. Focus screen

Focus is the one screen allowed to be dramatic through scale, not colour.

| Element | Specification |
| --- | --- |
| Background | `canvas`; full-screen route, no bottom navigation |
| Page layout | Single centered column max width 560; page margin 20/24/32; content top 16/20 below the 56-high top bar; bottom clearance = bottom safe inset + 24 |
| Top bar | Close/back + overflow (48×48 targets); no title |
| Task context | `bodyM`, `inkSecondary`, above the timer; 16 gap to ring |
| Timer | `timer` (64/64), `ink`, tabular figures; may step to 72/72 on expanded widths; scale down via `FittedBox` if needed |
| Ring | 4px `ink` on `border` track; no gradient/glow; diameter = `clamp(min(content width, available height × 0.48), 160, 320)`; max 320; inner padding 16 |
| Status | `bodyS`; running: `info` dot + "Focus active"; paused: "Paused"; 16 below ring |
| Primary control | 56 high primary button: "Pause" / "Resume"; min width 160, max width 280; 24 horizontal padding |
| Secondary control | 48 high secondary button: "End session"; same max width; 20 horizontal padding |
| Control stack | 24 from status/timer block to controls; 12 between controls; optional 20 icon with 8 gap; grows/wraps with text |
| Blocking summary | `bodyS`, `inkSecondary`; 24 below controls; 48-high link row to Focus apps |
| Completion summary | Calm editorial summary max width 360: duration, task, 24 gaps, 48-high "Done" primary action |

Rules:

- Remove the sweep gradient, glow, and monospace timer.
- Do not use a full-screen coloured background.
- The timer remains readable at a glance; no decorative rings or particles.
- Size the ring from available width and available height (max 320px). Keep the timer inside a `FittedBox(fit: BoxFit.scaleDown)` within the ring so large text scales do not clip the digits.
- Scroll the centered column when content or 200% text exceeds the available height; short landscape constrains the ring by height.
- Preserve pause/resume/end, task linking, blocking status, and session persistence.

## 15. Authentication screens

- Background `canvas`, no panel/accent surface; full-screen route (no bottom navigation).
- Wordmark "Lockin" in Newsreader, 32px, `ink`, top-left or centered.
- Title `displayM` (26/32); subtitle `bodyM`, `inkSecondary`, 8 below the title.
- Form max width 400, centered; page margin 20/24/32; content top 20 compact / 24 medium and expanded; 16 between fields; 24 from subtitle to form; vertical page padding 48; bottom clearance = bottom safe inset + 32.
- Primary action full width, min height 48, grows with text and may wrap to two lines.
- Secondary links (`Forgot password?`, `Create account`) are text buttons with 48-high tap lanes.
- Inline error message above the primary action, 16 apart; no red panel.
- Scrolls and keeps the focused field and primary action above the keyboard.
- Email verification and reset screens use the same scaffold.
- Preserve all auth states, validation, and routing.

## 16. Weekly review

Weekly review is the most editorial screen: it should feel like a page in a notebook.

- Page content max width 720 (reflective/reading column), centered; page margin 20/24/32; full-screen route, bottom clearance = bottom safe inset + 32.
- Page title `displayL`: "Weekly review", top content padding 20/24; header bottom 24.
- Week range `bodyS`, `inkSecondary`; previous/next 48×48 icon buttons; "This week" text action min 48 high.
- Summary: 3–4 metrics in a hairline grid (2 columns compact, up to 4 on expanded; stacks further at large text), cells min height 88, 12 padding, `numericM` values with `bodyS` labels 4 below; 32 below to the first reflection section.
- Reflection prompts: `displayM` Newsreader questions, multiline fields min 96 high with 8px radius, 8 below prompt, 32 between sections, 1px rule between sections where needed.
- Next-week priorities: numbered list, 1–3 items, add/remove controls with 48×48 targets, reorder affordance; numbered column 32 wide with 8 gap; row min 56.
- Save action: primary button at the bottom or in the app bar; clear saved/unsaved state; keep reachable above the keyboard and in a sticky footer per section 2 if used.
- No cards around each prompt. Use 32px section spacing and a 1px rule between sections.
- Preserve all saved text, week navigation, and priority behaviour.

## 17. Secondary tools

These screens must feel part of Lockin without competing with the daily loop. Use the same page, row, form, and empty-state patterns. Exact per-screen margins, header spacing, section spacing, row dimensions, grouping, bottom clearance, and responsive behaviour are in `FOUNDATIONS.md` section 4.6.

### Calendar

- Page content max width 720, centered; page margin 20/24/32; full-screen route, bottom clearance = bottom safe inset + 32.
- Month navigation row min 48: previous/next 48×48 icon buttons, month/year `titleM` centered, "Today" text action min 48 high; 8 to weekday labels, 8 to grid.
- Month grid with 7 equal columns spanning the content column (cell width = content/7, min 40 at 320px — documented exception), min cell height 48, 1px `border` lines, 4 inner padding; cell content grows with text.
- Selected day: `ink` fill, `canvas` text.
- Today: 1px `ink` ring, no fill.
- Activity markers: 2–6px `inkSecondary` bars or dots; no rainbow category colours.
- 24 below grid to selected-day header (`titleL`) with 12 below; day task/habit rows reuse the 64/72 row specs; inline empty state 20 icon + 8 gap + 16 vertical padding; no FAB (create in app bar).
- Week/day views use the same typography and hairlines.
- Preserve month/week/day navigation and task/habit actions.

### Study Hub

- Page content max width 720, centered; page margin 20/24/32; search field capped at 560 aligned to content start; full-screen route, bottom clearance = bottom safe inset + 32.
- Search field at the top (48 high); results as rows min 72 with 40×56 book cover, title, author, and a 48×48 save action; cover → text gap 16; row vertical padding 8; divider inset 76 (page margin + cover + 16).
- Search → tabs/results gap 16; where tabs/segmented are present, visual height 40 in a 48 tap lane.
- Book covers are the only imagery; give them a 1px border and 4 radius.
- Saved library: list rows with dividers, not cards; section header `titleL` with 32 before (16 for the first section after search) and 12 after.
- Empty state: "No saved books." + "Search Open Library" (full-page empty max width 360, vertical padding 48; inline search-empty 8 gap + 48-high clear action).
- Preserve search, save, remove, and offline storage.

### Money Manager

- Ledger max width 720, centered; forms max width 560; page margin 20/24/32; full-screen route, bottom clearance = bottom safe inset + 32.
- Treat it as a ledger: date, description, category, amount.
- Amounts right-aligned, tabular figures; income `success`, expense `danger`, with a sign and label; never wrapped mid-number or truncated; rows grow with text.
- Summary header: balance/net as a large number (`numericL` tabular) with a 4 gap from its label, 16 gap to the income/expense two-column row (16 column gap); 24 below to the first section; no card.
- Transactions as rows min 64 (vertical padding 8, description `bodyL`, date/category `bodyS` 4 below); 1px hairline inset to page margin; not cards.
- Budgets and savings goals as progress rows min 72 (vertical padding 12) with 4px bars 8 below the text block and trailing values `bodyS`/`numericM`.
- Empty state max width 360, vertical padding 48; create action in the app bar + empty state; no FAB.
- Preserve all calculations and local storage.

### Accountability

- Page content max width 720, centered; page margin 20/24/32; full-screen route, bottom clearance = bottom safe inset + 32.
- Groups as rows min 72 (vertical padding 12) with name `bodyL`, metadata/challenge status `bodyS` 4 below, member avatars 32px with 8 gap (wrap rather than shrink), and trailing chevron 20 in a 48×48 target.
- Member fallback initials on `surfaceMuted`; avatar diameter 32.
- Challenge rows min 72: title `bodyL`, metadata `bodyS` 4 below, 8 gap to 4px progress bar and text; optional trailing value `numericM`/`bodyS`.
- No cards around every group; use hairlines and 32px section spacing (12 after section header).
- Empty state max width 360, vertical padding 48; create action in app bar + empty state; no FAB.
- Preserve local group/member/challenge behaviour.

### Profile and personalization

- Full-screen route; form max width 560, centered; page margin 20/24/32; body top 16/20 below the app-bar detail title; bottom clearance = bottom safe inset + 32.
- Avatar 72px, 1px `border`; 16 gap to the edit action as a text button (min 48 high); 24 below to the first form section.
- Form sections: Identity, Goals, Focus preferences; section header `titleL` with 32 before and 12 after; 16 between fields; label/helper gaps 4.
- Goals as plain tags or rows with 8 gap wrap, not coloured chips.
- Save button primary, full width on compact; sticky footer per section 2 if used; unsaved changes warning.
- Preserve image picking, local profile storage, and personalization fields.

### More tools

- A simple list of link rows (min 64 high): Study Hub, Money Manager.
- One short context line at the top, `bodyM`, `inkSecondary`, with 24 below to the list.
- Link rows reuse the settings-row dimensions (page margin horizontal padding, 12 vertical, trailing chevron in a 48×48 target).
- No intro panel or accent surface.

## 18. Do and do not

| Do | Do not |
| --- | --- |
| Use one ink primary action | Use blue/cyan gradients or glows |
| Use hairlines and whitespace | Wrap every row in a card |
| Use serif for page titles | Use serif for body, buttons, or data |
| Use functional colour with icon + text | Use colour as the only state cue |
| Use `space1`–`space16` spacing tokens | Use arbitrary 10/14/18/22 spacing or hardcoded row heights |
| Use 8px radii for controls | Use 16/24px radii on everything |
| Use flat rows with dividers | Use floating rounded containers |
| Use sentence case | Use uppercase eyebrows on every screen |
| Keep 48px touch targets | Shrink controls to fit a dense layout |
| Use tabular figures for numbers | Use proportional figures in tables/timers |

## 19. Component acceptance checklist

Before a component is considered ready:

- It uses only tokens from `FOUNDATIONS.md` section 4 (spacing, dimensions, radius, elevation, motion) and has no arbitrary padding or hardcoded height.
- Its text uses only the approved Archivo/Newsreader tokens with no baked colour.
- It has light and dark values, both contrast-checked.
- It works at 320px width and 200% text scale; text-bearing controls grow or wrap rather than clip.
- It has a clear focus state and 48px targets, with at least 8px between independent adjacent hit areas.
- It has loading, empty, error, and disabled states where relevant.
- It uses semantics and does not rely on colour alone.
- It respects reduced motion.
- It does not introduce a new radius, shadow, gradient, or decorative colour.
- It preserves the underlying feature and data behaviour.
- It satisfies the layout consistency checklist in `FOUNDATIONS.md` section 4.9.

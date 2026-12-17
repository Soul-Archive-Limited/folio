# Batch P report — three designs: Classic, Daylight and Atlas

_8 December 2026. One TestFlight build where testers choose between the original design and two new ones. App Store Connect stayed signed out, as before._

```
PHASE P REPORT
Built:
- A design switch with three options (SPEC §6.23; DECISIONS 322–323):
  · Classic — Folio 1.0 exactly as it was (four tabs, aura, month grid, day panel).
  · Daylight — calendar first: lilac sky with drifting clouds, round day cells (photo days are
    photo circles), and under the month the selected day's Journal, To-do and Calendar
    sections. "Add a to-do for this day" right under the day (understands "6pm",
    "tomorrow", "Friday"; a plain line goes on the day you're looking at — DECISIONS 326).
  · Atlas — memories first, always dark: the month's latest photo as a cover with the whole
    month name, a contact sheet of days, Today and On this day; a day opens full screen with
    page cards, "Add a page", to-dos, events and "One more line about this day…".
    Journal → Months shows every month as a photo album cover.
  · Tonight tab (Daylight and Atlas): how the day felt (the five mood rings), one optional
    line, "Keep today as Good" saves an ordinary page; today's open to-dos with move to
    tomorrow; this month's days so far. No streaks or scores (DECISIONS 325). In Atlas the
    title is "Day N": day of the year or days with Folio, by choice (DECISIONS 329).
- Choosing a design (DECISIONS 324):
  · Onboarding step 4 "Pick your look": three questions (planning? memories? mostly
    writing?), one card per design with a drawing, what it's for, who will like it and its
    highlights. "What will you keep here?" suggests one (tasks → Daylight, memories/travel →
    Atlas, old diaries/gratitude → Classic) and says why; it's applied live.
  · Profile → Design (its own row on the Profile root, and in settings search).
  · People already using Folio see a one-time "Folio has two new looks" sheet.
- Beta feedback: "Which look do you prefer?" — in Profile → Design, and asked once three days
  after the new looks appear. Sent by email (Mail shows it first); it carries days used per
  design and the version, nothing from the diary. No analytics (DECISIONS 328).
- No data risk: designs are display-only and device-only. Every design writes through the
  same store calls, so pages, to-dos, moods and photos are the same records everywhere,
  sync and encrypt as before, and show on the web and older builds (DECISIONS 323).
- Fixes found while testing by hand: Daylight's add field sat behind the keyboard (now scrolls
  above it); a plain line went to the To-do inbox (now the selected day); "today" typed under
  another day went on that day (now today); Atlas's line bar let text show through (now an
  iOS 26 safeAreaBar with a hard edge — DECISIONS 327); sentence notes no longer in capitals.

Files changed: ~50 — new: Features/Design (9), Features/Daylight (6), Features/Atlas (12),
  Features/Tonight (5), DesignSystem/Background/DaylightSky + AtlasBackdrop, 6 colour sets,
  Onboarding/OnboardingDesignStep; edited: AppRootView, MainTabView, AppTab, TabRouter,
  AuraBackground, DayCell (+ overlays), DayPanel, CalendarScreen, CalendarModel, Journal
  (model, controls, screen), Profile (page list, rows, Appearance), TourOverlay,
  QuickAddParser (namesDay), onboarding model/view/look step, docs.

Screenshots / recordings: docs/screenshots/batch-p/ — classic-/daylight-calendar,
  daylight-tonight, design-picker, onboarding-design (light + dark); atlas-calendar,
  atlas-journal-months, atlas-tonight (Atlas is always dark).

Tests: unit 285/285 passed (new DesignTests: 10). UI 15/15 passed after one fix
  (6 skipped by their own gates; live sync and recordings not run): new
  DesignSwitchUITests (Classic → Daylight → Atlas → Classic, everything written in one
  design found in the others); OnboardingUITests covers the design step and its
  suggestion. EntryActionsUITests.testDayCellMenuStillOpens failed only because it had no
  fixed date (it looked for 15 October in December) — pinned to 27 Oct 2026, passes.
  Build: 0 errors, 0 warnings.

Security: no new network calls, keys or third-party code. Feedback is a mailto the person
  sends themselves. gitleaks pre-commit hook ran on the commit.

Deviations from SPEC: none — §6.23 added for the designs; the web app keeps one design.

Manual steps needed from the owner:
1. Done: 1.0.0 (157) is uploaded, with the redesigned Design page (155 and 154 are older —
   use 157).
2. In App Store Connect → TestFlight, add build 157 to the Friends group (after the
   earlier build's review, if it is still waiting).
3. Tell testers: Profile → Design switches between Classic, Daylight and Atlas any time, and
   "Tell us which you prefer" sends you their choice by email.

Open questions for the Architect:
1. Once testers have chosen, keep all three designs or retire one?
2. Should the web app get the winning design?

Known issues:
1. The design is per device: an iPad and an iPhone can show different designs (by design).
2. The real-iPhone Instruments pass is still open from Batch O.

Next phase ready: yes
```

---

## Batch P polish — Daylight and Atlas match their previews (2026-12-09)

Owner: "the design preview seems more premium and polished… properly design the whole app…
polish everything properly in both of this new design."

What changed (Classic untouched; DECISIONS 331–333, SPEC §6.23):
- **Calendar.** Each design draws its own day: Daylight round days (dimmed photo circles with
  white numbers, white past days, ringed days ahead, accent-ringed today, solid selected day,
  up to three dots for page · to-dos · events); Atlas contact-sheet frames (photo or tile,
  date top-left, one dot, lilac ring on today, dimmed future). Daylight's month sits on the
  sky under the month's cover photo (grey and lilac, fading out) and the day on a white
  sheet with a grabber; Atlas lost the navy glow.
- **Day panel (Daylight).** Date and summary, JOURNAL page cards (photo, time, place, mood
  chip, "+ Write"), TO-DO rows with time pills and a soft field with a dark "+", CALENDAR
  event cards, On this day.
- **Tab bar.** Four tabs plus a separate "+" glass circle that opens "Add to <day>" (page,
  to-do, speak, scan). Profile moved to a round button on the calendar and opens as a sheet
  with Done (iOS showed "More" with five tabs plus "+"). The tour points at both.
- **Pages, Journal, To-do, Tonight.** Full-bleed 420 pt photo at the top of a page with a
  32 pt title; Journal "N pages this December", an On this day photo card and (Daylight)
  white cards; To-do summary and flat rows; Tonight over a photo of the day with a frosted
  (Daylight) or glass (Atlas) check-in and a big mood word.
- **Design page.** The small iPhones show the "+" circle for Daylight and Atlas.
- Moods stay ring glyphs (the previews' faces were not copied); colours are asset colour
  sets, not hex in code.

Tests: unit 286 tests in 62 suites pass (the tab test now expects four tabs and the "+"
  circle); DesignSwitchUITests (opens Profile from the calendar button in Daylight and Atlas)
  and OnboardingUITests pass. Build: 0 errors.

Checked by hand in the Simulator (with the previews' own photos): every Daylight and Atlas
  tab, the Add sheet → composer, Profile sheet → Design → switching to Classic and back.

Manual steps needed from the owner:
1. Done: 1.0.0 (165) is uploaded with all of the polish and the design guide (159, 161 and 163 are older). Install it from TestFlight and look through both designs.
2. Done (11 Dec): 1.0.0 (165) is in Friends, status Testing, with a What to Test note about the designs.

Second pass (DECISIONS 334): all Daylight and Atlas screens re-checked against the 22
  references and in dark mode — dark past days, Tonight in dark, header contrast over the
  photo sky, chips on bright photos and On this day's repeated line fixed.

Design guide (DECISIONS 335, owner: "a tutorial only once when he switches for the first
  time"): five steps per design over the real screen — Daylight: month, the day, +, Tonight,
  Profile; Atlas: cover, contact sheet, +, Tonight, Profile. Shows after the Profile sheet
  closes, Skip any time, never again for that design, never on top of the onboarding tour.
  Checked in the Simulator: first launch in Daylight, switching to Atlas from Profile, and
  relaunching both (it stays away). DesignGuideTests (4) added; 290 unit tests pass, design
  switch and onboarding UI tests pass.

Final checks (DECISIONS 336): the first-run tour in Daylight and Atlas (its + and Profile
  steps ring the new controls), accessibility text sizes, and iPad (11-inch) in both designs —
  all fine. Fixed: the design colours are in `shared/design-tokens.json` (the colour script
  would have deleted them), Atlas's tip no longer shows during the tour, and the empty Atlas
  cover is charcoal instead of navy.

Owner review of 1.0.0 (165), 17 Dec (DECISIONS 337–341):
  - One tab bar in every design, after the owner's two references: a glass pill of four tabs
    (the chosen one named) and a colour-filled "+" circle beside it. Classic's floating "+" is gone.
  - Theme colour in every design: Ink, eight presets or any colour from the wheel (AA-checked).
  - Fixed: black note text at half height in dark mode; Save's label; Daylight opening on one
    week after a switch ("didn't load properly"); Daylight's sheet running into the week row
    and blending into the sky; Today stretching Daylight's calendar; Profile's title and Done
    touching the sheet's edge; To-do's chips touching the screen edge; Atlas's narrower margins.
  - Checked in the Simulator: every tab in all three designs, "+" → Add sheet, design switch
    with the guide, the theme presets and the wheel. API tests 95/95; website checks 28/28.

Known issues:
1. Journal and To-do no longer shrink the tab bar when scrolling (the new bar keeps its size).

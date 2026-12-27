# Folio — Handoff

The next session starts here. Read this, then `CLAUDE.md`, `docs/SPEC.md`, `docs/PHASES.md` and the last entries of `docs/DECISIONS.md`. Updated at the end of every batch.

_Last updated: 2026-12-27: the build 178 crash is fixed (DECISIONS 364); App Store header and search picture (365). Five languages are ready for the update after 1.0.0 (366–369), not uploaded. **Do not submit 178, 199 or 203: all three have the crash.**_

## Launch list (24 Dec, DECISIONS 347)
- **Done:** App Store text and screenshots (`docs/APPSTORE.md`, `docs/appstore/`), invite wording, Astro 7.4.9 and svgo parser overrides, the date-proof celebrations test, iPad To-do beside the sidebar.
- **TestFlight 1.0.0 (206)** uploaded 27 Dec from this Mac (commit 0e20ab0): the locked-iPhone crash fix (DECISIONS 364) and everything before it. **This is the one to submit.** 306 unit tests, 19 crypto tests and 19 UI tests passed on it.
- **Translations (27 Dec 2026, DECISIONS 366–369): done in the code, not in a build and not in App Store Connect.** German, Spanish, Italian, Brazilian Portuguese and Japanese: app, widgets, share sheet, Siri phrases, quick add, store text and store pictures. **Next:** a native speaker reads each language; then, after 1.0.0 is approved, a new build and the five languages on the page (`docs/APPSTORE.md`, Languages). Ask the owner before either. Still English: website, web app, legal pages, sign-in emails.
- **UI tests and saved folds:** `-FolioResetData` now also clears the Journal and To-do folds. The tap-everything sweep leaves them folded in the Simulator, and two tests then failed looking for hidden rows.
- **TestFlight 1.0.0 (178)** uploaded 24 Dec from this Mac (`scripts/testflight.sh`, commit 13aa358; no Xcode Cloud hours used): 173 plus the iPad To-do fix. Has the locked-iPhone crash (DECISIONS 364); do not submit. Not yet added to Owner / Friends: the owner adds it in App Store Connect with a What to Test note. The GitHub iOS check on that commit never got a Mac runner (re-run asked for); 297 unit tests and the To-do UI tests passed locally. On 19 Dec both iOS runs were cancelled at about 46 minutes, so the last green one is 10 Dec.
- **After 178 (25 Dec, DECISIONS 354–356):** needs a new TestFlight build (ask the owner first), fresh App Store screenshots (the old ones show the mood ring), and the tap-everything sweeps on the final build.
- **App Store Connect, seen 25 Dec (read-only):** agreements, tax, bank, trader status, App Privacy and age rating are done. Set the same day: price free, pre-order in 173 countries (not France or China mainland) with release on 12 January 2027. Also saved and checked: App Review notes and contact, "Sign-in required" off, "Manually release this version". Screenshots (V2) were added on 27 Dec. The header and search picture were added the same day. **Build 206 is attached** (27 Dec), the description and copyright line are corrected, and the draft was checked after a reload. **1.0.0 (206) was submitted to App Review on 27 Dec 2026 at about 13:09**, on the owner's word in chat. Release is manual: after approval the owner presses **Release This Version** (evening of 31 Dec for a 1 Jan pre-order).
- **Certificate (356):** check folio.devilsense.com's chain after it renews (from 27 Dec) and again on 1 March 2027.
- **Builder, next:** Hono 4.13.26 from 26 Dec, then deploy the API; then the live sync matrix. The live `REVIEW_CODE` was set from the owner's Keychain on 25 Dec (Worker version adbdd5c4); a sign-in with it hasn't been tested yet.
- **Owner** (the App Store release will be **public**, **pre-order from 1 Jan 2027, release 12 Jan**, so submit by 28 Dec; dated plan in `docs/APPSTORE.md`, DECISIONS 349–352; the EU is included, so the trader check comes first)**:** test the build on an iPhone; App Store Connect listing, age rating, countries and EU trader declaration; Sign in with Apple notification URL; Google consent screen; ICO fee; lawyer review; EU representative.
- **Xcode on this Mac** updated itself to 27.3 on 25 Dec (178 was built before that, on 24 Dec). The Simulator needs the owner's password first: `sudo xcodebuild -runFirstLaunch`. A new TestFlight build from here would use the iOS 27 SDK, so check the designs by eye before uploading one.
- **Node on this Mac:** Homebrew's `node` is linked by hand (`/opt/homebrew/bin/node`), because a separately installed `npm` stops `brew link node`. After a Homebrew upgrade of Node, link it again if `node` goes missing.

## After 168 (18–19 Dec) — in 1.0.0 (173)
- **Crash fix (DECISIONS 342):** picking a colour on the colour wheel crashed (a theme colour worked out off the main thread); fixed, plus `CrashLoopGuard` (two crashed launches in a row clear the look settings) and a tap-everything UI sweep.
- **Look follows the account (343):** design, theme colour, season effect and celebrations sync. Sign-out uploads first, then leaves the iPhone like a new Folio; sign-in brings everything back. Uploads finish after the app closes. Public sign-up (`INVITES_REQUIRED` "false").
- **Web designs (344):** Daylight, Atlas, Tonight, Profile → Design, theme colour, season effect. Live at folio.devilsense.com.
- **Checked (345):** sign-out → sign-in on a Simulator against the local server. Dependencies: Vite, wrangler 4.176.0, vitest-plugin 1.13.0 (audit clean at high).
- **TestFlight 1.0.0 (173)** uploaded 19 Dec from this Mac (`scripts/testflight.sh`, commit e03199e; no Xcode Cloud hours used). Not yet added to Owner / Friends: the owner adds it in App Store Connect with a What to Test note.
- **Website (346):** mockups in Sage (light) and Teal (dark), and the web app has the iPhone's theme wash now. Home, Features, FAQ and changelog show the three designs, Tonight, theme colour and the look following the account. Screenshots use 25 real Unsplash photos (`docs/PHOTO_CREDITS.md`; the JPEGs are not in the repo — download the ids listed there at 1600 px into a folder). Retake: `scripts/site-shots.sh <iphone-udid> <photo-folder>` (iPhone, ~12 min); iPad and widgets by hand on the same photos; web: local stack → reset D1 → A1 → `testCopyRecoveryKey` → `e2e/signin-profile.mjs` → `node e2e/web-site-shots.mjs <profile>`.

## Owner review of 165 (17 Dec) — in 1.0.0 (168)
- **Tab bar (DECISIONS 337):** every design has one bar of four tabs plus a "+" circle beside it. iPhone draws it (`Features/Shell/FolioTabBar.swift`): only the chosen tab shows its name; "+" is filled with the theme colour. The system bar is kept invisible underneath (`SystemTabBarConcealer`) so safe areas stay; iPad keeps the sidebar. UI tests find tabs by id (`tab.calendar`, `tab.todo`, …, `tab.add`).
- **Theme colour (338):** Profile → Appearance → Theme colour (presets in `shared/design-tokens.json` → `themes`, or the colour wheel). Free for now; a paid tier would need StoreKit + App Store Connect products.
- **Fixes (339–341):** dark-mode note text at half height, Daylight opening on a week after a switch, Daylight sheet edge and overlap, Today in Daylight's sheet, Profile sheet margins, To-do chip and Atlas margins.
- **TestFlight 1.0.0 (168)** uploaded 17 Dec (commit 3930614) with all of the above. On 17 Dec it was added to Owner and Friends with a What to Test note; both show **Testing** (already-approved version, no fresh review). Nothing is waiting on App Store Connect.

## Batch P status (resume here)
Owner asked for one TestFlight build where testers pick between the old design and two new ones (SPEC §6.23, DECISIONS 322–328, report `docs/reports/batch-p.md`).
- **Designs:** Classic (1.0 unchanged) · Daylight (calendar first, round days, sections under the day, add a to-do under a day, Tonight) · Atlas (always dark, month covers, full-screen day, Journal → Months, Tonight). Device-only, display-only: no schema/sync/server change, so data is the same in every design and on the web.
- **Chosen in** onboarding step 4 "Pick your look" (suggested from "What will you keep here?"), **Profile → Design**, and a one-time "Folio has two new looks" sheet for existing users. Feedback: "Which look do you prefer?" → email to support@devilsense.com (no analytics).
- **TestFlight:** **1.0.0 (165)** uploaded 10 Dec (commit 83f6226): everything for the designs — polish, dark mode, the once-per-design guide, design colours in the tokens, Atlas tip hidden during the tour, charcoal empty cover. In **Owner** and **Friends**, status Testing since 11 Dec (added with the owner signed in; approved at once because 1.0.0 was already approved for Friends). What to Test: the three designs, Profile → Design, the guide, "Tell us which you prefer". Before: **1.0.0 (163)** (guide), **1.0.0 (161)** (dark mode, contrast) and **1.0.0 (159)** uploaded 9 Dec (commit 8108fed): Daylight and Atlas polished to their previews (see below). Add **159** to Owner/Friends (owner, 2FA). Before it: **1.0.0 (157)** uploaded 8 Dec (commit 3cc3abb): the redesigned Design page (three small iPhones) on top of 155. 1.0.0 (155) (commit 20bde3b) had the three designs plus Atlas's "Day N" choice. 1.0.0 (154) went up minutes before without that choice; 153 was archived but never uploaded (Xcode's Apple Account sign-in had expired; the owner signed in again). The first try of 155 timed out and was re-exported from the same archive. Next: in App Store Connect, add **157** to Owner/Friends (owner, 2FA).
- **Polish after 157 (owner: "the previews look more premium"):** Daylight and Atlas rebuilt to the approved previews (DECISIONS 331–333): own day cells, Daylight's photo sky and white day sheet, Atlas neutral black, **four tabs + a "+" circle** (Add sheet) with **Profile as a sheet from the calendar's round button** in those two designs, full-bleed page photos, Journal On this day card, flat To-do, Tonight over a photo. Classic unchanged. Preview boards for comparison: `ios/build/design-preview/` (git-ignored; `node serve.mjs`, port 8731, state in the URL hash, e.g. `P-Atlas.dc.html#{"tab":"journal"}`).
- **Design guide** (DECISIONS 335): five steps, once per design, the first time someone switches to Daylight or Atlas. Test it with `-FolioDesignGuide YES` (UI tests pass `-FolioNoTour YES`, which keeps it away); `-FolioResetData YES` forgets it was seen.
- DEBUG flags: `-FolioOpen day` (Atlas: opens the selected day full screen), `-FolioDesign classic|daylight|atlas` (starts in that design; never pass `-appDesign` itself — a launch argument outranks what the app saves, so the picker can't change it), `-FolioTab tonight`, `-FolioDesignIntro YES` (show the new-looks sheet), `-FolioOnboardingPage 3` (design step). `-FolioResetData YES` also resets the design and its history.
- Simulator with real photos: `scripts/sim-sample-photos.sh [udid] [folder]` (with a folder of JPEGs, those are used as they are — the previews' own photos were used for the polish pass) cuts 23 framings from the Simulator's own sample photos into the app's `Documents/SamplePhotos`; then launch with `-FolioResetData YES -FolioSampleData YES` and the sample diary uses them (DEBUG only; release builds never read the folder).
- Web app: unchanged (one design).

## Batch O status (resume here)
Version **1.0.0**. Done and pushed: App Store screenshots retaken at Apple's required sizes (`scripts/appstore-shots.sh`), 1.0 listing/privacy/age-rating/review notes in `docs/APPSTORE.md`, website changelog 1.0 + Features (Places, celebrations) + fresh app shots, and the owner-requested **full hands-on audit** (`docs/reports/full-audit.md`: findings, design review, costs and limits; DECISIONS 313–316).
- Owner's answers: build 139 all good; **no real-iPhone Instruments pass now** (still open); App Store name **Folio**; availability **every country except France** (and China mainland, which needs an ICP filing) → EU trader declaration first.
- **TestFlight 1.0.0 (145)** uploaded 14 Nov (0 warnings): in **Owner** (installable now) and submitted to **Friends** (Beta App Review: Waiting for Review). App Privacy now has **Precise Location** (published 14 Nov). Builds 137–139 never reached App Store Connect; the friend was on 0.1.0 (107).
- **Privacy check (owner, 14 Nov):** production has one account (owner, Sign in with Apple) and one signed-in device (owner's iPhone 15 Pro); the friend has never signed in (guest). Fixed the one way diaries could mix: pages left on an iPhone after a sign-out never upload into a *different* account without asking (`LocalDiaryOrigin`, DECISIONS 317).
- **Day-panel pages open in the half sheet** and grow full screen when typing (DECISIONS 318); **moods** are Rough · Low · Okay · Good · Great with a cloud-and-sun button (DECISIONS 320); **no page is called "Untitled"** (DECISIONS 321).
- **TestFlight 1.0.0 (149)** (14 Nov, 0 warnings) has all of the above plus the privacy fix: in **Owner** now. Apple allows one 1.0.0 build in Beta App Review at a time — **add 149 to Friends once 145 is approved** (TestFlight → Friends → Builds → +).
- **API deployed 61c26b91** (14 Nov): Hono 4.13.16 security update (DECISIONS 319). Astro 7.4.7 for the website can follow after 19 Nov (two-week rule).
- **Still to do (Part 4):** EU trader declaration, listing/age rating/review notes/screenshots in App Store Connect, availability (all but France and China mainland), live production sync test (review code in Keychain), submit 1.0 for App Review.

### Batch O tools
- `scripts/appstore-shots.sh <udid> iphone|ipad [out]` — App Store JPEGs (iPhone 17 Pro = 1206 × 2622; iPad Pro 13" landscape = 2752 × 2064; rotate the iPad with the Simulator tool first).
- `scripts/audit-shots.sh <udid> <out> <label> <light|dark> <simctl content size>` — 44-screen audit matrix (onboarding to Profile pages). On a busy Mac the iPad needs ~8 s per launch.
- iPhone SE Simulator "Folio SE" (7676367B-…) and "Folio Review" (7460B69E-…) exist now.
- Live-sync tests: `testDeleteAccount` opens Profile → Account & Sync (`-FolioProfilePage account`) since the Batch N redesign.
- Photos (iOS 26.5) ignores synthetic taps in the share sheet; the share-extension UI test can't drive it any more.

## Batch N status
Done and pushed — report `docs/reports/batch-n.md`, DECISIONS 304–311, screenshots + recordings `docs/screenshots/batch-n/`, sync matrix `docs/reports/batch-n-sync-local.json`. API unchanged (no deploy); the website/web app deploys from main (live checked).
- **TestFlight:** see "TestFlight this batch" below for the build number and state.
- **Final shipping pass** (owner signs in to App Store Connect then): the list at the end of `docs/reports/batch-n.md` — Friends group, **App Privacy → Precise Location** (before any build with places goes to review), App Review 18+ note, Sign in with Apple notification URL, Declared Age Range capability + "Age Assurance — Yes", website changelog, the live sync matrix + deleting the review account, COMPLIANCE §11.
- Web place search stays **name-only** (owner's decision, DECISIONS 312): no server-side Apple Maps search, so the server never sees readable content.

### Batch N tools and gotchas
- Local stack: API `cd api && npx wrangler dev --ip 127.0.0.1 --port 8787` **with the sandbox off** (Turnstile siteverify needs the network) and `TURNSTILE_HOSTNAME=` (blank) in the git-ignored `api/.dev.vars` (Cloudflare's test secret answers with a dummy hostname). Web: `cd web && npm run build && node ../scripts/web-local-server.mjs dist 8788`.
- e2e: `cd e2e && npx playwright test` (sandbox off). CI runs it in `.github/workflows/e2e.yml` (~9 min).
- Sync matrix with two iPhones: reset local D1 (`e2e/reset-local.sh`), A1 on sim A, then **B1 in the background and A2 together** (B1 waits for A to approve; poll `xcrun simctl pbpaste <B>` for the link text, pass it as `FOLIO_LINK_TEXT`), `testCopyRecoveryKey` on A → sign browser profiles in with `e2e/signin-profile.mjs` (clear `rate_limits` before each: 3 email codes per 15 min), then `node scripts/sync-matrix.mjs --sim <A> --sim2 <B> … --playwright $PWD/e2e/node_modules/@playwright/test`. **Always pass `FOLIO_SHOTS=<scratch dir>`** to `sync-live-test.sh`, or its default writes into `docs/screenshots/batch-e`. Running any other UI test on a Simulator wipes its account.
- iPhone 15 Pro Simulator "iPhone 15 Pro (Folio)" exists for the one-screen Profile check. `global-setup.ts` runs `reset-local.sh` (empties the **local** D1 only), signs in review@devilsense.com with the local review code, saves the recovery key to `e2e/.auth/` (git-ignored). A trusted-browser key can't be carried in storageState (non-extractable CryptoKey), so `openDiary()` unlocks with the recovery key. The email code field submits itself at 6 digits. Wait for `.sheet` count 0 between sheets (exit animation).
- DEBUG flags: `-FolioProfilePage <page>`, `-FolioOpen editProfile|avatars|avatarCrop`, `-FolioProfileSearch "…"`, `-FolioJournalMode places`, `-FolioCelebrate bloom|settle|tasksDone` (plays on the selected day every 2.5 s, 4 times — use for the recording).
- SwiftUI: `keyframeAnimator(trigger:)` doesn't play when inserted with its trigger; `NavigationStack(path:)` needs `NavigationPath` for mixed typed destinations; `MKMapSnapshotter` must stay referenced until `start()` returns.

## Batch M status
_(Batch M ended 2026-11-10.)_

Done and pushed — report `docs/reports/batch-m.md`, DECISIONS 299–303, screenshots `docs/screenshots/batch-m/`. API deployed **5517f68b** (no migration).
- **Owner can't sign in to App Store Connect / the developer portal for now** (no phone network for Apple's codes). Everything Apple-account-side waits for one final ship pass: add TestFlight **0.1.0 (124)** (or a newer build) to Friends, App Review notes (18+ line), the **Sign in with Apple notification URL** on the App ID (`https://folio.devilsense.com/api/auth/apple/notifications`), check **Declared Age Range** on the App ID, age-rating "Age Assurance — Yes". Don't ask the owner to sign in before then.
- **Next TestFlight archive** carries the new entitlement `com.apple.developer.declared-age-range`; automatic signing should add the capability. `scripts/testflight.sh` must run with the sandbox off (Xcode's account needs the network) and **without piping into `head`** (closing the pipe killed the script after the archive in Batch L).
- Add a changelog entry (web `changelog.astro`) for the age check when that build ships.
- Still open from Batch L: the live sync matrix (review code in the Keychain).

### Batch M tools
- Age check in the Simulator: `-FolioAgeCheck adult|minor|network|notSetUp` (DEBUG) pretends the region requires it and Apple answered so. On the iOS 26.5 Simulator `requiredRegulatoryFeatures` lists every duty while `isEligibleForAgeFeatures` is false (so both must agree), and the real age request fails or hangs (so it has a 2-minute limit).
- iOS CI ran as one job of 30+ min until 24 Dec; since DECISIONS 348 it runs in parts, 45 min each at most. The tap-everything sweeps are separate: `gh workflow run ios-sweep.yml` before a release (DECISIONS 353).
- CI runs **Xcode 26.6**, this Mac 27.1: 26.6 is stricter about captured non-`Sendable` locals and crashed on a method reference passed as a `Binding` setter — use closure literals (DECISIONS 299).
- Apple notifications: tests sign JWTs with a local key served as Apple's JWKS (`api/test/apple-notifications.test.ts`). Apple has no test button; revoking a test account's token (`auth/revoke`) produces a real `consent-revoked`.

## Batch L status
Parts 1–9 done and pushed — report `docs/reports/batch-l.md`, DECISIONS 286–298, evidence `docs/SECURITY_AUDIT.md`, `docs/COMPLIANCE.md`, `docs/ACCESSIBILITY.md`, screenshots `docs/screenshots/batch-l/`. API deployed **5499d15a** (migration 0004 applied).
- **Still open:** the **live** sync matrix (needs the review code in the Keychain: the owner runs `security add-generic-password -a folio -s folio-review-code -w`; the scripts read it with `security find-generic-password -a folio -s folio-review-code -w`, never a file) — then delete the review account (deletion check on production); adding TestFlight **0.1.0 (124)** (uploaded 2026-11-06) to Friends (App Store Connect was **not** signed in in the browser pane); updating App Review notes in App Store Connect for the 18+ box (text in `docs/APPSTORE.md`).
- **Before public launch:** Declared Age Range API + `RESCIND_CONSENT` handling (Texas SB 2420; COMPLIANCE §5, risk R3); Sign in with Apple server-to-server notifications (R13); the owner checklist in COMPLIANCE §11.

### Batch L tools
- Sync matrix: `node scripts/sync-matrix.mjs --sim <udid> --web <origin> --api <origin>/api/ --profiles <dirA>,<dirB> --out <json> --playwright <dir with playwright-core>`; the iPhone app must be a DEBUG build launched by the script with `-FolioSyncProbe YES` (it writes `Documents/sync-probe.log`; commands go in `Documents/probe-in.txt`: `entry.create|rename|trash|restore|mood|photo.add|photo.replace|photo.remove`, `task.create|tick|untick|repeat|subtask`, `category.create|rename`, `settings.name|avatar|appearance`, `sync.pause|resume`). Browser profiles are signed in with a small Playwright script (email + review code + recovery key from `xcrun simctl pbpaste` after `testCopyRecoveryKey`).
- Local run recipe: clear the local D1 (order in Batch I tools), `scripts/sync-live-test.sh <sim> testA1SignInNewAccount FOLIO_API_BASE=http://127.0.0.1:8787/api/`, sign two browser profiles in, run the matrix with `--web http://localhost:8788 --api http://127.0.0.1:8787/api/`.
- Sign-out → sign-in (DECISIONS 345): after A1, `scripts/sync-live-test.sh <sim> testS1SignOutClearsAndSignInRestores FOLIO_API_BASE=http://127.0.0.1:8787/api/ "FOLIO_RECOVERY=$(xcrun simctl pbpaste <sim>)"` (A1 leaves the recovery key on the Simulator's pasteboard).
- iPad shots: `scripts/ipad-shots.sh <udid> <folder> <label>` (rotate with the Simulator tool between runs). Website iPhone shots: `scripts/site-shots.sh <udid>` (now signs the app out first, so Profile shows the guest card with the 18+ box).
- Link check: `node scripts/crawl-site.mjs <origin>`. Accessibility: axe-core via Playwright with `bypassCSP: true` (the CSP blocks injected scripts, as it should). iOS audit: `TEST_RUNNER_FOLIO_A11Y_AUDIT=1 … -only-testing:FolioUITests/AccessibilityAuditUITests` — run it **alone** (with other builds running it fails with "Audit failed to complete in time"); `testListSmallTargets` lists small hittable elements when a finding has no element.
- Gotchas: Swift type-checker timeouts on large `body`s with many conditional modifiers — split into computed views; `contentMargins` set on an outer scroll view is inherited by nested horizontal pagers (zero it there and key the pager by width).

## Batch K status (resume here)
All six parts done — report `docs/reports/batch-k.md`, DECISIONS 278–285, sheets `docs/screenshots/batch-k/`.
- Part 1 Google: root cause was a wrong `GOOGLE_CLIENT_SECRET` (`invalid_client`); the owner put a new one; failures now carry reasons (`expired`, `google_unavailable`, …). Part 2: **invite-only is ON** in production (`INVITES_REQUIRED` "true", `OWNER_EMAILS` secret = the owner's Apple relay address). Part 3 day panel, Part 4 photo refresh, Part 5 rebrand (Nib book mark, `.icon` app icon, Ink accent, custom symbols), Part 6 ship.
- **API deployed** (version 97fa6013). TestFlight **0.1.0 (107)** uploaded 2026-11-06; CI green. Not yet in Friends: the owner adds it (App Store Connect wasn't signed in here).
- **Next session:** the owner's notes on 0.1.0 (107) and the report's "Only you can test" (real Google/Apple/email sign-ins, a friend's invite); refresh `web/public/img/app/widgets-*` and `web-entry-*` (still orange); then DECISION 253's device hitch check and the public-release list in `docs/reports/batch-g.md`.

### Batch K tools
- Brand: `python3 scripts/brand/generate.py` (mark SVGs, `AppMark`, favicon, PWA/touch icons, `web/src/components/brand-mark.ts`); `swift scripts/brand/symbols.swift` (25 symbol templates into the app and widget catalogs + `web/src/icons/folio-icons.ts`; it checks the three masters match). Then `cd ios && xcodegen generate`.
- Colours: edit `shared/design-tokens.json`, run `python3 scripts/generate-ios-colors.py`; the web regenerates on build; copy the hexes into `ios/FolioWidgets/WidgetPalette.swift` and `DiaryPDFStyle`. Code tokens are `accent` / `accentStrong` / `accentText` (brand name "Ink"); the global tint asset is `AppTint` (an `AccentColor` asset would clash with `.accent`).
- App icon: `ios/Folio/AppIcon.icon` (Icon Composer). Render any appearance: `"/Applications/Xcode.app/Contents/Applications/Icon Composer.app/Contents/Executables/ictool" ios/Folio/AppIcon.icon --export-image --output-file out.png --platform iOS --rendition Default|Dark|TintedLight|TintedDark|ClearLight|ClearDark --width 512 --height 512 --scale 1`.
- Screenshots: `scripts/brand-shots.sh <sim> <folder>` (before/after set), `scripts/site-shots.sh <sim>` (website app shots; reseeds sample data), `node scripts/og/render.mjs <playwright-core dir>` (OG images; playwright-core in the scratchpad, Brave).
- OAuth debugging: `npx wrangler tail folio-api --format json` (in `api/`) while probing `/api/auth/google/start?platform=ios&challenge=<43 chars>` then the callback with a fake code: `invalid_grant` = credentials fine, `invalid_client` = wrong secret.
- Gotcha: a blind `\bember\b` rename also hit regex text (`(?:ember)` in Sept/Nov/Dec) — renames of short words need a compile *and* a test run.

## Batch J status
All nine parts done — report `docs/reports/batch-j.md`, DECISIONS 255–272, screenshots and recordings `docs/screenshots/batch-j/`. TestFlight **0.1.0 (94)** uploaded 2026-11-05, in Friends (Testing) (91 was replaced: extensions' privacy manifests, DECISION 273).
- Part 1: owner said all good. 2 search · 3 Lock Folio · 4 widgets/controls/Siri · 5 mood, On this day, Year in Pixels (schema v5) · 6 scan, share extension, Apple Calendar · 7 PDF export · 8 invite-only sign-up + installable web app · 9 tests, /vibesec, website, TestFlight.
- API deployed 2026-11-06 (version 5e6922a0, DECISION 277); superseded by Batch K (invite-only on, DECISION 279).
- **Next session:** the owner's notes on 0.1.0 (94) and the "Only you can test" list in the Batch J report; the device hitch check (DECISION 253); then the public-release list at the end of `docs/reports/batch-g.md`.

### Batch J tools
- `-FolioSearch "text"`, `-lockEnabled YES`, `-FolioJournalMode year`, `-FolioSeedPixels YES`, `-FolioSeedEvents YES` (with `xcrun simctl privacy <sim> grant calendar com.devilsense.folio` and `-showsCalendarEvents YES`), `-FolioOpen scan -FolioScanSample <abs path>` (sample: `ios/FolioTests/Resources/sample-diary-page.jpg`).
- Face ID on the Simulator: `xcrun simctl spawn <sim> notifyutil -s com.apple.BiometricKit.enrollmentChanged 1` then `-p com.apple.BiometricKit.enrollmentChanged`; `-p com.apple.BiometricKit_Sim.pearl.match|nomatch`.
- Share extension UI test: `xcrun simctl addmedia <sim> ios/FolioTests/Resources/sample-diary-page.jpg`, then `TEST_RUNNER_FOLIO_SHARE_TEST=1 xcodebuild test … -only-testing:FolioUITests/ShareExtensionUITests`.
- Recordings: `TEST_RUNNER_FOLIO_RECORDING=1 [TEST_RUNNER_FOLIO_SCAN_SAMPLE=<jpg>] … -only-testing:FolioUITests/BatchJRecordingUITests/<test>` while `simctl io recordVideo` runs.
- System alerts (URL "Open in Folio?", other apps' permission prompts) ignore the Simulator tool's taps: press Return, or answer them from an XCUITest via SpringBoard.
- Widgets on the Simulator: long-press the Home Screen → Edit (tap ~0.2 s) → Add Widget → search "Folio". `xcodebuild test` reinstalls can remove them.
- Local invite flow: put `OWNER_EMAILS=review@devilsense.com` in `api/.dev.vars` (local only); a new local account's email code can be recovered from the local D1 hash with the local pepper (1M HMACs, ~1 s) — never against production.
- PWA checks: the desktop app's browser pane refuses service workers; use headless Brave (`playwright-core` in the scratchpad).
- CI's Xcode (26.6) type-checks more slowly than 27.1: keep `#Predicate`s short.

## Batch I status
All seven parts done — report `docs/reports/batch-i.md`, DECISIONS 224–252, screenshots `docs/screenshots/batch-i/`.
- Part 1 fixes (21), Part 2 avatars + photo (schema v4), Part 3 onboarding (`docs/ONBOARDING.md`), Part 4 seasons, Part 5 reminders/repeats/subtasks, Part 6 two-Simulator run on the local API (two bugs found and fixed: day labels west of UTC, refused live socket), Part 7 /vibesec + Release 0 warnings + CI green; 0.1.0 (74) uploaded 2026-11-05, in the Friends group and Approved; build 56 approved too, so `testflightUrl` is set on the website.
- **Next session:** the owner's notes on 0.1.0 (74) and the "Only you can test" list; then the public-release list at the end of `docs/reports/batch-g.md`.

### Batch I tools
- Avatars: `python3 scripts/avatars/generate.py` regenerates `shared/avatars`, the asset catalog's `Avatars/` and `web/public/avatars` (then `cd ios && xcodegen generate`).
- New DEBUG flags: `-FolioAvatar folio:07`, `-FolioSeedPhotoEntry 10`, `-FolioSeedLongEntry YES`, `-seasonEffect auto|spring|…|off`, `-FolioOpen avatars|avatarCrop|editTask`, `-FolioOnboardingPage 0…5` (steps).
- Time-zone check: `SIMCTL_CHILD_TZ=Pacific/Pago_Pago xcrun simctl launch …` (west of UTC catches day-label bugs; London/India hide them).
- Local two-device run: clear the local D1 first if an old review account exists (delete table by table in dependency order: rate_limits, deletions_log, link_requests, key_envelopes, blobs, records, handoff_codes, oauth_states, verification_codes, sessions, accounts, users), then `scripts/sync-live-test.sh` steps A1, B1+A2 (B's link text via `xcrun simctl pbpaste`), EditAndStay/WaitForEntry with `FOLIO_EXTRA_ARGS` (`|`-separated) and `FOLIO_API_BASE=http://127.0.0.1:9/api/` for "airplane mode".
- Profiling: `xcrun xctrace record --template 'Time Profiler' --device <sim> --attach Folio --time-limit 22s`, drive with the Simulator tool's `touch_path`, export `time-profile` and sum main-thread frames (script pattern in DECISIONS 227).
- The web app keeps the Data Key in memory: drive it with in-app navigation, not page reloads.

## Batch H status (resume here)
- ✅ Part 1: story and copy — `docs/WEBSITE_COPY.md` (every page's words come from it).
- ✅ Part 2: new pages (Features, How it works, Privacy & security `/security`, About, FAQ, Download), new nav (Sign in / Get started → `/app`, full-screen phone menu), per-page OG images in `web/public/og/`, stale pages updated.
- ✅ Part 3: 3D hero phone + privacy lock (React Three Fiber, `web/src/three/`), shader aura, scroll stories (Motion), calendar fly-in, card tilt. Loading rules in `web/src/scripts/three-gate.ts` (DECISIONS 215–218).
- ✅ Part 4: `/app` gate restyle (CSS + home link in `Gate`), Lighthouse home mobile 99–100 / 100 / 100 / 100, CLS 0 everywhere, /vibesec clean, screenshots + recordings in `docs/screenshots/batch-h/`, report `docs/reports/batch-h.md`.
- **Next session:** the owner's look at desktop Safari; set `testflightUrl` in `web/src/config/site.ts` once build 56 is approved (link in Batch G below); then Batch G's "Next session" list (Beta App Review result, test notes, public-release list).

### Website tools (Batch H)
- Screens for the site: `scripts/sim-shot.sh`-style launches without the 1200 px resize, then `cwebp -q 80 -resize 720 0` into `web/public/img/app/<screen>-<light|dark>.webp` (names are used by `Shot.astro` and the 3D phone).
- The 3D only loads with a GPU: headless Brave needs `--use-angle=metal --enable-gpu --ignore-gpu-blocklist`, or `canRun3D()` sees SwiftShader and keeps the poster. On touch emulation it waits for a scroll.
- Don't take Playwright `fullPage` shots of the home page with motion on: the pinned sections are sized in `vh` and grow with the capture. Full pages are shot with `reducedMotion: 'reduce'`; motion states as viewport shots.
- Recordings: CDP `Page.startScreencast` frames → ffmpeg concat with frame timestamps, then `setpts` to real-feel speed (headless runs the scroll script slower than real time).
- OG images: an HTML template rendered by Playwright from a `file://` page (fonts and screenshots load from `web/public`).

## Batch G status
- Part 1: skipped — the owner hadn't tested 0.1.0 (49) yet. Their notes → next batch's Part 1.
- ✅ Part 2: Phase 13 (DECISIONS 202–208): iPad split view, motion fixes, main-thread fixes on 10k entries, web motion + idle preload; before/after clips `docs/screenshots/batch-g/rec-0*.mp4`.
- ✅ Part 3: Phase 14 (DECISIONS 209–211): privacy manifest + label answers, hashed IPs in rate limits (API version 0cd68092), accessibility audit + fixes, §12/§13 checklist in PHASES.md, `docs/APPSTORE.md`, App Store screenshots `docs/appstore/`, TestFlight **0.1.0 (56)** uploaded from this Mac; App Store Connect filled from APPSTORE.md in the browser (App Privacy published, listing, age rating 4+, Test Information); external group "Friends" with build 56 **submitted for Beta App Review**; public link https://testflight.apple.com/join/88BuzSRc (works once approved). EU trader declaration and App Store screenshots upload are left for the public launch.
- **Next session:** check Beta App Review's result for build 56; the owner's and their friend's test notes; then the public-release list at the end of `docs/reports/batch-g.md` (final name, icon, legal review, …).

### Phase 13/14 tools
- Hitch audit (Simulator): `-FolioHitchLog YES -FolioPerfScript YES` on a 10k diary (`-FolioStressData YES` once), then read `Documents/hitches.log` from the app container; marks split the flows. Instruments' Animation Hitches refuses the Simulator — use a device.
- Accessibility audit: `TEST_RUNNER_FOLIO_A11Y_AUDIT=1 xcodebuild test … -only-testing:FolioUITests/AccessibilityAuditUITests` (~10 min). Contrast/clipping on Liquid Glass are printed but don't fail (false positives; measure pixels instead).
- Recordings: `TEST_RUNNER_FOLIO_RECORDING=1 … -only-testing:FolioUITests/MotionRecordingUITests/<test>` while `simctl io recordVideo` runs.
- App Store screenshots: Simulator status bar `xcrun simctl status_bar <udid> override --time 9:41 …`, full-size `simctl io screenshot`, then `sips -s format jpeg` (App Store Connect rejects PNG alpha). iPad landscape via the Simulator tool's rotate.

### Local web + API testing (Batch F)
- `cd api && npx wrangler dev --ip 127.0.0.1 --port 8787` (local D1/R2; `api/.dev.vars` holds generated throwaway values: OTP_PEPPER, TOKEN_ENCRYPTION_KEY, REVIEW_CODE, Cloudflare's test TURNSTILE_SECRET — never real secrets; regenerate if missing). Apply local migrations with `npx wrangler d1 migrations apply folio-db --local`.
- `cd web && npm run build && node ../scripts/web-local-server.mjs dist 8788` → http://localhost:8788/app (Pages-like headers/rewrite, `/api` + socket proxied with the production Origin). Turnstile on localhost uses Cloudflare's always-pass test keys.
- Simulators against it: live UI steps take `FOLIO_API_BASE=http://127.0.0.1:8787/api/`, e.g. `FOLIO_REVIEW_CODE=$(grep ^REVIEW_CODE= api/.dev.vars | cut -d= -f2) scripts/sync-live-test.sh <udid> testA1SignInNewAccount FOLIO_API_BASE=http://127.0.0.1:8787/api/`; link the browser with `testA2ApproveLink FOLIO_LINK_TEXT=<the QR's data-link attribute>`.
- Email codes are limited to 3 per address per 15 min; on the *local* DB clear with `npx wrangler d1 execute folio-db --local --command "DELETE FROM rate_limits"`.
- Web screenshots/Lighthouse: `playwright-core` 1.64.1 + `lighthouse` 13.5.0 installed in the session scratchpad (not the repo), Brave as the browser; Playwright's video needs a separate ffmpeg download, so record by screenshot frames + system ffmpeg instead.

## Where things stand

| Phase | State |
|---|---|
| 0–8 | ✅ Done (setup, design system, data + crypto, calendar, composer, To-do, Journal + categories, onboarding/tour/Profile, dictation + ✦). |
| Batch C fixes | ✅ Batch D Part 1. |
| Recently Deleted (SPEC §5.2) | ✅ Batch D Part 2 (schema v3). |
| 11 Website | ✅ Batch D Part 3 (`/web`). Live: Pages project `folio` builds every push to main. |
| Xcode Cloud → TestFlight | ✅ Workflow "TestFlight"; build 1 (0.1.0 (1)) installed on the owner's iPhone. One Xcode Cloud build left in the budget. Builds now come from this Mac (`scripts/testflight.sh`): 0.1.0 (43) is Batch E's. |
| 9 Backend | ✅ Batch E (deployed). |
| 10 Sign-in + sync | ✅ Batch E. |
| 12 Web app (+ Turnstile) | ✅ Batch F (live at /app; owner's Brave test pending). |
| 13 Motion polish | ✅ Batch G Part 2. |
| 14 Release | ✅ Batch G Part 3 (TestFlight external beta; public-release list in the Batch G report). |
| Website rebuild | ✅ Batch H (story + 3D; live). |
| Batch I | ✅ Owner's test fixes, avatars, onboarding, seasons, reminders/repeats/subtasks, own test run; TestFlight 0.1.0 (74). |
| Batch J | ✅ Search, Lock Folio, widgets/controls/Siri, mood + On this day + Year in Pixels, scan/share/Apple Calendar, PDF, invite-only sign-up, installable web app; TestFlight 0.1.0 (94). |
| Batch K | ✅ Google sign-in fix, invite-only on, day panel cleanup, photo refresh, rebrand (Nib book, Ink, custom symbols); TestFlight 0.1.0 (107). |
| Batch L | ✅ No splash, website overhaul, web app parity + sync matrix (local), iPad, security/compliance/accessibility audits, 18+ accounts, independent review; TestFlight 0.1.0 (124) uploaded (not yet in Friends). |
| Batch M | ✅ Apple's age check (Declared Age Range) on sign-up where required, Sign in with Apple server notifications; API 5517f68b; no TestFlight build. |

Order so far: Batch A = Phases 1–3, Batch B = 4–6, Batch C = B fixes + 7–8, Batch D = C fixes + Recently Deleted + 11 + Xcode Cloud, Batch E = D fixes + 9 + 10 + TestFlight, Batch F = improvements + 12 + TestFlight, Batch G = 13 + 14 + external TestFlight, Batch H = website rebuild, Batch I = owner's test of 56 + avatars + onboarding + seasons + smarter tasks, Batch J = the remaining features (search … PWA), Batch K = Google fix + invite-only + rebrand, Batch L = polish + parity + iPad + audits, Batch M = age check + Apple notifications.

## Repo map

- `ios/project.yml` → XcodeGen. Targets: Folio, FolioWidgets (widget extension), FolioShare (share extension), FolioCrypto + tests; `ios/Shared/` is compiled into the app and both extensions (App Group `group.com.devilsense.folio`). The `.xcodeproj` is git-ignored: after adding/removing files or editing the yml, run `cd ios && xcodegen generate`.
- `ios/Folio/{App,DesignSystem,Models,Features/*,Services/*}`; tests in `ios/FolioTests` (Swift Testing), `ios/FolioUITests` (XCTest), `ios/FolioCryptoTests`.
- `ios/Folio/Services/Store/DiaryStore.swift` is the single `@Observable` store (all queries, CRUD, markers, export inputs).
- `shared/` design tokens, brand SVGs (`shared/brand`), Markdown/crypto/search fixtures.
- `web/` Astro site: `src/config/site.ts` (all CTAs + nav), `src/data/faq.ts`, `src/components/home/*` (home sections), `src/three/*` (3D phone + lock, lazy), `src/scripts/*` (motion, 3D gate, aura), `public/_headers`. Copy source: `docs/WEBSITE_COPY.md`. Web app: `src/app/{lib,ui}`, `src/pages/app.astro`, `src/config/app.ts` (Turnstile site key).
- `api/` Worker (Hono, D1, R2, UserHub). `cd api && npm test`.
- `scripts/`: `sim-shot.sh` (screenshot), `contact-sheet.swift`, `setup-hooks.sh` (gitleaks hook, run once per clone), `write-build-number.sh` (XcodeGen preGenCommand), `testflight.sh` (fallback upload only).
- `ios/ci_scripts/ci_post_clone.sh`: Xcode Cloud installs XcodeGen and generates the project.

## Build, run, test

Simulator: iPhone 17 Pro, iOS 26.5, Xcode 27.1. Find its id with `xcrun simctl list devices booted`.

```bash
cd ios && xcodegen generate
```

```bash
cd ios && xcodebuild test -project Folio.xcodeproj -scheme Folio -destination "id=$SIM" -derivedDataPath build/DerivedData
```

Unit tests only (faster): add `-only-testing:FolioTests -only-testing:FolioCryptoTests`.

Build and install the DEBUG app for screenshots:

```bash
cd ios && xcodebuild build -project Folio.xcodeproj -scheme Folio -destination "id=$SIM" -derivedDataPath build/DerivedData && xcrun simctl install "$SIM" build/DerivedData/Build/Products/Debug-iphonesimulator/Folio.app
```

Release check (what CI does): `xcodebuild build -configuration Release -destination "generic/platform=iOS Simulator" CODE_SIGNING_ALLOWED=NO`.

Website:

```bash
cd web && npm ci && npm test
```

`npm test` = build (tokens → Astro → CSP script hashes into `dist/_headers`) + 13 checks. `npm run dev` for local work.

## TestFlight (Xcode Cloud) — budget rule

The owner allows only about **two Xcode Cloud builds across all 14 phases** (monthly hour limit). The workflow **TestFlight** starts **only on git tags beginning `testflight-`** (plus a manual start); pushes to main never build. It archives (no tests — GitHub Actions runs them) and sends to the internal group **Owner**. Never push a `testflight-` tag unless the owner asks. Build 1 = tag `testflight-0.1.0` (Batch D); one build left for later.

- Build number: `CI_BUILD_NUMBER` on Xcode Cloud, git commit count locally (`ios/Config/BuildNumber.xcconfig`, generated). Marketing version 0.1.0 in `project.yml`.
- App Store Connect app: **Folio Diary**, bundle `com.devilsense.folio`, SKU per the record, team 25DH3LUCPC. Xcode on this Mac is signed in (team Soul Archive Ltd).
- Fallback if Xcode Cloud is down: `scripts/testflight.sh` (archives and uploads through Xcode's account; build number must exceed the last Xcode Cloud one).
- Website deploys are free: Cloudflare Pages builds every push once connected (root `web`, build `npm run build`, output `dist`).

CI (GitHub Actions): `ios.yml` (test + Release build on macos-26), `node.yml` (api/web: `npm ci --ignore-scripts`, audit, test), `secrets.yml` (gitleaks). Check with `gh run list --limit 5`.

## Screenshots and recordings

- `scripts/sim-shot.sh <udid> <out.png> <wait> [launch args…]` relaunches the app in **en_GB** and saves a 1200 px PNG.
- Common args: `-hasOnboarded YES -FolioSkipGreeting YES -com.apple.TipKit.HideAllTips 1 -FolioNow 2026-10-27T09:30 -FolioTab todo|journal|profile -FolioSelectDay 2026-10-25 -FolioOpen …` — full list in `ios/Folio/App/DebugLaunchOptions.swift`.
- Dark mode: `xcrun simctl ui "$SIM" appearance dark` (back to `light` afterwards).
- Recordings: `xcrun simctl io "$SIM" recordVideo --codec h264 out.mov` (Ctrl-C / kill -INT to stop), then `ffmpeg -i out.mov -vf "setpts=PTS/2,scale=480:-2" -an -c:v libx264 -crf 30 out.mp4` — tune speed/crf until < 1 MB.
- Contact sheet: `swift scripts/contact-sheet.swift docs/screenshots/<batch>/00-contact-sheet.png 5 "Title" <pngs…>`.
- Recently Deleted shots: `TEST_RUNNER_FOLIO_SHOTS=<abs folder> xcodebuild test … -only-testing:FolioUITests/ScreenshotUITests`. Paced flow for recordings: `TEST_RUNNER_FOLIO_RECORDING=1 … -only-testing:FolioUITests/RecentlyDeletedUITests` while `simctl io recordVideo` runs.
- Web: there's **no Chrome** on this Mac, so Playwright MCP fails; use `playwright-core` + Lighthouse with Brave (`executablePath: /Applications/Brave Browser.app/Contents/MacOS/Brave Browser`, `CHROME_PATH` for Lighthouse), installed in the session scratchpad, not the repo. Serve `web/dist` with a tiny Node server that applies `_headers` and gzip so CSP and scores are realistic. Full-page shots need `img.decode()` first or lazy images come out blank.

## Hard-won gotchas

1. **zsh doesn't word-split `$A`.** `ARGS="-a 1 -b 2"; cmd $ARGS` passes one argument. Use arrays (`args=(-a 1 -b 2); cmd "${args[@]}"`) or write the args out.
2. **UI tests wipe Simulator app data.** After any `xcodebuild test` run, re-seed before screenshots: launch once with `-FolioResetData YES -FolioSampleData YES`.
3. **Synthetic taps on Liquid Glass buttons need ~0.15 s** (`press(forDuration: 0.15)`), ~0.3 s inside horizontal scroll views. Not an app bug.
4. **HEIC decodes run on their own serial `DispatchQueue`** (`DisplayImageCache.decode`). ImageIO's HEIC decoder blocks its thread; on the Swift concurrency pool it starves everything.
5. **Context7 may be unreachable.** Fall back to the installed SDK's `.swiftinterface` files (`xcrun --show-sdk-path --sdk iphoneos` → `System/Library/Frameworks/X.framework/Modules/…`). Log the source in DECISIONS.md.
6. **Toasts must be hosted inside each tab's content** (`toastHost`), not on the `TabView`, or Undo doesn't receive taps.
7. **Inset-grouped `List` sections draw a panel behind rows**; glass content in a row shows as a band. Put glass headers/chips in a section header or outside the List.
8. **Separate glass shapes inside a horizontal ScrollView** need one shared `GlassEffectContainer`, or a lighter band appears.
9. **SwiftData batch delete (`context.delete(model:)`) silently fails** on Entry → EntryPhoto; delete object by object.
10. **The privacy cover only engages after the first `.active`** (cold launch passes through `.inactive`).
11. **Simulator can't run Apple's on-device model or record the Mac mic**: use `-FolioDemo dictation|intelligence` for screenshots and label them "simulated".
12. **`#Preview`s using sample data must be `#if DEBUG`**, or Release builds fail (CI checks Release).
13. **Never set the team in Xcode's Signing tab** — it lives in `ios/project.yml` (`DEVELOPMENT_TEAM 25DH3LUCPC`).
14. **The iOS 26 tab bar's frame never changes when it minimises**; only which subview is hidden does. `TabBarShapeReader` reads that (public `UIView` state) so To-do's quick-add bar can drop beside the circle. `.tabViewBottomAccessory` was rejected (hidden behind the keyboard; per-tab `isEnabled` is iOS 26.1+).
15. **Live queries must filter `trashedAt == nil`** (Recently Deleted). Permanent deletes are `deletePermanently(_:)`; everyday Delete is `trash(_:)`.
16. **Pin npm packages to releases ≥ 2 weeks old** (`npm view <pkg> time --json`), and run `npm audit`.
17. **Xcode Cloud warns "scheme may only exist locally"** — expected, because the project is generated in `ci_post_clone.sh`.
18. **XCUITest accessibility snapshots run on the app's main thread** — never measure hitches while a UI test drives the app; use the in-app `PerfDriver`.
19. **Paging scroll views keep their pixel offset when the page width changes** — key them by width (`.id(layout.panelWidth)`), or iPad shows two half months.
20. **Every flow reading `SystemLanguageModel.default.availability` makes a synchronous XPC call** — it's cached for 30 s in `WritingAssistant`.
21. **Local email codes: 3 per address per 15 min** — clear `rate_limits` in the local D1 between web script runs.

## Open issues

- Build 1 (0.1.0 (1), tag `testflight-0.1.0`) is installed on the owner's iPhone. TestFlight shows builds to the Apple Account that accepted the invitation email (the owner's phone uses a personal account; the tester is admin@devilsense.com), so new testers must open the invite on the device.
- **Owner's iPhone test of build 1 (2026-10-27)** — to fix in Batch E:
  1. Speech: iOS **does** show the Speech Recognition prompt after the microphone one (answers the Phase 8 open question). SPEC §7 wants a glass explainer before each system prompt, so the explainer must cover speech too.
  2. Photos: no permission prompt, gallery opens directly — correct (PhotosPicker runs out of process, SPEC §7).
  3. A composer item about the Photos button and the calendar/date icon on the same line — the owner's sentence was cut off; ask what they meant.
  4. Onboarding: after typing a name, the keyboard stays up on the next page and can't be dismissed by tapping.
  5. Tour: the next tip appears while the previous step's screen is still showing; no step count ("2 of 6"); it should move to the next screen/step by itself instead of waiting.
  6. Fast Calendar ↔ Journal tab switching: a photo briefly draws outside its container's rounded border.
  7. Photo tiles on the calendar: the day number and dots are hard to read on some photos (needs a scrim/dim).
  8. No way to delete a page from a list: add swipe and long-press Delete (day panel, Journal) — currently only entry detail → ••• → Delete.
  9. Draft bug: reopening an entry that was already saved still asks "Continue your draft?". Only unsaved changes should prompt.
  10. Share: unclear what is shared. Make it explicit (e.g. text vs text + photos, with a preview).
  Recently Deleted (delete, Undo, restore) worked on device.
- Legal pages need the owner's legal review; US year-end encryption self-classification is an open question for their adviser (DECISIONS 143).
- Apple web sign-in: the owner configured the Services ID domain + return URL; a real browser sign-in is still untested.
- Phase 13's 120 fps target is unverified on a device (Simulator numbers in DECISIONS 206).
- `REVIEW_CODE` set by the owner (Batch G); `REVIEW_ENABLED` stays `"true"` until the app is approved for the App Store.

## What's next

The owner tests the Friends build (iPhone + web) and sends notes → next batch's Part 1. Before a public App Store release: the list at the end of `docs/reports/batch-g.md`. TestFlight builds come from `scripts/testflight.sh` (Xcode Cloud budget rule above).

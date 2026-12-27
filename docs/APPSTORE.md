# Folio — App Store notes

What to type into App Store Connect, field by field. Brought up to date on 24 Dec 2026 for the three designs and public sign-up; re-check the items marked **before public release**. Sources and reasoning: DECISIONS 143, 209–211. Apple's rules were checked on 2026-10-29.

The trader declaration is done (Business → Compliance; per app: Distribution → App Compliance, seen 25 Dec 2026).

## Listing (version 1.0, Batch O)

| Field | Value | Limit |
|---|---|---|
| Name | **Folio** (owner, Batch O; if App Store Connect says the name is taken, keep **Folio Diary**) | 30 |
| Subtitle | **Calendar diary, encrypted** | 30 |
| Primary category | Lifestyle | |
| Secondary category | Productivity | |
| Bundle ID | `com.devilsense.folio` | |
| Privacy Policy URL | https://folio.devilsense.com/privacy | |
| Support URL | https://folio.devilsense.com/support | |
| Marketing URL | https://folio.devilsense.com | |
| Account deletion URL (if asked) | https://folio.devilsense.com/delete-account | |
| Copyright | 2026 Soul Archive Ltd (no ©: Apple adds it) | |
| Seller / developer | Soul Archive Ltd (Organization account) | |
| Price | Free, no in-app purchases | |
| Distribution | **Public** when released (owner, 24 Dec 2026, DECISIONS 349); first as a **pre-order** (plan below, DECISIONS 350–351): from 1 January 2027, released 12 January. Choose **Manually release this version** | |
| Availability | Every country and region **except France** (owner, Batch O) and **China mainland** (needs an ICP Filing Number we don't have) | |

**Promotional text** (170 max, can change any time without a new build):

> A private diary on a calendar, in three designs. Write for any day, add photos, places and tasks — encrypted on your iPhone before anything syncs.

(146 characters)

**Keywords** (100 max, commas, no spaces; words in the name and subtitle — Folio, Calendar, diary, encrypted — are indexed anyway and left out):

```
journal,private,photo,memories,tasks,to-do,daily,writing,notes,offline,dictation,places,secure,day
```
(98 characters)

**Languages:** 1.0.0 is English only (27 Dec 2026): with English (U.K.) as the only language, Apple shows the English page in every country. The next update adds German, Spanish, Italian, Brazilian Portuguese and Japanese (DECISIONS 366). For each, ready to add once a new version is open for editing:
- Text: `docs/appstore/text/<language>.md` (name, subtitle, promotional text, keywords, description, What's New), all within Apple's limits. The Japanese keywords are 67 characters but 169 bytes: check that App Store Connect takes them.
- Pictures: `docs/appstore/v2-<language>/`: `iphone-6.3/1…8`, `iphone-1…8`, `ipad-1…8`, `header.png`, `search.png`.
- Spanish goes in both Spanish (Spain) and Spanish (Mexico).
- To remake: `scripts/appstore-shots.sh <udid> <iphone|ipad> docs/appstore/photos <language>`, then `node scripts/appstore/render.mjs <iphone|ipad|header|search> v2 160 <language>`.
- Before it goes live: a native speaker reads the app and the page.

**Description** (4,000 max; this text is in the 1.0.0 draft since 27 Dec 2026):

> Folio is a private diary built around a calendar.
>
> Open the app and you see your month. Days you wrote on show a tiny photo or coloured dots; days with tasks show a ring. Tap a day and its pages and tasks appear underneath. Writing opens in the bottom half of the screen, so the calendar stays in view.
>
> WRITE FOR ANY DAY
> Pick any date — yesterday or 1998 — so you can move your old paper diaries in, or scan a paper page and Folio reads it on your iPhone. Add up to ten photos, a category, a mood and a place. Drafts save themselves.
>
> PLACES, ONLY WHEN YOU ADD THEM
> Search Apple Maps, use where you are once, or type a name. A photo taken somewhere offers its place, and nothing is kept unless you say Add. See every place on a map in the Journal.
>
> THREE DESIGNS, ONE DIARY
> Classic keeps the calendar calm. Daylight opens the day beneath a photo sky. Atlas is dark, with a cover for every month. Switch whenever you like — your pages stay the same — and choose a theme colour or mix your own.
>
> TONIGHT
> In Daylight and Atlas, an evening check-in: how today was, one line, and anything to move to tomorrow.
>
> TASKS THAT STAY ON THEIR DAY
> A simple to-do list feeds the same calendar, with reminders, repeats and subtasks. Tick a task and it stays on its day, shown as done. No streaks. No nagging — just a small glow when a day's first page is kept.
>
> READ IT BACK
> A Journal timeline, a wall of every photo, Year in Pixels, On this day and search across everything you've written — all on your iPhone.
>
> PRIVATE BY DESIGN
> • Use everything without an account. Your diary stays on your iPhone.
> • Turn on sync with Apple, Google or email to use Folio on another iPhone, iPad and on the web. Everything is encrypted on your device before it leaves; we can't read it. Accounts are free, for people aged 18 and over.
> • A recovery key lets you open your diary on a new device. We never see it.
> • Lock Folio with Face ID.
> • No ads. No tracking. No analytics.
>
> ON-DEVICE HELP
> Dictate entries with on-device speech recognition, and — on iPhones with Apple Intelligence — get title ideas, a light grammar polish and tasks found in your writing. It all runs on your iPhone.
>
> ALSO
> • Widgets, Control Center buttons and Siri
> • Recently Deleted keeps deleted items for 30 days
> • Export your diary any time as JSON and photos, or as a PDF book
> • iPad: calendar and day side by side
> • Light and dark, Dynamic Type, VoiceOver labels, Reduce Motion
>
> Made by Soul Archive Ltd, London.

**Screenshots** (`docs/appstore/`, JPEG, no alpha; 27 Dec 2026, DECISIONS 360 and 362). Each version is one continuous 3D scene per device, cut into pictures by `scripts/appstore/render.mjs` from real app screens (`scripts/appstore-shots.sh`) and real photos (`docs/PHOTO_CREDITS.md`). Keep the number order: the scene runs on from one picture to the next.
- **V2 (`v2/`, chosen by the owner on 27 Dec 2026; use this set):** The diary you'll keep · Your month, in photos · Only you can read it · How did today feel? · This day, a year ago · One tap to write · Every place, remembered · Make it yours. 8 for iPhone, 8 for iPad.
- **V1 (`v1/`, kept aside at the owner's request, don't delete):** the playful set, 8 for iPhone, 7 for iPad.
- Sizes: iPhone 6.3" 1206 × 2622 (`iphone-6.3/N`, the size Apple requires, checked 27 Dec 2026), iPhone 6.9" 1320 × 2868 (`iphone-N`, optional, in Media Manager); iPad 13" 2064 × 2752 upright (`ipad-N`, required).
- V2 is in App Store Connect (27 Dec 2026): all three sizes, 8 each, in order. The screenshots tab only shows in a wide window.

**Header and search picture** (iOS 27 and later; DECISIONS 365): `v2/header.png` (3840 × 1646) and `v2/search.png` (3840 × 2560), made with `node scripts/appstore/render.mjs header` and `… search`. Both are in the 1.0.0 draft (27 Dec 2026), under Header and Search Results. The search picture takes the place of the screenshots in search; remove it there to show screenshots instead.

## App Privacy (the "nutrition label")

Privacy Policy URL: https://folio.devilsense.com/privacy. Answer **Yes, we collect data**, then exactly these six types (Precise Location added in Batch O). For each: used for **App Functionality** only; **linked to the user: Yes**; **used for tracking: No**.

| Category → type | Why |
|---|---|
| Contact Info → **Email Address** | Signing in (account email; Resend delivers sign-in codes). |
| User Content → **Photos or Videos** | Photos in entries, synced end-to-end encrypted. |
| User Content → **Other User Content** | Entries, tasks and categories, synced end-to-end encrypted. |
| Identifiers → **User ID** | The account id and the Apple/Google account ids that let you sign in. |
| Other Data → **Other Data Types** | Each signed-in device's model and system version, shown in Profile → Devices. |
| Location → **Precise Location** (Batch N; published in Batch O) | A place the person adds to an entry (name, short address, coordinates), synced end-to-end encrypted. Only when they add one; never automatic, never in the background. Not Coarse Location: a searched place is exact. |

The diary content is declared even though it reaches the server only end-to-end encrypted and Soul Archive Ltd can't read it: Apple's App Privacy page has no exemption for encrypted data, so we declare it, as Day One and Ente do (owner decision, DECISIONS 212). The privacy policy explains that the label lists it while we still can't read it.

**Not collected:** coarse location, contacts, health, financial info, browsing/search history, usage data, diagnostics, purchases, sensitive info. Network addresses are only counted, as keyed hashes, for up to two days to stop abuse.

`PrivacyInfo.xcprivacy` matches: no tracking, no tracking domains, the same six types, UserDefaults reasons `CA92.1` (the app's own defaults) and `1C8F.1` (the App Group shared with the widgets and share extension, which declare `1C8F.1` too). No other required-reason APIs are used (searched in Batch O).

## Export compliance

`ITSAppUsesNonExemptEncryption = NO` is in the app's Info.plist, so App Store Connect doesn't ask on each build. Folio uses only Apple's operating-system encryption (CryptoKit AES-GCM, HKDF, X25519; HTTPS) — Apple's table: "encryption limited to that within the Apple operating system" → no documentation in App Store Connect. **Before public release:** the US year-end self-classification question stays with your adviser (DECISIONS 143).

## Age rating (iOS 26 questionnaire)

Answer **None / No** to everything except Age Assurance (Yes, below):
- In-app controls: Parental Controls — No; Age Assurance — **Yes** (1.0 carries Batch M's age check: Declared Age Range on sign-up where the law requires it; accounts are 18+).
- Capabilities: Unrestricted Web Access — No (links open Safari; the Google sign-in sheet is only for signing in); User-Generated Content — **No** (entries are seen only by the person who wrote them, never shared or published); Social Media — No; Messaging and Chat — No; Advertising — No.
- Mature themes, Medical or Wellness, Sexuality or Nudity, Violence, Chance-Based Activities (gambling, simulated gambling, contests, loot boxes) — None.

Expected result: **4+**.

## EU Digital Services Act

**Not done for TestFlight** — the owner does it for the public App Store launch. Then declare **trader: Soul Archive Ltd** (a company selling to the public is a trader). App Store Connect shows the D-U-N-S address automatically; enter phone and **support@devilsense.com**; both are verified by code. Apple may ask for a document showing the business name and address (e.g. the Companies House certificate for company 16186654), and you certify you only offer products that comply with EU law. This is an account-level step for the Account Holder or Admin.

Steps ([Apple's page](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements/), read 25 Dec 2026):

1. App Store Connect → **Business** → **Agreements** tab → **Compliance** section → Digital Services Act → **Complete Compliance Requirements**.
2. Choose **This is a trader account**, enter the phone number and email, and confirm each with a code. Both are shown publicly on the EU product page, with the D-U-N-S address.
3. Upload a current document showing the business name and address, then **Confirm**.

Apple also asks all traders for payment account details, if they aren't in App Store Connect yet.

## App Review information (used by both App Review and TestFlight App Review)

- **Sign-in required:** No — an account is optional.
- **Demo account:** user name `review@devilsense.com`, password field: *the 6 digits you set with* `npx wrangler secret put REVIEW_CODE` (see below).
- **Contact:** your name, phone, support@devilsense.com.
- **Notes** (paste, then put your 6 digits where it says so):

> Folio works fully without an account: on the first screens tap "Not now — keep it on this iPhone" and every feature is available. An account is optional and only adds encrypted sync.
>
> To test sync (optional): Profile → Account & Sync → tick "I'm 18 or older and agree to the Terms and Privacy Policy" → Continue with email → enter review@devilsense.com → enter the code ______ (no email is sent for this address). On a new account Folio shows a recovery key: tap Copy or Save, type its last 4 characters, Continue.
>
> Accounts are for adults (18+); anyone can make one, and no invitation is needed. Where the law requires an age check (Apple reports this through requiredRegulatoryFeatures, e.g. Texas), ticking the 18+ box asks Apple's Declared Age Range API for the age range; an under-18 answer stops the account from being created and the app stays usable without an account. In other regions no age request is shown. The answer is used on the device only.
>
> Account deletion: Profile → Account & Sync → Delete account → confirm with the same email code → type DELETE. This deletes the account and everything stored on our servers, and revokes Sign in with Apple when used.
>
> Places: location is asked only when the person taps "Current location" in the Place sheet (when-in-use, one fix); places are never added automatically.
>
> Diary content is end-to-end encrypted on the device (Apple CryptoKit); our server stores only ciphertext. Linking a web browser uses a QR code scanned from a signed-in iPhone (Profile → Account & Sync → Link a browser or device) and needs a second device. Dictation uses on-device speech recognition; the ✦ writing tools appear only on devices with Apple Intelligence turned on.
>
> Folio has three designs (Profile → Design): Classic, Daylight and Atlas. They show the same diary; Daylight and Atlas add a Tonight tab for an evening check-in.

**After approval:** set `REVIEW_ENABLED` to `"false"` in `api/wrangler.jsonc` and deploy, and turn it on again before submitting an update: App Review signs in with it each time.

### The review code (you choose the 6 digits)

Run this in Terminal from the project folder, then type six digits when it asks (they never go into a file):

```bash
cd api && npx wrangler secret put REVIEW_CODE
```

## TestFlight — Test Information (external group "Friends")

| Field | Value |
|---|---|
| Beta App Description (required) | Folio is a private calendar diary. Write for any day, add photos and tasks, and keep it on your iPhone or sync it end-to-end encrypted. Please try writing a few pages, adding photos and ticking tasks, and tell us anything that feels wrong. |
| Feedback Email | support@devilsense.com |
| Marketing URL | https://folio.devilsense.com |
| Privacy Policy URL | https://folio.devilsense.com/privacy |
| What to Test (per build) | Writing and editing pages with photos; tasks; the Journal; Recently Deleted; optional sync with Apple/Google/email and the web app at folio.devilsense.com/app. |
| Sign-in / review notes | Same as App Review information above. |

External testing needs TestFlight App Review for the first build only; up to 10,000 external testers; a public link can be "Open to Anyone".

## Accessibility (App Store accessibility labels — optional)

Evidence so far (DECISIONS 211): Dark Interface ✔, Larger Text ✔ (to AX5; the calendar becomes a list), Reduced Motion ✔, Differentiate Without Color Alone ✔ (states also use checkmarks, rings and words), Sufficient Contrast ✔ (AA measured). **Don't declare VoiceOver or Voice Control yet:** every control has a label, but nobody has done the common tasks end to end with VoiceOver on a real iPhone. Leave this section empty for TestFlight.

## Pre-order plan (DECISIONS 350)

People can find Folio in App Store search and pre-order it before release day; it then downloads by itself. Apple's rules, read 24 Dec 2026: [Offering apps for pre-order](https://developer.apple.com/app-store/pre-orders/) and [Publish for pre-order](https://developer.apple.com/help/app-store-connect/manage-your-apps-availability/publish-for-pre-order/).

**Dates (owner, 25 Dec 2026):** pre-order from **Friday 1 January 2027**, release on **Tuesday 12 January 2027**. Apple allows 2 to 180 days between them.

| When | Who | What |
|---|---|---|
| Fri 25 – Sat 26 Dec | Owner | Build 178 to Friends and Owner, tested on both iPhones; review code saved; EU trader declaration started (Apple verifies the phone, email and a business document); ICO fee paid; lawyer asked |
| Sat 26 – Sun 27 Dec | Builder | Hono update and API deploy; live sync test; crash sweeps finished |
| Sun 27 – Mon 28 Dec | Owner | App Store Connect filled in, pre-order set to 12 January (Stage 3), **submitted by Monday 28 December** |
| Tue 29 – Wed 30 Dec | Apple | Review. Apple says 90% of submissions take under 48 hours; allow time for one rejection and a new submission |
| Thu 31 Dec, evening | Owner | Check the countries, then **Release This Version** (Stage 4). It can take up to 24 hours to show |
| Fri 1 Jan | Both | Pre-order page checked; the builder changes the website button |
| Fri 8 Jan | Owner | Go or move the date: legal steps done, no open crash. The date can't be changed once it has passed |
| Tue 12 Jan | — | Folio is released by itself |

**The EU is in the first pre-order** (owner, 25 Dec 2026, DECISIONS 352), except France. So the trader declaration has to be verified before **Release This Version**, and an EU representative should be appointed by then; the builder adds their name and address to the privacy policy. If either isn't done by 31 December, ask the owner again: start later, or start without the EU and add it as its own pre-order.

**If approval is late:** when it comes after 1 January, the pre-order starts a few days late; it must be up by 10 January to keep 12 January.

### Stage 1 — Ready to submit

| Who | What |
|---|---|
| Owner | Add build 178 to Friends and Owner; test it on both iPhones (colour wheel, three designs, photos, sign out and back in) |
| Owner | Save the review code in the Keychain, so the live sync test can run |
| Owner | Listing, screenshots, age rating, App Privacy and review notes in App Store Connect (all in this file) |
| Owner | Sign in with Apple notification address; Google consent screen |
| Builder | Tap-everything sweeps clean; live sync test; Hono update from 26 Dec; look into any GitHub iOS failure |

### Stage 2 — Before the page is public

The product page is public during a pre-order, so these come before it, not before release day: ICO fee, EU trader declaration, lawyer's review of the privacy policy and terms, EU representative decision (COMPLIANCE §11).

### Stage 3 — Set it up, then submit (owner, App Store Connect)

1. Folio → **Pricing and Availability** → App Availability → **Set Up Availability**.
2. Choose **Publish as Pre-Order** → Next.
3. Pick **12 January 2027** as the release date → Next.
4. Select every country and region except **France** and **China mainland** → Next → **Confirm**. Nothing shows on the App Store yet.
5. Open version 1.0, choose build 178 (or the newest tested one) and **Manually release this version**, then submit for review.

### Stage 4 — Publish the pre-order (owner, after approval)

1. **Check first:** every selected country is listed under **Pre-Orders**, and the release date still suits. A country set to plain "Available" would get Folio **for download immediately**, and a country where it has been released can't go back to pre-order.
2. Version 1.0 → **Release This Version** → **Confirm**. It can take up to 24 hours to show for everyone.
3. Send the builder the App Store link. The website button becomes "Pre-order on the App Store"; the TestFlight link stays for testers.

### While it's on pre-order

- Updates can still go through review; people get the newest released version on release day.
- The date can move, up to 180 days after the pre-order first went up, but not once it has passed. Apple doesn't tell people who pre-ordered, so keep the date off the website.
- Apple shows the expected date on the product page.
- Removing the pre-order means the people who ordered don't get the app.
- Keep the App Review sign-in on (`REVIEW_ENABLED`) while updates are being reviewed.

### Release day

Folio goes live by itself on the date and downloads to the phones that pre-ordered. To go earlier: Pricing and Availability → Manage → Edit → **Release your app to customers immediately**. The builder changes the website button to "Download on the App Store" and checks sign-in and sync on the live server.

## Before a public App Store release

1. ~~Final name~~ — done in Batch O: **Folio** (the in-app name was already Folio).
2. ~~Final app icon~~ — done in Batch K (Nib book, Icon Composer, light/dark/tinted/clear).
3. Legal review of the Privacy Policy and Terms (drafts, not legal advice).
4. US encryption year-end self-classification — ask your adviser (DECISIONS 143).
5. VoiceOver walk-through on your iPhone before declaring accessibility labels.
6. A device run of Instruments (Animation Hitches) — the Simulator can't run it (DECISIONS 205).
7. Google OAuth consent screen verified (app name, logo, privacy + terms URLs, `devilsense.com`, scopes `openid email` (DECISIONS 297: data minimisation)).
8. Decide when to switch `REVIEW_ENABLED` off.

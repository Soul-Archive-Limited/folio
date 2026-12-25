#!/bin/zsh
# Website app screenshots (web/public/img/app/<screen>-<light|dark>.webp), Batch K; designs added 19 Dec 2026.
# Usage: [ONLY="dictation intelligence"] scripts/site-shots.sh <device-udid> [photo-folder]
# With a folder of JPEGs (docs/PHOTO_CREDITS.md), the sample diary uses those real photos.
set -e
dev="$1"; photos="${2:-}"; out=web/public/img/app; tmp=$(mktemp -d)
# The sample diary is dated from today, so the shots are too.
day() { date -v"$1"d +%F; }
today=$(date +%F)
base0=(-hasOnboarded YES -FolioSkipGreeting YES -FolioNoTour YES -com.apple.TipKit.HideAllTips 1 -FolioNow "${today}T09:30" -displayName Sam -AppleLocale en_GB -AppleLanguages "(en-GB)")
shot() { # name wait args...
  local name=$1 wait=$2; shift 2
  [ -n "${ONLY:-}" ] && [[ " $ONLY " != *" ${name%-light} "* && " $ONLY " != *" ${name%-dark} "* ]] && return
  xcrun simctl terminate "$dev" com.devilsense.folio 2>/dev/null || true
  xcrun simctl launch "$dev" com.devilsense.folio "$@" >/dev/null
  sleep "$wait"
  xcrun simctl io "$dev" screenshot "$tmp/$name.png" >/dev/null 2>&1
  cwebp -quiet -q 80 -resize 720 0 "$tmp/$name.png" -o "$out/$name.webp"
}
# Fresh sample diary (no drafts left by the dictation demo); its dates are relative to today.
reseed() { xcrun simctl terminate "$dev" com.devilsense.folio 2>/dev/null || true; xcrun simctl launch "$dev" com.devilsense.folio -FolioResetAccount YES -FolioResetData YES -FolioSampleData YES -hasOnboarded YES >/dev/null; sleep 8; }
[ -n "$photos" ] && scripts/sim-sample-photos.sh "$dev" "$photos"
reseed
xcrun simctl status_bar "$dev" override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
for mode in light dark; do
  xcrun simctl ui "$dev" appearance "$mode"
  # Theme colour (owner, 19 Dec 2026): a quiet Sage in light mode, a deep Teal in dark — not Ink's violet.
  theme=$([ "$mode" = light ] && echo sage || echo teal)
  base=("${base0[@]}" -themeColor "$theme")
  shot calendar-$mode 4 "${base[@]}" -FolioSelectDay "$(day -2)"
  shot calendar-today-$mode 4 "${base[@]}"
  shot collapsed-$mode 4 "${base[@]}" -FolioSelectDay "$(day -2)" -FolioCollapsed YES
  shot jump-$mode 4 "${base[@]}" -FolioJumpSheet YES
  shot composer-$mode 5 "${base[@]}" -FolioOpen composer
  shot entry-$mode 5 "${base[@]}" -FolioSelectDay "$(day -10)" -FolioOpen entry
  shot categories-$mode 5 "${base[@]}" -FolioTab profile -FolioOpen categories
  shot journal-$mode 4 "${base[@]}" -FolioTab journal
  shot photos-$mode 4 "${base[@]}" -FolioTab journal -FolioJournalMode photos
  shot year-$mode 4 "${base[@]}" -FolioTab journal -FolioJournalMode year
  shot todo-$mode 4 "${base[@]}" -FolioTab todo
  shot profile-$mode 4 "${base[@]}" -FolioTab profile -FolioAvatar folio:01
  shot search-$mode 5 "${base[@]}" -FolioTab journal -FolioSearch river
  shot places-$mode 7 "${base[@]}" -FolioTab journal -FolioJournalMode places
  shot onthisday-$mode 4 "${base[@]}" -FolioSelectDay "$today"
  shot lock-$mode 3 "${base[@]}" -lockEnabled YES
  shot appearance-$mode 4 "${base[@]}" -FolioTab profile -FolioProfilePage appearance
  shot design-$mode 4 "${base[@]}" -FolioTab profile -FolioProfilePage design
  # Daylight and Atlas (Batch P). Atlas is always dark, so its light and dark shots match.
  shot daylight-$mode 5 "${base[@]}" -FolioDesign daylight -FolioSelectDay "$(day -2)"
  shot daylight-journal-$mode 5 "${base[@]}" -FolioDesign daylight -FolioTab journal
  shot tonight-$mode 5 "${base[@]}" -FolioDesign daylight -FolioTab tonight -FolioNow "${today}T20:30"
  shot atlas-$mode 5 "${base[@]}" -FolioDesign atlas -atlasTipDismissed YES
  shot atlas-tonight-$mode 5 "${base[@]}" -FolioDesign atlas -atlasTipDismissed YES -FolioTab tonight -FolioNow "${today}T20:30"
  # The demos leave a draft behind ("Continue your draft"), so they come after the design shots.
  shot dictation-$mode 6 "${base[@]}" -FolioDesign classic -FolioOpen composer -FolioDemo dictation -FolioOpenTool mic
  shot intelligence-$mode 6 "${base[@]}" -FolioDesign classic -FolioSelectDay "$(day -10)" -FolioOpen composerLarge -FolioDemo intelligence -FolioOpenTool titles
  shot greeting-$mode 3 -hasOnboarded YES -com.apple.TipKit.HideAllTips 1 -themeColor "$theme" -FolioNow "${today}T09:30" -displayName Sam -FolioScreen greeting -FolioGreetingHold YES
  reseed
  shot scan-$mode 6 "${base[@]}" -FolioOpen composer -FolioOpenTool scan -FolioScanSample "$PWD/ios/FolioTests/Resources/sample-diary-page.jpg"
done
xcrun simctl ui "$dev" appearance light
xcrun simctl status_bar "$dev" clear
rm -rf "$tmp"

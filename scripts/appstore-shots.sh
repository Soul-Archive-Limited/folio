#!/bin/zsh
# App Store screenshots (Batch O; the three designs added 24 Dec 2026): full-size PNG from the
# Simulator → JPEG without alpha.
# iPhone: run on an iPhone 17 Pro Simulator (1206 × 2622 = Apple's required "iPhone with
# Dynamic Island, medium display" size). iPad: an iPad Pro 13" Simulator in landscape (2752 × 2064),
# with Settings → Multitasking & Gestures on Full-Screen Apps (no window handle in the corner).
# Usage: [ONLY="01-calendar 03-atlas"] scripts/appstore-shots.sh <device-udid> <iphone|ipad> [photo-folder] [out-folder=docs/appstore]
# With a folder of JPEGs (docs/PHOTO_CREDITS.md), the sample diary uses those real photos.
# The DEBUG app must be installed. Seeds sample data (erases the Simulator's Folio store).
set -e
dev="$1"; kind="$2"; photos="${3:-}"; out="${4:-docs/appstore}"; mkdir -p "$out"
tmp=$(mktemp -d)
# The sample diary is dated from today, so the shots are too.
day() { date -v"$1"d +%F; }
today=$(date +%F)
base=(-hasOnboarded YES -FolioSkipGreeting YES -FolioNoTour YES -com.apple.TipKit.HideAllTips 1 -atlasTipDismissed YES
      -displayName Sam -FolioAvatar folio:01 -AppleLocale en_GB -AppleLanguages "(en-GB)")
morning=(-FolioNow "${today}T09:30"); evening=(-FolioNow "${today}T20:30")
classic=("${base[@]}" "${morning[@]}" -FolioDesign classic -themeColor sage)
daylight=("${base[@]}" -FolioDesign daylight -themeColor sage)
atlas=("${base[@]}" "${morning[@]}" -FolioDesign atlas -themeColor teal)
shot() { # name wait args...
  local name=$1 wait=$2; shift 2
  [ -n "${ONLY:-}" ] && [[ " $ONLY " != *" $name "* ]] && return
  xcrun simctl terminate "$dev" com.devilsense.folio 2>/dev/null || true
  xcrun simctl launch "$dev" com.devilsense.folio "$@" >/dev/null
  sleep "$wait"
  xcrun simctl io "$dev" screenshot "$tmp/$name.png" >/dev/null 2>&1
  sips -s format jpeg -s formatOptions 90 "$tmp/$name.png" --out "$out/$kind-$name.jpg" >/dev/null
  echo "$out/$kind-$name.jpg"
}
[ -n "$photos" ] && scripts/sim-sample-photos.sh "$dev" "$photos"
xcrun simctl ui "$dev" appearance light
xcrun simctl status_bar "$dev" override --time 9:41 --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularBars 4
# Fresh sample diary.
xcrun simctl terminate "$dev" com.devilsense.folio 2>/dev/null || true
xcrun simctl launch "$dev" com.devilsense.folio -FolioResetAccount YES -FolioResetData YES -FolioSampleData YES -hasOnboarded YES >/dev/null
sleep 9
if [[ "$kind" == iphone ]]; then
  shot 01-calendar 5 "${classic[@]}" -FolioSelectDay "$(day -2)"
  shot 02-daylight 6 "${daylight[@]}" "${morning[@]}" -FolioSelectDay "$(day -2)"
  shot 03-atlas 6 "${atlas[@]}"
  shot 04-entry-place 7 "${classic[@]}" -FolioSelectDay "$(day -55)" -FolioOpen entry
  shot 05-journal 5 "${daylight[@]}" "${morning[@]}" -FolioTab journal
  shot 06-tonight 6 "${daylight[@]}" "${evening[@]}" -FolioTab tonight
  shot 07-places 8 "${classic[@]}" -FolioTab journal -FolioJournalMode places
  shot 08-todo 5 "${classic[@]}" -FolioTab todo
  shot 11-photos 5 "${classic[@]}" -FolioTab journal -FolioJournalMode photos
  shot 09-design 5 "${classic[@]}" -FolioTab profile -FolioProfilePage design
  # Last: the composer can leave a draft behind ("Continue your draft").
  shot 10-composer 6 "${classic[@]}" -FolioOpen composer
else
  shot 01-calendar 7 "${classic[@]}" -FolioSelectDay "$today" -FolioOpen entry
  shot 02-daylight 6 "${daylight[@]}" "${morning[@]}" -FolioTab journal
  shot 03-atlas 6 "${atlas[@]}"
  shot 04-entry 7 "${classic[@]}" -FolioSelectDay "$(day -55)" -FolioOpen entry
  shot 05-journal 6 "${classic[@]}" -FolioTab journal
  shot 06-places 8 "${classic[@]}" -FolioTab journal -FolioJournalMode places
  shot 07-year 6 "${classic[@]}" -FolioTab journal -FolioJournalMode year
  shot 08-todo 6 "${classic[@]}" -FolioTab todo
  shot 09-tonight 6 "${daylight[@]}" "${evening[@]}" -FolioTab tonight
fi
xcrun simctl status_bar "$dev" clear
rm -rf "$tmp"

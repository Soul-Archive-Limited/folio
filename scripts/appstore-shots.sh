#!/bin/zsh
# Raw app screens for the App Store pictures (scripts/appstore/render.mjs puts them in the scene).
# iPhone: a 1206 x 2622 Simulator (iPhone 17 Pro). iPad: an upright iPad Pro 13" Simulator with
# Settings > Multitasking & Gestures on Full-Screen Apps.
# Usage: [ONLY="cal places"] scripts/appstore-shots.sh <device-udid> <iphone|ipad> <photo-folder>
# The folder holds the 25 JPEGs of docs/PHOTO_CREDITS.md. The DEBUG app must be installed.
# Erases the Simulator's Folio store and seeds one October with a photo on most days.
set -e
dev="$1"; [[ "$2" == ipad ]] && prefix=t || prefix=p; photos="$3"; out=docs/appstore/raw-v2; mkdir -p "$out"
tmp=$(mktemp -d); app=com.devilsense.folio; day=2026-10-31; bath=2026-10-17
base=(-hasOnboarded YES -FolioSkipGreeting YES -FolioNoTour YES -com.apple.TipKit.HideAllTips 1 -atlasTipDismissed YES
      -displayName Sam -FolioAvatar folio:01 -AppleLocale en_GB -AppleLanguages "(en-GB)")
classic=("${base[@]}" -FolioNow "${day}T09:30" -FolioDesign classic -themeColor sage)
daylight=("${base[@]}" -FolioNow "${day}T09:30" -FolioDesign daylight -themeColor sage)
evening=("${base[@]}" -FolioNow "${day}T20:30" -FolioDesign daylight -themeColor sage)
atlas=("${base[@]}" -FolioNow "${day}T09:30" -FolioDesign atlas -themeColor teal)
shot() { # name args...
  local name=$1; shift
  [ -n "${ONLY:-}" ] && [[ " $ONLY " != *" $name "* ]] && return
  xcrun simctl terminate "$dev" $app 2>/dev/null || true
  xcrun simctl launch "$dev" $app "$@" >/dev/null
  sleep 7
  xcrun simctl io "$dev" screenshot "$tmp/$name.png" >/dev/null 2>&1
  sips -s format jpeg -s formatOptions 92 "$tmp/$name.png" --out "$out/$prefix-$name.jpg" >/dev/null
  echo "$out/$prefix-$name.jpg"
}
scripts/sim-sample-photos.sh "$dev" "$photos"
xcrun simctl ui "$dev" appearance light
xcrun simctl status_bar "$dev" override --time 09:41 --batteryState discharging --batteryLevel 100 --wifiBars 3 --cellularBars 4
xcrun simctl terminate "$dev" $app 2>/dev/null || true
xcrun simctl launch "$dev" $app -FolioResetAccount YES -FolioResetData YES -FolioSampleData YES -FolioSampleMonth YES \
  -FolioNow "${day}T09:30" -hasOnboarded YES >/dev/null
sleep 12
shot cal "${classic[@]}" -FolioSelectDay $bath
shot calatlas "${atlas[@]}"
shot entryday "${daylight[@]}" -FolioSelectDay $bath -FolioOpen entry
shot tonight "${evening[@]}" -FolioTab tonight
shot memory "${daylight[@]}" -FolioSelectDay 2025-10-31 -FolioOpen entry
shot journalday "${daylight[@]}" -FolioTab journal
shot places "${classic[@]}" -FolioTab journal -FolioJournalMode places
# lock.jpg is taken by hand: launch with -lockEnabled YES, Face ID enrolled, and cancel the prompt.
# Last: the composer can leave a draft behind.
shot composer "${classic[@]}" -FolioSelectDay $bath -FolioOpen composerLarge
xcrun simctl status_bar "$dev" clear
rm -rf "$tmp"

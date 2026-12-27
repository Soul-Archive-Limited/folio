#!/bin/zsh
# Raw app screens for the App Store pictures (scripts/appstore/render.mjs puts them in the scene).
# iPhone: a 1206 x 2622 Simulator (iPhone 17 Pro). iPad: an upright iPad Pro 13" Simulator with
# Settings > Multitasking & Gestures on Full-Screen Apps.
# Usage: [ONLY="cal places"] scripts/appstore-shots.sh <device-udid> <iphone|ipad> <photo-folder> [de|es|it|pt-BR|ja]
# With a language, the app and its sample pages (docs/appstore/text/sample-pages.json) are in it,
# and the screens go to raw-v2/<language>.
# The folder holds the 25 JPEGs of docs/PHOTO_CREDITS.md. The DEBUG app must be installed.
# An iPad shows the date in its status bar, so first set the Simulator itself to that language (AppleLanguages
# and AppleLocale in its global defaults, then restart it).
# Erases the Simulator's Folio store and seeds one October with a photo on most days.
set -e
dev="$1"; [[ "$2" == ipad ]] && prefix=t || prefix=p; photos="$3"; lang="${4:-en-GB}"; out=docs/appstore/raw-v2${4:+/$4}; mkdir -p "$out"
tmp=$(mktemp -d); app=com.devilsense.folio; day=2026-10-31; bath=2026-10-17
case $lang in de) locale=de_DE;; es) locale=es_ES;; it) locale=it_IT;; pt-BR) locale=pt_BR;; ja) locale=ja_JP;; *) locale=en_GB;; esac
base=(-hasOnboarded YES -FolioSkipGreeting YES -FolioNoTour YES -com.apple.TipKit.HideAllTips 1 -atlasTipDismissed YES
      -displayName Sam -FolioAvatar folio:01 -AppleLocale "$locale" -AppleLanguages "($lang)")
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
documents="$(xcrun simctl get_app_container "$dev" $app data)/Documents"
rm -f "$documents/SampleText.json"
[ -n "${4:-}" ] && plutil -extract "$lang" json -o "$documents/SampleText.json" docs/appstore/text/sample-pages.json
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
shot lock "${daylight[@]}" -lockEnabled YES -FolioHoldLock YES
# Last: the composer can leave a draft behind.
shot composer "${classic[@]}" -FolioSelectDay $bath -FolioOpen composerLarge
xcrun simctl status_bar "$dev" clear
rm -f "$documents/SampleText.json"
rm -rf "$tmp"

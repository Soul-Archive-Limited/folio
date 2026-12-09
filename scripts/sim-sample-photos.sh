#!/bin/sh
# Simulator only (DEBUG builds): gives the sample diary real photos instead of drawn ones.
# Takes the Simulator's own sample photos (Photos app, IMG_0001–IMG_0007), cuts several framings
# from each, and puts them in Folio's Documents/SamplePhotos. Then launch with
# `-FolioResetData YES -FolioSampleData YES` to rebuild the sample diary with them.
# Usage: scripts/sim-sample-photos.sh [simulator-udid] [folder-of-jpegs]
#   udid defaults to the booted Simulator; with a folder, its JPEGs are used as they are
#   (sorted by name, resized to 1600 px) instead of framings of the Simulator's photos.
set -eu
DEVICE="${1:-booted}"
FOLDER="${2:-}"
BUNDLE=com.devilsense.folio
UDID=$(xcrun simctl list devices | awk -v d="$DEVICE" -F '[()]' 'd=="booted" && /Booted/ {print $2; exit} $2==d {print $2; exit}')
DCIM=$(ls -d "$HOME/Library/Developer/CoreSimulator/Devices/$UDID/data/Media/DCIM/"*/ | head -1)
DATA=$(xcrun simctl get_app_container "$DEVICE" "$BUNDLE" data)
OUT="$DATA/Documents/SamplePhotos"
rm -rf "$OUT" && mkdir -p "$OUT"
if [ -n "$FOLDER" ]; then
  i=0
  for f in $(ls "$FOLDER"/*.jpg "$FOLDER"/*.jpeg 2>/dev/null | sort); do
    i=$((i + 1)); sips -s format jpeg -Z 1600 "$f" --out "$OUT/$(printf %02d $i).jpg" >/dev/null
  done
  echo "$i photos in $OUT"; exit 0
fi
python3 - "$DCIM" "$OUT" <<'PY'
import subprocess, sys, os
dcim, out = sys.argv[1], sys.argv[2]
src = {n: next(os.path.join(dcim, f) for f in os.listdir(dcim) if f.startswith(f"IMG_000{n}")) for n in range(1, 8)}
# One framing per sample photo, in the order the sample pages ask for them:
# (photo, x, y, width, height) as fractions of the picture.
crops = [(3,0,0,1,1), (5,0,0,1,1), (5,0,0,.5,1), (2,.2,.1,.6,.8), (4,0,0,1,1), (6,.1,.2,.6,.7), (6,0,0,1,1),
         (6,.45,.35,.55,.65), (7,.25,0,.5,.7), (1,0,0,1,1), (1,.4,.3,.6,.7), (2,0,0,1,1), (3,.45,0,.55,.8),
         (4,0,.3,1,.6), (2,.35,.2,.5,.7), (6,0,0,.5,.6), (6,.5,0,.5,.6), (7,.5,0,.5,.8), (1,0,0,.6,.8),
         (5,.4,0,.6,1), (7,0,0,1,1), (7,0,0,.55,.85), (2,0,.4,.6,.6)]
def size(path):
    o = subprocess.run(["sips", "-g", "pixelWidth", "-g", "pixelHeight", path], capture_output=True, text=True).stdout.split()
    return int(o[o.index("pixelWidth:") + 1]), int(o[o.index("pixelHeight:") + 1])
for i, (n, x, y, w, h) in enumerate(crops, 1):
    W, H = size(src[n])
    dest = os.path.join(out, f"{i:02d}.jpg")
    subprocess.run(["sips", "-s", "format", "jpeg", "--cropToHeightWidth", str(int(H*h)), str(int(W*w)),
                    "--cropOffset", str(int(H*y)), str(int(W*x)), src[n], "--out", dest], capture_output=True, check=True)
    subprocess.run(["sips", "-Z", "1600", dest], capture_output=True, check=True)
print(f"{len(crops)} photos in {out}")
PY

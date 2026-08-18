#!/usr/bin/env bash
# Verify the RENDERED file. Still frames cannot catch motion defects.
#
# Usage: 06-verify-export.sh <export.mp4> [cut_frame ...]
set -euo pipefail
. "$(dirname "$0")/lib/common.sh"
need ffmpeg; need ffprobe
F=${1:?usage: 06-verify-export.sh <export.mp4> [cut_frame ...]}; shift || true

echo "== container =="
ffprobe -v error -select_streams v:0 \
  -show_entries stream=width,height,r_frame_rate,nb_frames \
  -show_entries format=duration -of default=nw=1 "$F" | sed 's/^/  /'

echo "== loudness =="
ffmpeg -hide_banner -i "$F" -af "loudnorm=print_format=summary" -f null - 2>&1 \
  | grep -E "Input Integrated|Input True Peak|Input LRA" | sed 's/^/  /'

echo "== opening (a swallowed first syllable is the classic defect) =="
for t in 0.02 0.06 0.10 0.16 0.24; do
  printf "  %-6s bb=%-13s hf=%s\n" "$t" "$(rms_bb $t "$F")" "$(rms_hf $t "$F")"
done
echo "  want: quiet room tone first, then a natural ramp. A hard jump from"
echo "  digital silence straight into full level means the fade ate the word."

echo "== frame-difference scan =="
D=$(mktemp)
ffmpeg -v error -i "$F" -vf \
  "tblend=all_mode=difference,signalstats,metadata=print:key=lavfi.signalstats.YAVG:file=-" \
  -f null - 2>/dev/null | grep -o '=[0-9.]*$' | tr -d '=' | nl > "$D"
S=$(mktemp); sort -k2 -g "$D" | awk '{print $2}' > "$S"; n=$(wc -l < "$S")
MED=$(sed -n "$((n/2))p" "$S"); P95=$(sed -n "$((n*95/100))p" "$S")
echo "  median=$MED  p95=$P95"
for f in "$@"; do
  printf "  cut frame %-6s : " "$f"
  awk -v F="$f" 'NR>=F-1 && NR<=F+1 {printf "%s ", $2}' "$D"; echo ""
done
echo "  top 8:"; sort -k2 -gr "$D" | head -8 | awk '{printf "    frame %-6s %s\n",$1,$2}'
rm -f "$D" "$S"

cat <<'NOTE'

  Reading the scan -- compare each cut's score to how much footage was removed:
    high score + large removal   -> correct, reads as an edit
    high score + NEAR-ZERO removal -> STUTTER. Geometry changed under continuous
                                      motion. Give those two clips the SAME
                                      scale and position.
    near median                  -> invisible join (correct for a tiny removal)
  Measured stutter signature: difference 14.0 against a file median of 2.2 with
  only 1 frame of footage removed. Genuine cuts scored 19-25 because their
  difference came from content, not geometry.
NOTE

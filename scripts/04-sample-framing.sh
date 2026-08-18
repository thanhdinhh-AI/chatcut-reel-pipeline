#!/usr/bin/env bash
# Contact sheets for choosing the 9:16 crop offset per clip.
#
# Usage: 04-sample-framing.sh <proxy.mp4> <out.jpg> <cols>x<rows> <t1> <t2> ...
# Example: 04-sample-framing.sh A_proxy.mp4 framing.jpg 3x4 17.4 18.8 20.3 25.2 ...
#
# Sample AT LEAST 3 points per clip, including on short clips. One midpoint
# sample gave f=0.469 on a clip whose real range was 0.385-0.406, and that one
# bad number made every cut pop. Gridlines are every 10% of frame width; read
# the subject's head centre as a fraction f of source width.
set -euo pipefail
. "$(dirname "$0")/lib/common.sh"
need ffmpeg
F=${1:?see header}; OUT=${2:?}; GRID=${3:?}; shift 3
TMP=$(mktemp -d); i=0
for t in "$@"; do
  i=$((i+1)); n=$(printf "%02d" $i)
  ffmpeg -v error -ss "$t" -i "$F" -frames:v 1 \
    -vf "scale=320:180,drawgrid=w=32:h=180:t=1:c=cyan@0.95" -y "$TMP/f_$n.jpg"
done
ffmpeg -v error -i "$TMP/f_%02d.jpg" -vf "tile=${GRID}:margin=2:padding=2:color=yellow" \
  -frames:v 1 -y "$OUT"
rm -rf "$TMP"
echo "wrote $OUT ($i frames, grid $GRID) -- open it and read head-centre as a fraction of width"

#!/usr/bin/env bash
# 4K/29.97 source -> 1080p/30 proxy, and upload THIS rather than the original.
#
# Two problems solved at once:
#
# 1. SIZE. Measured 1609 MB -> 47 MB. On a ~3 MB/s link that is a 9-minute
#    upload turned into 20 seconds. The importer transcodes to 1080p anyway,
#    so there is no quality argument for shipping the 4K master.
#
# 2. COORDINATE SPACE. The proxy is 1920x1080, exactly what the editor stores.
#    Local ffmpeg crops used to check framing now use the SAME pixel space as
#    the timeline. Mixing 4K local coords with 1080p timeline coords silently
#    produces a "verification" of the wrong region entirely.
#
# 29.97 -> 30 IS A PULL-UP RETIME, NOT A PULLDOWN.
#   setpts=PTS/1.001 + atempo=1.001 keeps a strict 1:1 frame mapping.
#   Verified: 75.44s of 29.97 in -> exactly 2261 frames at 30 out, 0 duplicates.
#   Naive frame-rate conversion duplicates ~1 frame per 1000, which is a real
#   micro-stutter you cannot edit out later. The 0.1% speed change is inaudible.
set -euo pipefail
. "$(dirname "$0")/lib/common.sh"
need ffmpeg; need ffprobe
IN=${1:?usage: 02-make-proxy.sh <input> <output>}
OUT=${2:?usage: 02-make-proxy.sh <input> <output>}

echo "source:"
ffprobe -v error -select_streams v:0 \
  -show_entries stream=width,height,r_frame_rate,codec_name \
  -show_entries format=duration -of default=nw=1 "$IN" | sed 's/^/  /'

ffmpeg -v error -i "$IN" \
  -vf "scale=1920:1080:flags=lanczos,setpts=PTS/1.001" -r 30 \
  -c:v libx264 -preset medium -crf 18 -pix_fmt yuv420p -movflags +faststart \
  -af "atempo=1.001" -c:a aac -b:a 192k -ar 48000 \
  -y "$OUT"

echo "proxy:"
ffprobe -v error -select_streams v:0 \
  -show_entries stream=width,height,r_frame_rate,nb_frames \
  -show_entries format=duration -of default=nw=1 "$OUT" | sed 's/^/  /'
echo "  size: $(du -m "$OUT" | cut -f1) MB (source $(du -m "$IN" | cut -f1) MB)"

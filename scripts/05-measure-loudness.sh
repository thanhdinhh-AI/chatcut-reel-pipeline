#!/usr/bin/env bash
# Measure the ASSEMBLED CUT, not the raw source.
#
# Usage: 05-measure-loudness.sh <proxy.mp4> in1:out1 in2:out2 ...   (seconds)
# Example: 05-measure-loudness.sh C_proxy.mp4 165.57:168.47 168.47:170.30 ...
#
# WHY THIS MATTERS
# A raw take's peak and dynamic range are routinely dominated by material you
# are deleting: crew chatter, slate claps, the operator talking, long setup
# gaps, the subject standing further from the mic between takes. Measuring the
# raw file therefore throws away real headroom and can invent a compression
# problem that the actual cut does not have.
#
#            raw peak   cut peak   raw LRA   cut LRA
#   Reel B    -15.5      -16.4      11.9      3.8
#   Reel C    -13.4      -17.4      15.7      2.8     <- 4 dB of headroom
#
# Safe flat gain = -(true peak OF THE CUT) - 1.
# This predicted the rendered peak within 0.1 dB on five consecutive reels
# across three unrelated shoots. It is the most reliable rule in the pipeline.
set -euo pipefail
. "$(dirname "$0")/lib/common.sh"
need ffmpeg
F=${1:?see header}; shift
[ $# -gt 0 ] || die "give at least one in:out range in seconds"

filter=""; labels=""; n=0
for r in "$@"; do
  IN=${r%%:*}; OUT=${r##*:}; n=$((n+1))
  filter="${filter}[0:a]atrim=${IN}:${OUT},asetpts=N/SR/TB[a${n}];"
  labels="${labels}[a${n}]"
done
filter="${filter}${labels}concat=n=${n}:v=0:a=1[o]"

TMP=$(mktemp -u).wav
ffmpeg -v error -i "$F" -filter_complex "$filter" -map "[o]" -c:a pcm_s16le -y "$TMP"
echo "loudness of the assembled cut (${n} range(s)):"
ffmpeg -hide_banner -i "$TMP" -af "loudnorm=print_format=summary" -f null - 2>&1 \
  | grep -E "Input Integrated|Input True Peak|Input LRA" | sed 's/^/  /'
PEAK=$(ffmpeg -hide_banner -i "$TMP" -af "loudnorm=print_format=summary" -f null - 2>&1 \
  | grep "Input True Peak" | grep -o -- '-\?[0-9.]*' | head -1)
echo
awk -v p="$PEAK" 'BEGIN{printf "  => apply decibelAdjustment: %+.1f dB  (expect rendered peak ~ -1.0 dBTP)\n", -p-1}'
rm -f "$TMP"

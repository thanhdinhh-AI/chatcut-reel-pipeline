#!/usr/bin/env bash
# Cut-point analysis. This is the script that catches chopped words.
#
# Usage:  03-probe-cuts.sh <proxy.mp4> <floor_start_s> <floor_dur_s> <cut_ms> [cut_ms ...]
# Example:03-probe-cuts.sh A_proxy.mp4 14 2 21213 30353 35613 40853 47747
#
# <cut_ms> are the SOURCE times where each outgoing clip ends.
#
# ---------------------------------------------------------------------------
# TWO RULES THIS SCRIPT EXISTS TO ENFORCE
#
# RULE 1 -- PROBE THE SIDE BEFORE THE CUT.
#   The question is "was the outgoing word still sounding when we cut?", which
#   is answered by the audio BEHIND the cut point. Audio AHEAD of it belongs to
#   whatever comes next -- usually the next word, or a filler you deliberately
#   struck. Probing only forward flagged two perfectly clean cuts as choppy
#   (-37.3 and -38.6 dB) whose backward probes read -52.1 and -48.4. "Fixing"
#   those by extending is how struck filler words get resurrected into a cut.
#
# RULE 2 -- BROADBAND RMS CANNOT SEE A FRICATIVE.
#   Words ending in /s/ /z/ /ts/ /ks/ /st/ /f/ /sh/ have almost no low-frequency
#   energy. A cut inside one reads as silence broadband and as a chopped word to
#   the ear. Read the HF column, and read its SHAPE:
#
#       HF higher AFTER the cut than AT it  ==>  fricative is on the wrong side.
#       HF peaks BEFORE the cut and decays  ==>  the word completed. Good.
#
# Real cases this caught, all of which broadband called clean:
#   "success"     /s/   HF -58.4 at cut, -51.4 at +80ms   -> truncated
#   (word ending /st/)  /st/  HF -53.6 at cut, -51.2 at +40ms   -> truncated
#   "restaurants" /ts/  HF -57.0 at cut, -52.5 at +40ms   -> truncated
# ---------------------------------------------------------------------------
set -euo pipefail
. "$(dirname "$0")/lib/common.sh"
need ffmpeg

F=${1:?see header for usage}; FS=${2:?}; FD=${3:?}; shift 3
[ $# -gt 0 ] || die "give at least one cut time in ms"

echo "room floor over ${FD}s at ${FS}s:  $(room_floor "$FS" "$F" "$FD")"
echo "  (thresholds are relative to this, never absolute)"
echo

for c in "$@"; do
  echo "cut @ ${c}ms"
  printf "  %-9s %-14s %-14s\n" "offset" "broadband" "HF>3kHz"
  for off in -80 -40 0 40 80 120 160 200; do
    t=$(awk "BEGIN{printf \"%.4f\", ($c+$off)/1000}")
    [ "$(awk "BEGIN{print ($t<0)}")" = "1" ] && continue
    printf "  %+-9s %-14s %-14s\n" "${off}ms" "$(rms_bb "$t" "$F")" "$(rms_hf "$t" "$F")"
  done
  echo "  read: broadband at -40/0 = is the word still sounding?"
  echo "        HF rising after 0   = fricative truncated, extend the clip"
  echo
done

cat <<'NOTE'
Before extending a clip, check WHAT you would pull in. Probe the gap in 40ms
steps and look at the shape:
  monotonic decay          -> the outgoing word's own tail. Safe to absorb.
  sustained voiced plateau -> a real filler. Absorbing it puts the filler back.
Beware the hybrid: ASR ends fricative-final words early and sometimes labels
the tail as a filler. One reel had "success." tagged as ending at 47.760 with
47.76-47.96 marked "Uh," -- that "Uh," was the "-cess". Striking it cut the
word in half. A single decaying hump with elevated HF is the word, not an "uh".
NOTE

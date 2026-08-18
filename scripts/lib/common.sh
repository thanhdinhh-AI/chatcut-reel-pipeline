#!/usr/bin/env bash
# Shared measurement helpers.
#
# THE ONE THING TO UNDERSTAND: there are two probes, not one.
#
#   rms_bb  broadband RMS  -- sees vowels and voiced consonants
#   rms_hf  >3kHz RMS      -- sees FRICATIVES (/s/ /z/ /ts/ /ks/ /st/ /f/ /sh/)
#
# Broadband RMS is BLIND to word-final fricatives. They carry almost no
# low-frequency energy, so a cut sitting in the middle of one measures as
# silence while the ear plainly hears a chopped word. Every "clean" cut that
# a listener later flagged as choppy was a fricative that only the HF probe
# could see. Always run both.

rms_bb() { # <start_s> <file> [dur_s=0.04]
  ffmpeg -v error -ss "$1" -t "${3:-0.04}" -i "$2" -map 0:a:0 \
    -af "aresample=16000,astats=metadata=1:reset=1,ametadata=print:key=lavfi.astats.Overall.RMS_level:file=-" \
    -f null - 2>/dev/null | grep -o '=-\?[0-9.]*$' | tr -d '=' | head -1
}

rms_hf() { # <start_s> <file> [dur_s=0.04]
  ffmpeg -v error -ss "$1" -t "${3:-0.04}" -i "$2" -map 0:a:0 \
    -af "aresample=16000,highpass=f=3000,astats=metadata=1:reset=1,ametadata=print:key=lavfi.astats.Overall.RMS_level:file=-" \
    -f null - 2>/dev/null | grep -o '=-\?[0-9.]*$' | tr -d '=' | head -1
}

# Room floor. Thresholds are RELATIVE to this, never absolute.
# Measured floors so far: -55 dB (studio-ish), -49 dB, -50 dB. The HF floor
# sits far lower than the broadband floor (e.g. -69.8 vs -55) -- measure both.
room_floor() { # <start_s> <file> <dur_s>
  echo "broadband=$(rms_bb "$1" "$2" "$3")  hf=$(rms_hf "$1" "$2" "$3")"
}

die() { echo "error: $*" >&2; exit 1; }
need() { command -v "$1" >/dev/null 2>&1 || die "$1 not found on PATH"; }

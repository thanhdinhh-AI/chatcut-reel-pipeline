#!/usr/bin/env bash
# Pull source footage from Google Drive.
#
# Shared-with-me folders are NOT on the mounted G: drive (only My Drive and
# Shared drives mount), so go through the API. This uses the `gws` CLI; swap in
# rclone/gdown/curl as you like — only the two lessons below matter.
#
# Usage: 01-pull-source.sh <fileId> <output>
#
# LESSON 1 -- DOWNLOAD SERIALLY, NOT IN PARALLEL.
#   Measured: one stream 2.9 MB/s. Four parallel streams 1.5 MB/s AGGREGATE.
#   The cap is total bandwidth, so extra connections only add contention. Four
#   clips in parallel had the first one landing in 59 minutes; serially it
#   landed in 9. Start the download first, then do everything else while it runs.
#
# LESSON 2 -- MOOV IS AT THE FRONT, SO A PARTIAL FILE IS INSPECTABLE.
#   ffprobe and single-frame extraction work on a still-downloading file. Use
#   that to scout framing and setting early. Do NOT use it to choose your take:
#   the best material frequently sits late in the roll (one 13-minute roll had
#   four alternate takes of the same line, and the best was the third).
#
# Drive has no recursive search — walk `'<folderId>' in parents` level by level.
set -euo pipefail
ID=${1:?usage: 01-pull-source.sh <fileId> <output>}
OUT=${2:?usage: 01-pull-source.sh <fileId> <output>}
command -v gws >/dev/null 2>&1 || { echo "gws not found; substitute your own Drive client" >&2; exit 1; }
S=$(date +%s)
gws drive files get \
  --params "{\"fileId\":\"$ID\",\"alt\":\"media\",\"supportsAllDrives\":true,\"acknowledgeAbuse\":true}" \
  -o "$OUT"
E=$(date +%s); SZ=$(stat -c %s "$OUT")
awk -v b="$SZ" -v s="$((E-S))" 'BEGIN{printf "done: %.0f MB in %ds (%.1f MB/s)\n", b/1e6, s, b/1e6/(s?s:1)}'

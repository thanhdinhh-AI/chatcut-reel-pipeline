# chatcut-reel-pipeline

Turning raw 16:9 talking-head footage into post-ready 9:16 captioned Reels —
the process, the measurement scripts, and the motion-graphic source.

This repo is **the method, not the material.** No client footage, no renders, no
project IDs, no credentials. Everything here is reusable on your own media.

## Why this exists

Most of a short-form edit is judgement, and judgement is hard to hand over. What
*can* be handed over is the set of measurements that catch the defects a person
would otherwise only find by watching the finished cut and going "that felt off".

Every rule in here was written after a specific failure, and each one names the
failure. Nothing is included because it sounded like best practice.

The measurements exist because a reviewer kept catching things the checks
missed — a chopped word, a stutter, a CTA that flashed by. Each catch produced a
new instrument, and the instruments are the actual deliverable.

## Known gaps

Read this before you run anything, so you know what the output will not include.
These are unbuilt stages, not bugs, and reporting them back is wasted effort.

**No colour grading.** There is no grading stage anywhere in the twelve steps.
Delivered files measure luma YAVG median **57/255** and saturation SATAVG **3.2**,
which is objectively flat and dark next to a finished short. Source shot on a
Canon log profile (`yuv422p10le`, `color_transfer=unknown`) always needed a
transform, and this pipeline never applies one. `builtin:canon-log3-709` applied
per item is the untested lead.

**No subject tracking.** Every crop is a static rectangle chosen once per clip.
When the speaker moves inside a clip, the frame does not follow. The only
workaround in here is to split at a natural pause and give each piece its own
crop, which is manual and only works where a pause exists.

**No visual treatment beyond captions.** No b-roll, no cutaways, no in-clip
motion. Selection, reframe and captions is the whole of it.

**Nobody outside the author has run this end to end.** Every "verified" in these
docs was verified by the person who wrote them. If you are the second person
through, expect to find things these instruments do not check for.

## Start here

- **[docs/PIPELINE.md](docs/PIPELINE.md)** — the full twelve-step process with
  every trap called out. Read this first.
- **[docs/MEASUREMENTS.md](docs/MEASUREMENTS.md)** — the reference numbers, and
  which ones actually generalise across shoots.
- **[reference/crop-geometry.md](reference/crop-geometry.md)** — 9:16 crop maths
  and the punch-pattern rule that prevents stutters.
- **[motion-graphics/](motion-graphics/)** — lower third + end card, and the
  validator's code contract.

## Requirements

- `ffmpeg` / `ffprobe` on PATH
- A ChatCut account and its MCP plugin, for the edit itself
- Some way to fetch your source media (`scripts/01-pull-source.sh` uses the `gws`
  Google Workspace CLI; substitute freely)

Scripts are POSIX shell and run under bash, including Git Bash on Windows.

## The scripts

| Script | What it does |
|---|---|
| `01-pull-source.sh` | Fetch source media. Serially — parallel is *slower*. |
| `02-make-proxy.sh` | 4K/29.97 → 1080p/30 pull-up proxy. Upload this, not the master. |
| `03-probe-cuts.sh` | **Two-sided, two-band cut analysis.** The one that catches chopped words. |
| `04-sample-framing.sh` | Contact sheets for choosing the crop offset per clip. |
| `05-measure-loudness.sh` | Loudness of the **assembled cut**, not the raw source. |
| `06-verify-export.sh` | Difference scan, opening check, loudness, on the rendered file. |

## The four findings that matter most

If you read nothing else:

**1. Broadband RMS cannot see a word-final fricative.** `/s/ /ts/ /ks/ /st/`
carry almost no low-frequency energy, so a cut sitting inside one measures as
silence while the ear hears a chopped word. Probe a high-passed copy too, and
judge by *shape*: HF higher after the cut than at it means the fricative is on
the wrong side.

**2. Probe the side *before* the cut.** The audio after it belongs to the next
word, or to a filler you deliberately removed. Probing forward called two clean
cuts choppy; "repairing" those is how deleted filler words get resurrected.

**3. Measure loudness on the assembled cut.** Raw-source peak and dynamic range
are dominated by material you are deleting — crew chatter, slate claps, setup
gaps. On one reel the cut had 4 dB more headroom than the raw file suggested,
and a dynamic range of 2.8 LU against the raw file's 15.7.

**4. A scale change only reads as an edit if enough footage was removed.** Below
~5 frames, adjacent clips must share scale *and* position, or the subject moves
continuously while the frame pops — a stutter, not a cut. Fix cut points first,
*then* assign the punch pattern, because extending a clip shrinks the gap.

## Verification discipline

The thread running through all of this: **verification has to match the defect
class.** A check that passes in the wrong dimension is not verification.

- Still frames cannot catch motion defects → run the frame-difference scan.
- One frame cannot catch a hold-time defect → sample the card's whole duration.
- Broadband RMS cannot catch a fricative → run the high-passed probe.
- A successful render call is not proof → download the frames and look.

Before claiming something is verified, name what the check you ran *cannot* see,
and then run the instrument that can.

## Calibration warning

The threshold numbers here come from four shoots. The **structural** rules
(probe both sides, probe both bands, measure the cut, the 5-frame rule) held
everywhere. The **absolute** numbers did not: room floors alone ranged from -55
to -49 dB. Measure your own floor and read every threshold relative to it.

The one formula that survived unchanged across every reel is
`safe gain = −(true peak of the cut) − 1`, which predicted the rendered peak
within 0.1 dB five times out of five.

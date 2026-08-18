# Reference measurements

Numbers from five reels across four unrelated shoots. Included so you can sanity-
check your own readings — **not** so you can copy the thresholds. See the bottom
section for which of these actually generalise.

## Output

| | Reel 1 | Reel 2 | Reel A | Reel B | Reel C |
|---|---|---|---|---|---|
| Source length | 2:13 | 4:55 | 1:15 | 2:15 | 4:49 |
| Source size | 1.4 GB | 3.1 GB | 1.6 GB | 1.4 GB | 3.1 GB |
| Output | 46.4s | 42.0s | 40.0s | 41.1s | 31.0s |
| Clips / joins | 7 / 6 | 8 / 7 | 7 / 6 | 5 / 4 | 7 / 6 |
| Cuts needing repair | 3 of 6 | 1 of 7 | 3 of 6 | 1 of 4 | 2 of 6 |
| Gain applied | +20 dB | +18 dB | +15.6 | +15.4 | +16.4 |
| **Predicted peak** | -1.3 | -1.5 | -1.0 | -1.0 | -1.0 |
| **Actual peak** | **-1.3** | **-1.6** | **-1.0** | **-1.1** | **-1.0** |
| Integrated | -19 LUFS | — | -19.6 | -21.0 | -19.5 |

`safe gain = −(true peak of the cut) − 1` predicted the rendered peak within
0.1 dB **five times out of five**, across three different rooms and mic
distances. This is the most reliable rule in the pipeline.

## Room floors — why thresholds must be relative

| Shoot | broadband floor | HF (>3kHz) floor |
|---|---|---|
| Shoot 1 (studio-ish restaurant) | -55 dB | -69.8 dB |
| Shoot 2 (dining room, wide) | -49 dB | -70.1 dB |
| Shoot 3 (bright counter area) | -50 dB | -61.1 dB |

A 6 dB spread in broadband floor, and 9 dB in HF floor. An absolute threshold
table ("choppy above -45 dB") only holds on the room it was written for.

Relative form that did hold: **choppy at ~10 dB or more above the floor, clean
within ~3 dB of it.**

## Raw source vs assembled cut

The reason to measure the cut and not the file:

| | raw peak | cut peak | raw LRA | cut LRA |
|---|---|---|---|---|
| Reel B | -15.5 | **-16.4** | 11.9 | **3.8** |
| Reel C | -13.4 | **-17.4** | 15.7 | **2.8** |
| Reel A | -16.6 | -16.6 | 7.0 | 4.7 |

Reel A shows the case where it makes no difference — the peak happened to sit in
kept material. Reel C shows the case where it makes 4 dB of difference, and where
the raw LRA of 15.7 would have argued for compression that the actual 2.8 LU cut
did not need.

## Frame-difference profiles

Run on the exported file. Median and p95 vary hugely with shot size, so compare
each cut against **its own file's** distribution, not against these numbers.

| | median | p95 | notes |
|---|---|---|---|
| Reel A | 2.27 | 7.51 | medium close-up, animated hands |
| Reel B | 0.98 | 2.00 | wide shot, small subject — everything scores lower |
| Reel C | 1.74 | 5.68 | medium close-up |

Interpretation is always relative:

| Difference | Footage removed | Verdict |
|---|---|---|
| high | large | correct, reads as an edit |
| **high** | **near zero** | **stutter** |
| near median | any | invisible join |

Worked examples:

- **Stutter signature:** difference 14.0 against a median of 2.2, with **1 frame**
  removed and a scale change. Genuine cuts in the same file scored 19–25 because
  their difference came from content advance, not geometry.
- **Correct invisible join:** 1.4 frames removed, matched scale and position →
  scored **2.01 against a p95 of 2.00**. Exactly right for a removal that small.
- **Correct visible edit:** 21 frames removed with a scale *and* position change →
  scored 15.9 against a p95 of 2.0, and reads as a deliberate cut because the
  caption changes across it too.

## Fricative truncation

All of these measured "clean" on broadband RMS and were audibly chopped:

| word | ending | broadband at cut | HF at cut | HF after | fixed by |
|---|---|---|---|---|---|
| "success" | /s/ | -48.4 | -58.4 | **-51.4** @ +80ms | +4 frames |
| (word ending /st/) | /st/ | — | -53.6 | **-51.2** @ +40ms | +2 frames |
| "restaurants" | /ts/ | — | -57.0 | **-52.5** @ +40ms | +5 frames |
| "table" | /l/ | — | -58.3 | decays to -63 @ +160ms | +4 frames |

After repair, HF peaks *before* the cut and decays through it:

| word | HF before | HF at cut | HF after |
|---|---|---|---|
| "success" | -40.4 (peak) | -44.8 | -51.9 |
| "restaurants" | -37.6 (peak) | -42.6 | -46.6 |

## Throughput

- Drive download, single stream: **2.9 MB/s**
- Drive download, four parallel streams: **1.5 MB/s aggregate** — parallelism is
  a net loss; the cap is total bandwidth
- Proxy transcode, 4K HEVC → 1080p H.264 CRF18: roughly **0.9x realtime**
- Proxy size reduction: **1609 MB → 47 MB** (34x)
- Cloud render, ~40s reel at 1080p: **60–190 seconds**

## What generalises and what does not

**Held across every shoot:**

- `safe gain = −(true peak of the cut) − 1`
- Probe both sides of the cut; probe both frequency bands
- Measure the assembled cut, not the raw source
- Below ~5 frames removed, adjacent clips must share scale and position
- Pre-roll plus a short fade-in on clip 1, every time

**Did not generalise — measure your own:**

- Room floor (-55 / -49 / -50 dB broadband; -69.8 / -70.1 / -61.1 HF)
- Frame-difference median and p95 (0.98 to 2.27 median)
- How many cuts need repair (1-of-7 to 3-of-6 — entirely down to where ASR
  boundaries happen to fall)
- Crop offset `f` (0.36 to 0.56, and one clip needed two different values
  because the subject walked across frame)
- Gain (+15.4 to +20 dB)
- **Whether full-bleed beats letterboxing.** An earlier version of this file
  listed "full-bleed wins even on wide shots" as universal. It is not. See the
  correction in `docs/PIPELINE.md` step 7 and `reference/crop-geometry.md`.

# 9:16 crop geometry

Full-bleed 1080x1920 from a 1920x1080 asset. `f` is the subject's head centre
as a fraction of source width (read off the contact sheet from `04-sample-framing.sh`).

| | width | height | top | left |
|---|---|---|---|---|
| **base** | 3413 | 1920 | 0 | `540 - 3413*f` |
| **punch** (~9% tighter) | 3720 | 2093 | 0 | `540 - 3720*f` |

Keep `top: 0` on punched clips. Cropping from the bottom preserves headroom;
a centred punch clips the crown.

Set these per item yourself. **Do not trust `fit:"cover"`** — it scales to 1.78x
and centre-crops, which shoves an off-centre subject to the frame edge.

Better still: create the project at 1080x1920 from the start, so the timeline is
born vertical and the cover-fit trap never arises.

## Full-bleed vs letterbox

Full-bleed wins even on wide shots. Tested directly on a wide establishing shot
where the speaker was discussing window light, expecting the crop to lose the
window: the crop kept him readable *and* kept window light in frame, while
letterboxing made him too small to read on a phone. Letterbox only if the frame
carries information that genuinely cannot survive a crop.

## The punch pattern, and the stutter it can cause

Alternating a ~9% punch-in on every other clip makes cuts read as a two-angle
rhythm rather than glitches. But:

> **A scale change only reads as an edit if enough footage was removed.
> Below ~5 frames, adjacent clips MUST share scale AND position.**

If a cut-point extension shrinks the removed-footage gap toward zero while the
scale still changes, the subject moves continuously while the frame pops. That
is not a cut, it is a stutter. Measured: frame-difference 14.0 against a file
median of 2.2, with 1 frame removed.

**Order of operations: fix cut points FIRST, then assign the punch pattern from
the final gaps.** Doing it the other way means re-deriving the whole pattern.

A worked example where this mattered: two clips ended up 1.4 frames apart after
an extension. Giving them identical scale and position produced a join scoring
2.01 against a p95 of 2.0 — completely invisible, which is exactly right for a
1.4-frame removal.

# Raw footage to post-ready vertical Reel

A repeatable pipeline for turning a 16:9 talking-head take into a 9:16 captioned
short, using ChatCut for the edit and ffmpeg for measurement.

Verified end to end on **five reels across four unrelated shoots** — different
speakers-in-frame, rooms, lighting, framing, source lengths (75s to 13 min) and
content types (ad read, testimonial, tutorial, sponsor spot).

> **Before running this, read the Known gaps section in [../README.md](../README.md).**
> Colour grading, subject tracking and any visual treatment beyond captions are
> not built. The output is a correct cut, not a finished-looking short.

---

## The eleven steps

1. Pull the source → 2. Make a 1080p proxy → 3. Import → 4. Transcribe →
5. Script-edit the cut → 6. Fix cut points → 7. Reframe to 9:16 →
8. Audio gain → 9. Captions → 10. Motion graphics → 11. Verify → 12. Export

Steps 6 and 7 are in that order deliberately. See *The stutter* below.

---

## 1. Pull the source

`scripts/01-pull-source.sh`

**Serially, not in parallel.** One stream measured 2.9 MB/s; four parallel
streams measured 1.5 MB/s *aggregate*. Four clips in parallel had the first
landing in 59 minutes; serially it landed in 9.

Start the download first, then do everything else while it runs. `moov` sits at
the front of these files, so `ffprobe` and single-frame extraction work on a
partially downloaded file — useful for scouting framing early, but **do not
choose your take from a partial file**.

## 2. Make a 1080p proxy — upload this, not the master

`scripts/02-make-proxy.sh`

Measured 1609 MB → 47 MB. The importer transcodes to 1080p anyway, so there is
no quality argument for uploading the 4K master, and two things improve:

- **Upload time** collapses from ~9 minutes to ~20 seconds on a 3 MB/s link.
- **The coordinate-space trap disappears.** The proxy is 1920x1080, exactly what
  the editor stores, so local ffmpeg crops used to verify framing now use the
  same pixel space as the timeline. Mixing 4K local coords with 1080p timeline
  coords silently "verifies" the wrong region entirely.

**29.97 → 30 is a pull-up retime, not a pulldown.** `setpts=PTS/1.001` plus
`atempo=1.001` keeps a strict 1:1 frame mapping — verified, 75.44s of 29.97 in
produced exactly 2261 frames at 30 out with zero duplicates. Naive frame-rate
conversion duplicates roughly one frame per thousand, a real micro-stutter you
cannot edit out afterwards. The 0.1% speed change is inaudible.

> The importer **force-normalises every video to 30fps** regardless of what you
> upload, so build the timeline at 30. Advice to "match the source fps" is wrong
> here — a 29.97 timeline fights its own asset.

## 3–4. Import and transcribe

Create the project **at 1080x1920 from the start**. Then the timeline is born
vertical, the cut composes directly from library rows, and the `fit:"cover"`
trap never arises.

Import often reports `transcription: skipped`. Kick it manually
(`retry_transcription`); it takes well under a minute for a few minutes of audio.

## 5. Script-edit the cut

`read_script` → edit `timelineMd` → `apply_script`. Always `preview: true` first.

**Always pass `showSilence: true`.** It is off by default, which hides every
intra-segment hesitation in the take.

### Read the whole transcript before selecting

Raw rolls are messy in specific, recurring ways:

- **A second speaker.** Director/operator lines are diarized separately. Never
  pull those rows.
- **Talk addressed to the editor.** "Editor note.", "Are we filming?", and in one
  case the speaker reading the teleprompter script aloud flatly and saying "Blah,
  blah, blah". None of it is content, all of it transcribes cleanly, and it sits
  *before* the usable take rather than after it.
- **Many takes of one line.** One roll had **four** alternate takes of the same
  CTA plus three false starts. The best was the third, not the last. Picking the
  final take by default is a coin flip.
- **Platform-specific alternates.** A set of YouTube pre-roll "don't hit skip"
  hooks is excellent on YouTube and meaningless on Instagram, which has no skip
  button. This also applies to CTA wording *inside* an otherwise good take —
  "link in the description" is YouTube language that is simply wrong on
  Instagram. Sometimes the right answer is that the reel belongs on a different
  platform.
- **Profanity and outtakes** cluster at the tail. Read to the last segment.
- **Whose asset is this?** One clip turned out to be a testimonial the speaker
  recorded *for a third-party vendor*, opening with eight segments of handoff
  instructions spoken directly to them. Work out who the video is for before
  deciding what the CTA says — and never invent an offer for a company whose
  actual offer you do not have.

### Silence handling

Triage by **position, not length**: a pause at a sentence boundary is a beat you
will otherwise spend a round restoring; a pause mid-phrase is the stutter.

Delete with strike syntax on the marker itself:
`[s23] 20 total ~~[silence=0.32s]~~ turnover last year,`
Deleting the marker text without `~~ ~~` silently does nothing.

> **You can only strike INTRA-segment silences.** A marker rendered at the *end*
> of a row is the gap *between* that segment and the next, and striking it is
> rejected. That gap is dropped automatically when the two segments are **not**
> adjacent in your cut, and **plays in full** when they are. A **7.92-second dead
> hole** shipped straight through a script edit this way, in the middle of the
> best take.
>
> Removing it is a timeline operation, not a script edit:
> 1. `split_item` at the frame where the gap starts.
> 2. `edit_item` on the second piece: push `sourceStartFromInSeconds` past the
>    gap **and** shrink `durationInFrames` by the same amount, with `ripple:true`.
>
> Sanity-check the preview's reported duration against the sum of your intended
> clips. If it is longer, an inter-segment gap survived.

> **Re-reading the script can renumber every segment.** The same line moved from
> `[s33]` to `[s32]` between two reads because transcription finished in between.
> `apply_script` refuses a stale `script-stamp` — that guard is load-bearing.
> Never carry `[sN]` ids across a re-read.

Other traps: never rewrite the words in an `[sN]` row (matching tolerates case
and punctuation, not changed words), and remember `apply_script` **drops every
audio transition**, so re-run the audio smoothing pass after every script edit.

Target ~30–50s for a Reel.

## 6. Fix cut points

`scripts/03-probe-cuts.sh` — **the script that catches chopped words.**

Script edits trim to ASR word boundaries, which mark the end of the *phoneme*,
not the end of the *acoustic decay*. How often this bites varies entirely by
where the boundaries happen to fall: one reel needed 3 of 6 cuts repaired,
another needed 1 of 7. Measuring is cheap; assuming either way is wrong.

### Rule 1 — probe the side *before* the cut

The question is "was the outgoing word still sounding when we cut?", answered by
the audio *behind* the cut. Audio *ahead* of it belongs to whatever comes next.

Probing only forward flagged two clean cuts as choppy at -37.3 and -38.6 dB;
their backward probes read -52.1 and -48.4. "Fixing" those by extending is
exactly how struck filler words get resurrected into a finished cut.

### Rule 2 — broadband RMS cannot see a fricative

**This is the biggest hole in any RMS-only approach, and it shipped defects in
three consecutive reels that a listener caught by ear.**

`/s/ /z/ /ʃ/ /f/ /ts/ /ks/ /st/` carry almost no low-frequency energy. A cut
inside one measures as silence broadband and sounds like a chopped word.

| word | broadband at cut | HF at cut | HF just after |
|---|---|---|---|
| "suc**cess**" /s/ | -48.4 → "clean" | -58.4 | **-51.4** at +80ms |
| a word ending /st/ | — | -53.6 | **-51.2** at +40ms |
| "restauran**ts**" /ts/ | — | -57.0 | **-52.5** at +40ms |

Probe a high-passed copy (`highpass=f=3000`) alongside the broadband one. **The
test is shape, not level:** if HF is higher *after* the cut than *at* it, the
fricative is on the wrong side. After repair, HF should peak *before* the cut and
decay through it.

### Thresholds are relative to the room floor

Measured floors: **-55 dB**, **-49 dB**, **-50 dB** across three shoots. The HF
floor sits far lower than the broadband floor (-69.8 vs -55). Generalised:
**choppy at ~10 dB or more above the floor, clean within ~3 dB of it.**

### Before extending, check what you would pull in

Probe the gap in 40ms steps and read the shape:

- **monotonic decay** → the outgoing word's own tail. Safe to absorb.
- **sustained voiced plateau** → a real filler. Absorbing it puts the filler back.

Beware the hybrid: ASR ends fricative-final words early and sometimes labels the
tail as a filler. One take had "success." tagged as ending at 47.760 with
47.76–47.96 marked `"Uh,"` — that "Uh," was the `-cess`. Striking it cut the word
in half. A single decaying hump with elevated HF is the word; a separate voiced
plateau after a dip is a filler.

Calibration when you do extend: **sentence boundary** → extend fully (~9 frames)
to restore the natural beat; **mid-phrase splice** → extend slightly (~4 frames),
because a full pause mid-phrase sounds like a stumble.

> Changing `sourceStartFromInSeconds` without also extending `durationInFrames`
> trims the tail, which can truncate a word and silently drop it from the caption
> plan. Always adjust both, and re-read captions after.

## 7. Reframe to 9:16

`scripts/04-sample-framing.sh`, then `reference/crop-geometry.md`.

Sample **at least 3 points per clip**, including short ones. One midpoint sample
gave f=0.469 on a clip whose real range was 0.385–0.406, and that single bad
number made every cut pop.

**Full-bleed is the default, not the rule.** Crop first, but check what the
speaker is referring to before you commit.

The base crop shows only about **32% of source width** (1080/3413), centred on
`f`. Anything further than ~0.16 of frame width from `f` is outside the picture.
So the test is arithmetic, not taste: note where on screen the objects he names
actually sit, and compare against that window.

- Speaker references nothing outside the crop → full-bleed.
- Speaker names, points at, or demonstrates something that falls outside it →
  the wide composition *is* the content. Letterbox it, or use the hybrid wide
  (`reference/crop-geometry.md`) which shows ~66% of source width.

This corrects an earlier version of this doc, which claimed full-bleed wins
universally on the strength of one wide establishing shot where the speaker
discussed window light and the window happened to sit close to him. It does not
generalise: on a later tutorial the same reasoning cropped out the tripod and
phone the speaker was naming on camera, at 0.66-0.70 of frame width. Published
tutorials from the same channel letterbox exactly those shots, for exactly this
reason.

When a clip's range is genuinely wide because the subject *moves*, do not average
it. Split the clip at a natural pause and give each piece its own crop; the pause
removal earns the framing change.

### The stutter

> **A scale change only reads as an edit if enough footage was removed. Below ~5
> frames, adjacent clips MUST share scale AND position.**

Step 6 will silently break this: extending an outgoing clip shrinks the
removed-footage gap, and if that gap collapses toward zero while the scale still
changes, the subject moves continuously while the frame pops. That is not a cut,
it is a stutter — measured at frame-difference 14.0 against a file median of 2.2
with 1 frame removed, while genuine cuts scored 19–25 because their difference
came from *content*.

**Do step 6 first, then assign the punch pattern from the final gaps.** After any
timing change, re-check every gap.

Done right, a 1.4-frame join with matched scale and position scored **2.01
against a p95 of 2.0** — completely invisible, which is correct for a removal
that small.

## 8. Audio

`scripts/05-measure-loudness.sh`

**Measure the assembled cut, not the raw source.** A raw take's peak and dynamic
range are routinely dominated by material you are deleting.

| | raw peak | cut peak | raw LRA | cut LRA |
|---|---|---|---|---|
| Reel B | -15.5 | **-16.4** | 11.9 | **3.8** |
| Reel C | -13.4 | **-17.4** | 15.7 | **2.8** |

On C that is **4 dB of headroom** the raw measurement would have thrown away,
plus a false LRA reading that argued for compression the cut did not need.

**Safe flat gain = −(true peak of the cut) − 1.** This predicted the rendered
peak within 0.1 dB on five consecutive reels. Trust it.

Field notes: `volume` is a 0–1 linear ratio, so use `decibelAdjustment` for dB.
Run the audio-smoothing pass for crossfades at the joins; it is idempotent and
survives later duration changes.

> **The exposed-edge fade will eat your first word.** The smoothing pass puts a
> fade on exposed start/end edges (4 frames = 133ms by default). If clip 1 begins
> at the word onset, that fade swallows the first syllable and the reel sounds
> like you joined mid-sentence.
>
> Fix: `audioFadeIn: 0.02`–`0.05` **plus ~100ms of room-tone pre-roll**. Do this
> on every reel — one reel was missed and the report back was *"started off at
> roughly halfway through the first word."*
>
> **Check what the pre-roll actually contains.** If the in-point came from
> striking a leading word, the clip begins on that word's *decay tail* and the
> fade then eats what remains — two failures stacked. The reliable in-point is
> **room tone, not a word boundary**. Where the only material before the first
> word is a struck word, extend `sourceStartFromInSeconds` back into the room
> tone: the audio plays the leading word while the strike keeps it out of the
> captions, which for a leading conjunction ("Because", "And", "So") is what a
> caption should do anyway.

> **Extending a clip can resurrect struck words.** Word-level strikes are stored
> as trimmed ranges, so growing a clip back over that range replays the audio.
> After any duration change, re-read the script with `showSilence: true`.

Voice isolation is unavailable headless — it needs the editor open or a local
install. Flat gain raises room tone along with the voice; the real fix is the
separate field-recorder tracks, which is a multicam-sync job.

## 9. Captions

`reference/caption-style.json`. Order: `enable` → `style` → `layout` → `refresh`.

Base colour must be **dimmer** than the highlight colour or the active-word
highlight is invisible. Setting both to white is the mistake; the tool warns but
still applies it.

**Leave pagination on auto.** Forcing max-characters low re-paginates across
phrase boundaries and produces nonsense cards. Auto produced clean phrase-shaped
cards on every reel.

> **ASR mangles brand names and captions inherit it.** A sponsor read transcribed
> **7shifts** as "seven shifts" every single time — misspelling the sponsor in
> 78px type. The transcript `fix` action cannot solve this: it replaces exactly
> one word and rejects an empty replacement, so "seven shifts" → "7shifts" leaves
> an orphan "shifts".
>
> Fix at the display layer with `set_card_text`. The revision changes after every
> card edit, so chain the one returned by the previous call. Custom cards survive
> a later `refresh`.

Re-`refresh` after every timing edit.

## 10. Motion graphics

`motion-graphics/` — includes the validator's code contract, which is not obvious
and rejected three attempts before taking.

Two that earn their place: a **lower third** identifying the speaker, and an
**end card** carrying the offer, which lets you drop a weak verbal sign-off and
still keep the CTA on screen.

**Budget hold time, not entrance time.** See `motion-graphics/README.md` — a card
whose CTA was legible for 0.7s passed every "does it render" check and shipped
in two reels.

## 11. Verify

`scripts/06-verify-export.sh` — run it on the **rendered file**.

Still frames cannot catch motion defects. Three defects shipped past
frame-by-frame inspection because each individual frame looked correct: a
swallowed first syllable, a 0.7s CTA, and a scale-pop stutter. Sampling stills
proves the picture composes; it says nothing about what happens *between* frames.

| Difference | Footage removed | Verdict |
|---|---|---|
| high | large | correct — reads as an edit |
| **high** | **near zero** | **stutter — geometry changed under continuous motion** |
| near median | any | invisible join |

Also check: the opening for a swallowed syllable, every MG's *settled* state
sampled across its whole duration, and the caption text.

**A successful render call is not verification.** Download the frames and look at
the pixels.

## 12. Export

`submit_export {format:"video", codec:"h264", resolution:"1080p", fps:30}` then
poll `track_export`. Metered — batch your changes and export once.

# Motion graphics

Authored with `create_motion_graphic_from_code`. Both are validated and rendering.

## The validator's code contract

Three rejected attempts before this took. The rules are not all obvious:

- Must be a **component**, not a bare expression:
  `const MyCard = ({ item }) => { ...; return (<div style={rootStyle}>…</div>); };`
- **No top-level constants.** Everything lives inside the component.
- Read props as **literal `item.props.<key>`**. The validator text-scans for
  `props.<key>`, so aliasing (`const p = item.props; p.name`) fails with
  *"declared in properties array but not used in code"* even though it would
  work fine at runtime.
- Every declared property must be read, and every read property declared.
- **`durationInFrames` is not in scope.** Expose the exit frame as a numeric prop.
- No imports, no exports. `useCurrentFrame`, `interpolate`, `Easing`,
  `AbsoluteFill`, `Img`, `Video` are pre-injected globals.

Assets are **project-scoped** — recreate them per project rather than sharing one.

## Changing copy

- Per placed instance: `edit_item` → `propertyOverrides: {key: value}`
  (not `props`, not `motionGraphicProps` — both are rejected).
- Asset-level default: `edit_asset` → `propertyDefaults`.

## Budget hold time, not entrance time

The first end card spread its entrance across frames 0–58 of a 75-frame card and
began exiting at 65 — so the CTA, the single most important element, was legible
for **0.7 seconds**. It passed every "does it render" check and still failed its
job, and shipped in two reels before anyone caught it.

Rule: on any card carrying a CTA or a date, the settled state must hold **≥1.5s**,
and you verify it by sampling the card across its whole duration in the exported
file, not by looking at one frame. Current build: 105 frames (3.5s), everything
settled by frame 34, exit at 92 → **1.9s of hold**.

Longer is not automatically better — the card carries no audio, so every extra
frame is dead air and Reels loop straight back to the hook. Fix the choreography
before reaching for more duration.

// End Card — Neon Ring
// Asset box: 1080 x 1920 (full frame, opaque), 105 frames @30fps.
// Place with alignTo:"track-end" on the video track.
//
// Properties (key, label, type, defaultValue):
//   kicker     Kicker                text    "Client testimonial"
//   headline   Headline              text    "Acme Studio"
//   sub        Sub line              text    "Jordan Ellis, Head Chef at Northside Kitchen"
//   cta        CTA                   text    "Grow on YouTube"
//   ink        Text colour           color   "#ffffff"
//   bg         Background            color   "#0a0a0e"
//   glow       Glow                  color   "rgba(255,255,255,0.28)"
//   exitFrame  Exit starts at frame  number  92
//
// TIMING IS THE POINT. Entrance completes by frame 34 and the card holds until
// frame 92 — about 1.9 seconds of fully legible CTA. An earlier version spread
// its entrance to frame 58 of a 75-frame card and exited at 65, leaving the CTA
// readable for 0.7s. It rendered perfectly and still failed its job.
//
// Headline size: 128 suits ~3 words. Drop to ~118 for longer copy, raise to
// ~150 for a single short word. Anton at 128 wraps cleanly in the 860px stack.

const EndCardNeonRing = ({ item }) => {
  const frame = useCurrentFrame();
  const clamp = { extrapolateLeft: "clamp", extrapolateRight: "clamp" };
  const ease = Easing.out(Easing.cubic);

  const kickerText = item.props.kicker;
  const headlineText = item.props.headline;
  const subText = item.props.sub;
  const ctaText = item.props.cta;
  const inkColor = item.props.ink;
  const bgColor = item.props.bg;
  const glowColor = item.props.glow;
  const EXIT = item.props.exitFrame;

  // Ring leads, then text resolves top-down.
  const ringScale = interpolate(frame, [0, 26], [0.42, 1], { ...clamp, easing: ease });
  const ringOpacity = interpolate(frame, [2, 16, EXIT - 6, EXIT + 8], [0, 0.5, 0.5, 0], clamp);

  const kickerOpacity = interpolate(frame, [4, 15], [0, 1], clamp);
  const headOpacity = interpolate(frame, [8, 22], [0, 1], clamp);
  const headBlur = interpolate(frame, [8, 26], [18, 0], { ...clamp, easing: ease });
  const headDrop = interpolate(frame, [8, 26], [16, 0], { ...clamp, easing: ease });
  const ruleGrow = interpolate(frame, [16, 32], [0, 1], { ...clamp, easing: Easing.inOut(Easing.cubic) });
  const subOpacity = interpolate(frame, [20, 32], [0, 1], clamp);
  const ctaOpacity = interpolate(frame, [24, 34], [0, 1], clamp);
  const ctaGlow = interpolate(frame, [24, 40], [0, 1], clamp);
  const cardOpacity = interpolate(frame, [0, 6, EXIT, EXIT + 12], [0, 1, 1, 0], clamp);

  const rootStyle = {
    width: "100%",
    height: "100%",
    background: bgColor,
    opacity: cardOpacity,
    display: "flex",
    flexDirection: "column",
    alignItems: "center",
    justifyContent: "center",
    padding: "0 110px",
    position: "relative",
    overflow: "hidden",
  };

  // Ring sits off-centre and high so the stack below is not symmetrical.
  const ringStyle = {
    position: "absolute",
    top: 300,
    left: 130,
    width: 820,
    height: 820,
    borderRadius: "50%",
    border: "2px solid " + inkColor,
    opacity: ringOpacity,
    transform: "scale(" + ringScale + ")",
    boxShadow: "0 0 90px " + glowColor + ", inset 0 0 70px " + glowColor,
  };

  const stackStyle = {
    position: "relative",
    display: "flex",
    flexDirection: "column",
    alignItems: "flex-start",
    width: "100%",
    maxWidth: 860,
  };

  const kickerStyle = {
    fontFamily: "Inter",
    fontWeight: 600,
    fontSize: 30,
    letterSpacing: 8,
    textTransform: "uppercase",
    color: inkColor,
    opacity: kickerOpacity * 0.7,
    marginBottom: 26,
    whiteSpace: "normal",
    overflowWrap: "break-word",
  };

  const headStyle = {
    fontFamily: "Anton",
    fontSize: 128,
    lineHeight: 0.98,
    letterSpacing: 1,
    textTransform: "uppercase",
    color: inkColor,
    opacity: headOpacity,
    filter: "blur(" + headBlur + "px)",
    transform: "translateY(" + headDrop + "px)",
    textShadow: "0 0 46px " + glowColor,
    whiteSpace: "normal",
    overflowWrap: "break-word",
    margin: 0,
  };

  const ruleStyle = {
    height: 2,
    width: ruleGrow * 100 + "%",
    background: inkColor,
    opacity: 0.6,
    marginTop: 40,
    marginBottom: 34,
  };

  const subStyle = {
    fontFamily: "Inter",
    fontWeight: 500,
    fontSize: 40,
    lineHeight: 1.3,
    letterSpacing: 1.5,
    color: inkColor,
    opacity: subOpacity * 0.82,
    whiteSpace: "normal",
    overflowWrap: "break-word",
    margin: 0,
  };

  const ctaStyle = {
    fontFamily: "Montserrat",
    fontWeight: 700,
    fontSize: 42,
    lineHeight: 1.2,
    letterSpacing: 3,
    textTransform: "uppercase",
    color: inkColor,
    opacity: ctaOpacity,
    marginTop: 64,
    padding: "26px 44px",
    border: "2px solid " + inkColor,
    borderRadius: 4,
    boxShadow: "0 0 " + 34 * ctaGlow + "px " + glowColor,
    whiteSpace: "normal",
    overflowWrap: "break-word",
    alignSelf: "flex-start",
  };

  return (
    <div style={rootStyle}>
      <div style={ringStyle} />
      <div style={stackStyle}>
        <div style={kickerStyle}>{kickerText}</div>
        <div style={headStyle}>{headlineText}</div>
        <div style={ruleStyle} />
        <div style={subStyle}>{subText}</div>
        <div style={ctaStyle}>{ctaText}</div>
      </div>
    </div>
  );
};

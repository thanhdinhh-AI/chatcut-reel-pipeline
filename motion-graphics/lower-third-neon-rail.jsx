// Lower Third — Neon Rail
// Asset box: 900 x 210, 150 frames @30fps. Place at left 90, top 975 on a
// 1080x1920 canvas (clears a caption band at top 1210).
//
// Properties (key, label, type, defaultValue):
//   name        Name                 text    "Jordan Ellis"
//   role        Role                 text    "Head Chef, Northside Kitchen"
//   ink         Text colour          color   "#ffffff"
//   glow        Glow                 color   "rgba(255,255,255,0.45)"
//   nameSize    Name size            number  76
//   roleSize    Role size            number  25
//   holdFrames  Frames before exit   number  136
//
// Motion follows the "Black & White Neon" language: blur-to-clear reveals,
// short downward drops, line drawing, sequential fades. Glow is atmosphere,
// not decoration.

const LowerThirdNeonRail = ({ item }) => {
  const frame = useCurrentFrame();
  const clamp = { extrapolateLeft: "clamp", extrapolateRight: "clamp" };
  const ease = Easing.out(Easing.cubic);

  const nameText = item.props.name;
  const roleText = item.props.role;
  const inkColor = item.props.ink;
  const glowColor = item.props.glow;
  const nameSize = item.props.nameSize;
  const roleSize = item.props.roleSize;
  const holdFrames = item.props.holdFrames;

  // Rail draws downward first — it is the hierarchy leader.
  const railGrow = interpolate(frame, [0, 16], [0, 1], { ...clamp, easing: ease });
  const railGlow = interpolate(frame, [0, 10, 26], [0, 1, 0.55], clamp);

  // Name resolves blur-to-clear with a short drop.
  const nameOpacity = interpolate(frame, [5, 19], [0, 1], clamp);
  const nameBlur = interpolate(frame, [5, 24], [16, 0], { ...clamp, easing: ease });
  const nameDrop = interpolate(frame, [5, 24], [14, 0], { ...clamp, easing: ease });

  // Hairline rule draws left to right, then the role label fades in under it.
  const ruleGrow = interpolate(frame, [19, 38], [0, 1], { ...clamp, easing: Easing.inOut(Easing.cubic) });
  const roleOpacity = interpolate(frame, [30, 44], [0, 1], clamp);

  // Short exit fade so it never collides with a caption card.
  const exitOpacity = interpolate(frame, [holdFrames, holdFrames + 11], [1, 0], clamp);

  const rootStyle = {
    width: "100%",
    height: "100%",
    display: "flex",
    alignItems: "center",
    opacity: exitOpacity,
  };

  const railStyle = {
    width: 5,
    height: railGrow * 100 + "%",
    alignSelf: "flex-start",
    background: inkColor,
    boxShadow: "0 0 " + 18 * railGlow + "px " + glowColor + ", 0 0 " + 44 * railGlow + "px " + glowColor,
    borderRadius: 3,
    flexShrink: 0,
  };

  const stackStyle = {
    display: "flex",
    flexDirection: "column",
    justifyContent: "center",
    paddingLeft: 26,
    minWidth: 0,
    flex: 1,
  };

  const nameStyle = {
    fontFamily: "Anton",
    fontSize: nameSize,
    lineHeight: 1.02,
    color: inkColor,
    textTransform: "uppercase",
    letterSpacing: 1.5,
    opacity: nameOpacity,
    filter: "blur(" + nameBlur + "px)",
    transform: "translateY(" + nameDrop + "px)",
    textShadow: "0 0 26px " + glowColor,
    whiteSpace: "normal",
    overflowWrap: "break-word",
    margin: 0,
  };

  const ruleStyle = {
    height: 1,
    width: ruleGrow * 100 + "%",
    background: inkColor,
    opacity: 0.55,
    marginTop: 14,
    marginBottom: 12,
  };

  const roleStyle = {
    fontFamily: "Inter",
    fontWeight: 500,
    fontSize: roleSize,
    lineHeight: 1.25,
    letterSpacing: 3.4,
    textTransform: "uppercase",
    color: inkColor,
    opacity: roleOpacity * 0.78,
    whiteSpace: "normal",
    overflowWrap: "break-word",
    margin: 0,
  };

  return (
    <div style={rootStyle}>
      <div style={railStyle} />
      <div style={stackStyle}>
        <div style={nameStyle}>{nameText}</div>
        <div style={ruleStyle} />
        <div style={roleStyle}>{roleText}</div>
      </div>
    </div>
  );
};

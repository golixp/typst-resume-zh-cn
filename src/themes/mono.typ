#import "base.typ": defaults, heading-block, sans

#let _underlined(theme, title) = block(
  width: 100%, inset: (bottom: 0.45em), stroke: (bottom: 0.55pt + theme.rule),
  text(font: theme.display-font, size: 1.25em, weight: 800, fill: theme.accent, title),
)

#let mono = (
  ..defaults,
  accent: rgb("#171717"), secondary: rgb("#525252"),
  ink: rgb("#262626"), strong: rgb("#111111"),
  display-font: sans, spacing: 1em,
  section: (theme, title) => heading-block(theme, _underlined(theme, title)),
  divider: theme => line(length: 100%, stroke: 1.2pt + theme.accent),
)

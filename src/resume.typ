#import "theme.typ": document, presets
#import "components.typ" as components

/// 创建相互独立的简历样式。只需解构实际使用的函数。
#let resume(
  theme: "classic",
  accent: auto,
  secondary: auto,
  background: auto,
  font: auto,
  display-font: auto,
  size: 10.5pt,
  margin: (x: 1.7cm, top: 1.75cm, bottom: 1.4cm),
  leading: auto,
  spacing: auto,
  justify: false,
  icons: "builtin",
) = {
  assert(icons in ("builtin", "nerd", none), message: "icons 需要 \"builtin\"、\"nerd\" 或 none")
  assert(
    type(theme) == str and theme in presets,
    message: "未知主题 " + repr(theme) + "，可选 " + presets.keys().join("、"),
  )

  // 只指定 font 时，标题也沿用用户的字体栈。
  let overrides = (
    accent: accent,
    secondary: secondary,
    background: background,
    font: font,
    display-font: if display-font == auto { font } else { display-font },
    leading: leading,
    spacing: spacing,
  )
  let config = (
    ..presets.at(theme),
    ..overrides.filter(value => value != auto),
    name: theme,
    size: size,
    margin: margin,
    justify: justify,
    icons: icons,
  )
  config.rule = config.accent.lighten(68%)

  (
    doc: document.with(config),
    header: components.header.with(config),
    entry: components.entry.with(config),
    skills: components.skills.with(config),
  )
}

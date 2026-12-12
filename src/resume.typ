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

  // 先选主题，再应用单项覆盖。只指定 font 时，标题也沿用用户的字体栈。
  let config = (
    ..presets.at(theme),
    size: size,
    margin: margin,
    justify: justify,
    icons: icons,
  )
  if accent != auto { config.accent = accent }
  if secondary != auto { config.secondary = secondary }
  if background != auto { config.background = background }
  if leading != auto { config.leading = leading }
  if spacing != auto { config.spacing = spacing }
  if font != auto {
    config.font = font
    config.display-font = font
  }
  if display-font != auto { config.display-font = display-font }
  config.rule = config.accent.lighten(68%)

  (
    doc: document.with(config),
    header: components.header.with(config),
    entry: components.entry.with(config),
    skills: components.skills.with(config),
  )
}

// 所有路径共用 24 × 24 画布。github 使用分支图案，project 使用文件夹。
#let _builtin = (
  phone: "M4 3H8L10 8L7.5 10C9 13 11 15 14 16.5L16 14L21 16V20Q21 21 19 21C11 21 3 13 3 5Q3 3 4 3Z",
  email: "M4 5H20Q22 5 22 7V17Q22 19 20 19H4Q2 19 2 17V7Q2 5 4 5ZM3 6L12 13L21 6",
  location: "M12 22Q4 14 4 10A8 8 0 1 1 20 10Q20 14 12 22ZM9 10A3 3 0 1 0 15 10A3 3 0 1 0 9 10Z",
  link: "M8 11L5 14A4 4 0 0 0 11 20L14 17M10 7L13 4A4 4 0 0 1 19 10L16 13M9 15L15 9",
  website: "M2 12A10 10 0 1 0 22 12A10 10 0 1 0 2 12ZM2 12H22M12 2C6 7 6 17 12 22C18 17 18 7 12 2Z",
  github: "M6 8V16M6 16Q6 12 12 12T18 8M3 5A3 3 0 1 0 9 5A3 3 0 1 0 3 5ZM3 19A3 3 0 1 0 9 19A3 3 0 1 0 3 19ZM15 5A3 3 0 1 0 21 5A3 3 0 1 0 15 5Z",
  code: "M7 6L2 12L7 18M17 6L22 12L17 18M14 3L10 21",
  calendar: "M5 5H19Q21 5 21 7V19Q21 21 19 21H5Q3 21 3 19V7Q3 5 5 5ZM7.5 3V7M16.5 3V7M3 10H21M7 15H11",
  work: "M4 7H20Q22 7 22 9V18Q22 20 20 20H4Q2 20 2 18V9Q2 7 4 7ZM8 7V5Q8 3 10 3H14Q16 3 16 5V7M2 11Q12 15 22 11M12 13V15",
  graduation: "M1.5 9L12 4L22.5 9L12 14ZM5 11V17Q12 22 19 17V11M22.5 9V16",
  project: "M4 4H10L13 7H20Q22 7 22 9V18Q22 20 20 20H4Q2 20 2 18V6Q2 4 4 4ZM2 11H22",
  award: "M5 9A7 7 0 1 0 19 9A7 7 0 1 0 5 9ZM8 15L7 22L12 19L17 22L16 15M9 9L11 11L15 7",
)

// 仅在明确选择 Nerd Fonts 时使用原有扩展字符表。
#let _nerd = (
  phone: "\u{f095}", email: "\u{f0e0}", location: "\u{f041}", link: "\u{f0c1}",
  github: "\u{f09b}", gitlab: "\u{f296}", linkedin: "\u{f08c}", twitter: "\u{f099}",
  website: "\u{f0ac}", blog: "\u{ef36}", wechat: "\u{f1d7}", qq: "\u{f1d6}",
  zhihu: "\u{eeba}", weibo: "\u{f18a}", graduation: "\u{f19d}", education: "\u{f51c}",
  book: "\u{f02d}", school: "\u{ee12}", university: "\u{f19c}", work: "\u{f0b1}",
  building: "\u{f1ad}", briefcase: "\u{f0f2}", office: "\u{f0f7}", code: "\u{f121}",
  terminal: "\u{f120}", laptop: "\u{f109}", server: "\u{f233}", database: "\u{f1c0}",
  cloud: "\u{f0c2}", tools: "\u{f0ad}", wrench: "\u{f0ad}", gear: "\u{f013}",
  project: "\u{f126}", folder: "\u{f07b}", folder-open: "\u{f07c}", file: "\u{f15b}",
  files: "\u{f0c5}", user: "\u{f007}", star: "\u{f005}", heart: "\u{f004}",
  lightbulb: "\u{f0eb}", award: "\u{ee22}", certificate: "\u{f0a3}", trophy: "\u{f091}",
  rust: "\u{e7a8}", python: "\u{e73c}", java: "\u{e256}", go: "\u{e65e}",
  javascript: "\u{e74e}", typescript: "\u{e628}", html: "\u{e736}", css: "\u{e749}",
  react: "\u{e7ba}", vue: "\u{e6a0}", angular: "\u{e753}", docker: "\u{f308}",
  kubernetes: "\u{e81d}", git: "\u{f1d3}", linux: "\u{e712}", typst: "\u{f37f}",
  calendar: "\u{f073}", clock: "\u{f017}", check: "\u{f00c}", check-circle: "\u{f058}",
  info: "\u{f129}", warning: "\u{f071}", error: "\u{f057}", arrow-right: "\u{f061}",
  arrow-left: "\u{f060}", arrow-up: "\u{f062}", arrow-down: "\u{f063}", plus: "\u{f067}",
  minus: "\u{f068}", search: "\u{f002}", home: "\u{f015}", menu: "\u{f0c9}",
  close: "\u{f00d}",
)

#let render-icon(name, color: black, size: 1em, mode: "builtin") = {
  if mode == none { return }
  assert(mode in ("builtin", "nerd"), message: "图标模式应为 \"builtin\"、\"nerd\" 或 none")
  let icons = if mode == "builtin" { _builtin } else { _nerd }
  assert(name in icons, message: mode + " 模式中没有名为 " + repr(name) + " 的图标")

  // 让图标中心对齐正文中心，放大或缩小图标时保持居中。
  let baseline = size / 2 - 0.36em
  if mode == "nerd" {
    let glyph = text(font: "Symbols Nerd Font", fill: color, size: size * 0.85, icons.at(name))
    // 修正字体字形的垂直留白，保持与内置图标相同的行高。
    return box(
      width: size, height: size, baseline: baseline,
      align(center + horizon, move(dy: -0.2 * size, glyph)),
    )
  }

  let svg = (
    "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 24 24\">"
    + "<path fill=\"none\" stroke=\"" + color.to-hex() + "\" stroke-width=\"2\" "
    + "stroke-linecap=\"round\" stroke-linejoin=\"round\" d=\"" + icons.at(name) + "\"/></svg>"
  )
  box(baseline: baseline, image(bytes(svg), format: "svg", width: size, height: size, alt: ""))
}

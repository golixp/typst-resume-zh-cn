// README 画廊。每张封面展示简历上半页，链接保留完整的 A4 原图。
#let theme = sys.inputs.theme
#let featured = theme == "teal"
#let width = if featured { 800pt } else { 400pt }
#let height = if featured { 360pt } else { 300pt }
#let palettes = (
  teal:     ("墨青",     "Noto Serif CJK SC",     "faf9ed", "064743", "26867b"),
  ivory:    ("象牙白",   "Noto Serif CJK SC",     "483d30", "f4efe3", "dbcfb7"),
  clay:     ("陶土",     "LXGW WenKai",           "893d29", "fbe6d5", "e9b59b"),
  pine:     ("松绿",     "Glow Sans SC",          "165a39", "e0f3e6", "a9d5bc"),
  graphite: ("石墨",     "MiSans",                "313b51", "edf0f5", "becada"),
  print:    ("黑白打印", "Noto Serif CJK SC",     "262629", "f0efef", "c5c6c8"),
  bloom:    ("花信",     "LXGW 975 Yuan SC 400W", "1647a1", "e5efff", "acc8fd"),
)
#let (name, font, ink, start, end) = palettes.at(theme)
#set page(width: width, height: height, margin: 0pt,
  fill: gradient.linear(rgb(start), rgb(end), angle: 28deg))
#set text(lang: "zh", region: "CN", fill: rgb(ink), top-edge: "bounds", bottom-edge: "bounds")
#let at(x, y, body) = place(top + left, dx: x, dy: y, body)
#let caption(size) = text(font: font, size: size, weight: if theme == "clay" { 500 } else { 700 },
  tracking: 0.06em, name)
#let key(size, color) = text(font: "DejaVu Sans Mono", size: size, fill: color, theme)

// 墨青封面以递进的山形和等高线衬托默认主题。
#let landscape() = {
  at(0pt, 0pt, curve(fill: rgb("83d0b838"), stroke: none,
    curve.move((0pt, 218pt)), curve.cubic((109pt, 273pt), (199pt, 123pt), (361pt, 188pt)),
    curve.line((361pt, 360pt)), curve.line((0pt, 360pt)), curve.close()))
  at(0pt, 0pt, curve(fill: rgb("68c8ac4a"), stroke: none,
    curve.move((0pt, 298pt)), curve.cubic((95pt, 277pt), (133pt, 215pt), (265pt, 242pt)),
    curve.line((360pt, 236pt)), curve.line((360pt, 360pt)), curve.line((0pt, 360pt)), curve.close()))
  for i in range(34) {
    let d = i * 1pt
    at(0pt, 0pt, curve(stroke: 0.52pt + rgb("cbf5dd66"),
      curve.move((0pt, 239pt + d * 5.1)),
      curve.cubic((105pt, 218pt + d * 5.4), (202pt, 393pt - d * 1.5), (376pt, 185pt + d * 6.8))))
  }
}

#if featured {
  landscape()
  at(50pt, 62pt, line(length: 29pt, stroke: 1.25pt + rgb("b8e3cf")))
  at(90pt, 54pt, text(font: "Noto Sans CJK SC", size: 17pt, weight: 500,
    tracking: 0.16em, fill: rgb("d0eee0"), "默认主题"))
  at(47pt, 96pt, caption(66pt))
  at(52pt, 180pt, key(26pt, rgb("c4eadc")))
} else {
  at(32pt, 20pt, caption(27pt))
  place(top + right, dx: -34pt, dy: 26pt, key(20pt, rgb(ink)))
}

// 两层软阴影分别表现纸张附近的暗边和较远的投影。
#let sheet(x, y, w) = {
  for (blur, offset, tint) in ((27pt, 9pt, "141e2902"), (6pt, 3pt, "0e162301")) {
    for i in range(1, 17) {
      let r = blur * calc.pow(i / 16, 1.65)
      at(x + offset / 3 - r, y + offset - r, rect(
        width: w + 2 * r, height: height, radius: r, fill: rgb(tint), stroke: none))
    }
  }
  at(x, y, image(theme + ".webp", width: w, height: w * 297 / 210))
}
#if featured {
  sheet(280pt, 40pt, 476pt)
} else {
  sheet(33pt, 70pt, 334pt)
}

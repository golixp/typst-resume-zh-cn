#import "themes/classic.typ": classic
#import "themes/ivory.typ": ivory
#import "themes/clay.typ": clay
#import "themes/print.typ": print
#import "themes/sidebar.typ": sidebar
#import "themes/index.typ": index
#import "themes/bloom.typ": bloom

// 内置主题唯一的注册表。外部主题通过字典传入，无需在此注册。
#let presets = (
  classic: classic, ivory: ivory, clay: clay, print: print,
  sidebar: sidebar, index: index, bloom: bloom,
)
#let default-theme = "classic"

// 同一层只指定 font 时，标题也沿用这套字体。
#let _apply(base, settings) = {
  let result = base + settings
  if "font" in settings and "display-font" not in settings { result.display-font = settings.font }
  result
}

#let resolve(theme, options) = {
  assert(type(theme) in (str, dictionary), message: "theme 请传入主题名称或主题字典")
  let custom = if type(theme) == str { (base: theme) } else { theme }
  let key = custom.at("base", default: default-theme)
  assert(
    type(key) == str and key in presets,
    message: "未知主题 " + repr(key) + "，可选 " + presets.keys().join("、"),
  )

  // 保留基础主题的函数，方便自定义主题局部复用原组件。
  let preset = presets.at(key)
  let config = _apply(_apply(preset, custom), options.filter(value => value != auto))
  config.insert("base", preset)
  if config.rule == auto { config.rule = config.accent.lighten(68%) }
  assert(config.icons in ("builtin", "nerd", none), message: "icons 需要 \"builtin\"、\"nerd\" 或 none")
  for key in ("document", "layout", "header", "section", "entry", "skills") {
    assert(type(config.at(key)) == function, message: "主题字段 " + key + " 需要函数")
  }
  config
}

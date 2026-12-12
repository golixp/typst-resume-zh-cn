#import "base.typ": defaults, document, flow, heading-block, sans
#import "../shared/components.typ": contact, inline-items, portrait
#import "../shared/entries.typ": linked-title, stack

// 在 PDF 中直接指定黑版，避免经过 RGB 转换后使用四色叠印。
#let _black = cmyk(0%, 0%, 0%, 100%)

#let _document(theme, body) = {
  set page(footer: context {
    if counter(page).final().first() > 1 {
      align(center, text(
        font: theme.label-font, size: theme.size * 0.82, weight: 400,
        fill: theme.secondary, number-width: "tabular",
        counter(page).display("1 / 1", both: true),
      ))
    }
  })
  set text(weight: 500)
  set list(
    marker: box(baseline: -0.22em, square(size: 0.24em, fill: theme.accent)),
    body-indent: 0.62em, spacing: theme.leading,
  )
  document(theme, body)
}

// 短简介居中，超过一行的段落仍从左侧起排。
#let _layout(theme, data, render) = {
  let summary = if data.summary != none { align(center, block(align(start, data.summary))) }
  flow(theme, (..data, summary: summary), render)
}

#let _bar(theme, gap) = h(gap) + box(width: 0.6pt, height: 0.82em, fill: theme.rule) + h(gap)

// 页头优先保持单行，其次均分两行。单项过长时允许邮箱或网址在分隔符后折行。
#let _row(items, separator) = layout(region => {
  let row = items.join(separator)
  if measure(row).width <= region.width { return row }
  // 两行各两项时，共用一条分隔轴。
  if items.len() == 4 {
    let pairs = grid(
      columns: 3, row-gutter: 0.85em, align: (right + horizon, center + horizon, left + horizon),
      items.at(0), separator, items.at(1),
      items.at(2), separator, items.at(3),
    )
    if measure(pairs).width <= region.width { return pairs }
  }
  if items.len() > 2 {
    let rows = items.chunks(calc.ceil(items.len() / 2)).map(group => group.join(separator))
    if rows.all(row => measure(row).width <= region.width) { return rows.join(v(0.85em, weak: true)) }
  }
  items.map(item => {
    if measure(item).width <= region.width { return box(item) }
    show regex("[/@_-]"): it => it + "\u{200b}"
    block(width: 100%, item)
  }).join(h(1.25em, weak: true))
})

#let _identity(theme, person) = {
  let (name, role, details, contacts, ..) = person
  set align(center)
  set text(font: theme.label-font, weight: 400, fill: theme.secondary)
  text(font: theme.display-font, weight: 900, size: theme.name-size, fill: theme.strong, {
    show regex("\\p{Han}+"): set text(tracking: theme.name-tracking)
    name
  })
  if role != none {
    let job = text(size: 1.11em, tracking: theme.role-tracking, weight: "bold", fill: theme.accent, role)
    details = (job,) + details
  }
  if details.len() > 0 {
    v(theme.spacing * 1.14, weak: true)
    _row(details, (theme.separator)(theme))
  }
  if contacts.len() > 0 {
    v(theme.spacing * 0.86, weak: true)
    set text(size: 0.96em)
    _row(contacts.map(c => contact(theme, c)), _bar(theme, 1.25em))
  }
}

#let _header(theme, person) = {
  set par(justify: false)
  let info = _identity(theme, person)
  block(width: 100%, breakable: false, below: theme.spacing * 1.12, {
    if person.photo == none { info }
    else {
      let width = if person.photo-width == auto { theme.photo-width } else { person.photo-width }
      grid(columns: (1fr, width), column-gutter: theme.photo-gap, align: horizon, info, portrait(person.photo))
    }
    v(theme.spacing * (if person.photo == none { 1.22 } else { 0.92 }), weak: true)
    grid(columns: (1fr,), row-gutter: 0.24em,
      line(length: 100%, stroke: 1.5pt + theme.accent),
      line(length: 100%, stroke: 0.55pt + theme.rule),
    )
  })
}

#let _section(theme, title) = {
  let label = text(font: theme.display-font, size: 1.49em, weight: 900, fill: theme.accent, {
    show regex("\\p{Han}+"): set text(tracking: 0.115em)
    title
  })
  heading-block(theme, layout(region => {
    if measure(label).width + 7em.to-absolute() > region.width { return align(center, label) }
    let rule = line(length: 100%, stroke: 0.6pt + theme.rule)
    grid(columns: (1fr, auto, 1fr), column-gutter: 1.18em, align: center + horizon, rule, label, rule)
  }), above: 2.08, below: 1.36)
}

// 日期保留在右端。放不下时把职务和地点作为一组移到下一行，去掉竖线。
#let _title(theme, item, width) = {
  let name = linked-title(theme, item, 1.2em)
  let details = (item.subtitle, item.location).filter(value => value != none)
  let meta = if details.len() > 0 {
    text(size: 0.97em, fill: theme.secondary, details.join((theme.separator)(theme)))
  }
  let date = if item.period != none {
    text(size: 0.95em, number-width: "tabular", fill: theme.secondary, item.period)
  }
  let room = width
  if date != none { room -= measure(date).width + 1em.to-absolute() }
  let label = if meta == none { name } else { name + _bar(theme, 0.78em) + meta }
  let gap = theme.spacing * 0.76
  if meta != none and measure(label).width > room {
    name
    if measure(name).width <= room {
      if date != none { h(1fr); date }
      v(gap, weak: true)
      meta
      return
    }
    v(gap, weak: true)
    label = meta
  }
  label
  if date != none {
    if measure(label).width > room { v(gap, weak: true) }
    h(1fr)
    date
  }
}

// 纸面上仅展开能完整排下的简短网址，带参数的链接仍保留在 PDF 标题上。
#let _references(theme, item, width) = {
  set text(size: 0.91em, fill: theme.secondary)
  let tags = if item.tags.len() > 0 { inline-items(theme, item.tags) }
  let url = if type(item.link) == str { item.link.match(regex("^https?://([^?#@\\s]+)$")) }
  let address = if url != none {
    let short = url.captures.first()
    if measure(short).width <= width * 0.6 { link(item.link, short) }
  }
  if tags == none and address == none { return }
  v(theme.spacing * 0.86, weak: true)
  if tags == none { address }
  else if address == none { tags }
  else if measure(tags).width + measure(address).width + 1.2em.to-absolute() <= width {
    grid(columns: (1fr, auto), tags, address)
  } else {
    tags
    v(theme.spacing * 0.68, weak: true)
    address
  }
}

#let _entry(theme, item) = {
  let label = layout(region => {
    set par(justify: false)
    set text(font: theme.label-font, weight: 400)
    _title(theme, item, region.width)
    _references(theme, item, region.width)
  })
  block(above: theme.spacing * 1.6, below: theme.spacing, stack(label, item.body, theme.spacing * 0.88))
}

#let _skills(theme, group) = {
  set par(justify: false)
  let width = if group.width == auto { theme.side-width } else { group.width }
  let values = if type(group.items) == array { inline-items(theme, group.items) } else { group.items }
  block(spacing: theme.spacing, grid(
    columns: (width, 1fr), column-gutter: 1.4em,
    text(font: theme.label-font, weight: "bold", fill: theme.strong, group.category), values,
  ))
}

#let print = (
  ..defaults,
  accent: _black, secondary: _black, ink: _black, strong: _black, rule: _black, icons: none,
  font: "Noto Serif CJK SC", label-font: sans, size: 11pt, leading: 0.94em, spacing: 1.08em,
  margin: (x: 1.8cm, top: 2cm, bottom: 1.5cm),
  name-size: 3.18em, name-tracking: 0.2em, role-tracking: 0.065em, side-width: 6.4em,
  separator: theme => h(0.65em) + [·] + h(0.65em),
  document: _document, layout: _layout, header: _header, section: _section, entry: _entry, skills: _skills,
)

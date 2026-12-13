#import "base.typ": defaults, document, heading-block, sans
#import "../shared/components.typ": balanced-row, contact, inline-items, portrait, wrap-words
#import "../shared/entries.typ": linked-title, stack

#let _document(theme, body) = {
  set list(
    marker: box(baseline: -0.25em, circle(radius: 0.115em, fill: theme.secondary)),
    body-indent: 0.61em, spacing: theme.leading * 1.06,
  )
  show strong: set text(fill: theme.strong)
  document(theme, body)
}

// 姓名与补充信息优先靠左并排。空间不足时，先移下整组联系方式。
#let _identity(theme, person) = layout(region => {
  let (name, details, contacts, ..) = person
  let display = text(font: theme.display-font, size: theme.name-size, weight: 700, fill: theme.strong, name)
  let info = if details.len() > 0 {
    set text(size: 0.86em, fill: theme.secondary)
    balanced-row(details, h(0.25em) + [·] + h(0.25em), first-align: left)
  }
  let identity = display
  if info != none {
    let gap = 0.9em
    if measure(display).width + gap.to-absolute() + measure(info).width <= region.width {
      identity = grid(columns: (auto, auto), column-gutter: gap, align: horizon, display, info)
    } else {
      identity = stack(display, info, theme.spacing * 0.88)
    }
  }
  if contacts.len() == 0 { return wrap-words(region.width, identity) }
  let links = {
    set text(size: 0.86em)
    let items = contacts.map(item => {
      let url = if type(item) == dictionary { item.at("link", default: none) }
      if type(url) == str and url.starts-with("http") { return contact(theme, item) }
      show link: set text(fill: theme.ink)
      contact((..theme, accent: theme.secondary), item)
    })
    balanced-row(items, h(theme.contact-columns), first-align: left)
  }
  if measure(identity).width + 1em.to-absolute() + measure(links).width <= region.width {
    grid(columns: (1fr, auto), column-gutter: 1em, align: left + horizon, identity, links)
  } else {
    wrap-words(region.width, stack(identity, links, theme.spacing * 0.92))
  }
})

// 只拆分纯文本中的短首句。富文本、长简介和手动换行均保留原来的结构。
#let _summary(theme, summary, compact) = layout(region => {
  set par(leading: 0.72em)
  let plain = if type(summary) == str { summary }
    else if summary.func() == text and summary.fields().keys() == ("text",) { summary.text }
  let body = text.with(size: 1.17em, fill: theme.ink)
  if plain == none or plain.contains("\n") { return wrap-words(region.width, body(summary)) }
  let first = plain.match(regex("^[^。！？]+[。！？]"))
  let lead = if first == none { plain } else { first.text }
  let title = text(font: theme.display-font, size: if compact { 2.03em } else { 2.52em },
    weight: 700, fill: theme.secondary, lead)
  if measure(title).width > region.width { return wrap-words(region.width, body(summary)) }
  title
  let rest = plain.slice(lead.len()).trim()
  if rest != "" {
    v(theme.spacing * (if compact { 1.02 } else { 1.42 }), weak: true)
    wrap-words(region.width, body(rest))
  }
})

// 成果由作者选填。根据内容宽度决定每行列数，每项的数值与说明保持在一起。
#let _highlights(theme, items) = block(
  width: 100%, above: theme.spacing * 1.17, fill: theme.surface, radius: 1.05em,
  inset: (x: 1em, y: 0.88em),
  layout(region => {
    set align(center)
    set par(leading: 0.65em)
    let cells = items.map(item => {
      let label = item.at("label", default: none)
      block(breakable: false, {
        text(size: 1.82em, weight: 700, fill: theme.strong, [#item.value])
        if label not in (none, "", []) {
          v(0.78em, weak: true)
          text(size: 0.92em, fill: theme.secondary, label)
        }
      })
    })
    let gap = 1em.to-absolute()
    let widest = calc.max(10em.to-absolute(), ..cells.map(cell => measure(cell).width))
    let cols = calc.clamp(calc.floor((region.width + gap) / (widest + gap)), 1, 3)
    let rows = calc.ceil(cells.len() / cols)
    for row in cells.chunks(calc.ceil(cells.len() / rows)) {
      let width = (region.width + gap) / row.len() - gap
      grid(columns: (1fr,) * row.len(), column-gutter: gap, align: center + horizon,
        ..row.map(cell => wrap-words(width, cell)))
    }
  }),
)

#let _intro(theme, person, summary, compact) = {
  let has-role = person.role not in (none, "", [])
  let has-intro = summary not in (none, "", [])
  let identity = _identity(theme, person)
  if not has-role and not has-intro { return identity }
  if person.photo == none {
    block(width: 100%, stroke: (bottom: 0.55pt + theme.rule), inset: (bottom: 1.04em), identity)
  } else { identity }
  v(theme.spacing * (if compact { 1.36 } else { 2.15 }), weak: true)
  if has-role {
    layout(region => {
      let display = text.with(font: theme.display-font, weight: 700, fill: theme.strong)
      let job = display(size: if compact { 2.2em } else { 2.68em }, person.role)
      if measure(job).width <= region.width { job }
      else { wrap-words(region.width, display(size: 1.78em, person.role)) }
    })
    if has-intro { v(theme.spacing * (if compact { 0.95 } else { 1.32 }), weak: true) }
  }
  if has-intro { _summary(theme, summary, compact) }
}

#let _header(theme, person, summary: none) = {
  set par(justify: false)
  let highlights = person.at("highlights", default: ())
  let compact = highlights.len() > 0 or person.photo != none
  let info = _intro(theme, person, summary, compact)
  if person.photo == none {
    info
  } else {
    let width = if person.photo-width == auto { theme.photo-width } else { person.photo-width }
    layout(region => {
      let photo-width = measure(box(width: width), width: region.width).width
      if region.width < photo-width + (theme.photo-gap + 20em).to-absolute() {
        block(width: width, below: theme.spacing, portrait(person.photo))
        info
      } else {
        grid(columns: (1fr, width), column-gutter: theme.photo-gap, align: left + horizon,
          info, portrait(person.photo))
      }
    })
  }
  if highlights.len() > 0 { (theme.highlights)(theme, highlights) }
}

#let _layout(theme, data, render) = {
  if data.profile != none and theme.header == _header {
    _header(theme, data.profile, summary: data.summary)
  } else {
    (render.profile)(data.profile)
    data.summary
  }
  for group in data.sections {
    heading(level: 1, group.title)
    let previous = false
    for item in group.items {
      let entry = type(item) == dictionary and "title" in item
      if previous and entry {
        block(width: 100%, height: 0.5pt, fill: theme.rule, sticky: true, spacing: theme.spacing * 1.38)
      }
      (render.item)(item)
      parbreak()
      previous = entry
    }
  }
}

#let _section(theme, title) = {
  let label = text(font: theme.display-font, size: 1.64em, weight: 700, fill: theme.strong, title)
  heading-block(theme, block(
    width: 100%, inset: (top: 1.34em), stroke: (top: 0.7pt + theme.rule), label,
  ), above: 1.9, below: 1.52)
}

#let _entry(theme, item) = block(above: theme.spacing * 1.34, below: theme.spacing * 1.34, layout(region => {
  let title = linked-title(theme, item, 1.12em)
  let date = if item.period != none {
    text(size: 0.94em, number-width: "tabular", fill: theme.secondary, item.period)
  }
  let details = (item.subtitle, item.location).filter(value => value != none)
  let meta = if details.len() > 0 { text(size: 0.97em, details.join((theme.separator)(theme))) }
  let tags = if item.tags.len() > 0 {
    text(size: 0.92em, fill: theme.secondary, balanced-row(item.tags, (theme.separator)(theme), first-align: left))
  }
  let width = measure(box(width: theme.side-width), width: region.width).width
  let label = {
    set par(justify: false, leading: 0.72em)
    (title, meta, date, tags).filter(part => part != none).join(v(theme.spacing * 0.92, weak: true))
  }
  // 窄页、长标题和无正文条目改为通栏，正文仍可自由跨页。
  if item.body == none or measure(title).width > width or region.width - width < 25em.to-absolute() {
    let line = {
      title
      if date != none {
        if measure(title).width + 1em.to-absolute() + measure(date).width <= region.width { h(1fr) }
        else { v(theme.spacing * 0.8, weak: true) }
        date
      }
      for value in (meta, tags) {
        if value != none { v(theme.spacing * 0.8, weak: true); value }
      }
    }
    return stack(wrap-words(region.width, line), item.body, theme.spacing)
  }
  grid(columns: (theme.side-width, 1fr), column-gutter: theme.gutter,
    block(breakable: false, wrap-words(width, label)), grid.cell(inset: (top: 0.12em), item.body))
}))

#let _skills(theme, group) = {
  let label = text(fill: theme.strong, weight: 500, group.category)
  let values = if type(group.items) == array { inline-items(theme, group.items) } else { group.items }
  let width = if group.width == auto { theme.side-width } else { group.width }
  block(spacing: theme.spacing * 1.14, layout(region => {
    if group.width == auto and region.width < 25em.to-absolute() {
      stack(label, values, theme.spacing * 0.8)
    } else {
      grid(columns: (width, 1fr), column-gutter: theme.gutter, label, values)
    }
  }))
}

#let focus = (
  ..defaults,
  accent: rgb("#0066cc"), strong: rgb("#1d1d1f"), ink: rgb("#323235"),
  secondary: rgb("#626266"), rule: rgb("#d2d2d7"), surface: rgb("#f5f5f7"),
  display-font: sans, leading: 0.90em, spacing: 0.96em,
  margin: (x: 1.57cm, top: 1.7cm, bottom: 1.32cm),
  name-size: 1.98em, contact-columns: 0.92em, side-width: 24.1%, gutter: 1.35em,
  separator: theme => h(0.52em) + text(fill: theme.secondary, [·]) + h(0.52em),
  decorate-icon: (theme, icon) => { icon; h(0.24em) },
  document: _document, layout: _layout, header: _header, highlights: _highlights,
  section: _section, entry: _entry, skills: _skills,
)

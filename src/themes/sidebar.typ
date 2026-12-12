#import "base.typ": defaults, flow, heading-block, sans
#import "../shared/components.typ": contact, portrait, inline-items
#import "../shared/entries.typ": stack, linked-title

// 分栏只依赖章节 id。留在同一栏内的章节仍按原顺序显示。
#let _layout(theme, data, render) = {
  let side = data.sections.filter(s => s.id in theme.sidebar-sections)
  let main = data.sections.filter(s => s.id not in theme.sidebar-sections)
  if (data.profile == none and side.len() == 0) or (data.summary == none and main.len() == 0) {
    return flow(theme, data, render)
  }
  grid(
    columns: (theme.sidebar-width, 1fr), column-gutter: 2.1em,
    grid.cell(
      inset: (x: 1.45em, y: 1.85em), fill: theme.accent.lighten(93%),
      stroke: (top: 3pt + theme.accent), breakable: true,
      {
        (render.profile)(data.profile)
        for section in side { (render.section)(section) }
      },
    ),
    grid.cell(breakable: true, inset: (y: 1.85em), stroke: (top: 0.9pt + theme.rule), {
      data.summary
      for section in main { (render.section)(section) }
    }),
  )
}

#let _header(theme, person) = {
  set par(justify: false)
  show link: set text(fill: theme.ink)
  if person.photo != none {
    let width = if person.photo-width == auto { theme.photo-width } else { person.photo-width }
    block(width: width, below: 1.2em, portrait(person.photo))
  }
  text(font: theme.display-font, size: theme.name-size, weight: 800, tracking: 0.1em, fill: theme.strong, person.name)
  if person.role != none {
    v(1.35em, weak: true)
    text(size: 1.08em, weight: "bold", fill: theme.accent, person.role)
  }
  if person.details.len() > 0 {
    v(1em, weak: true)
    text(size: 0.91em, fill: theme.secondary, inline-items(theme, person.details))
  }
  if person.contacts.len() > 0 {
    v(1.35em, weak: true)
    line(length: 100%, stroke: 0.6pt + theme.rule)
    v(1.35em, weak: true)
    set text(size: 0.92em)
    for item in person.contacts { block(spacing: 1.1em, contact(theme, item)) }
  }
}

#let _section(theme, title) = heading-block(theme, grid(
  columns: (auto, 1fr), column-gutter: 0.85em, align: left + horizon,
  text(font: theme.display-font, fill: theme.accent, size: 1.35em, weight: 800, tracking: 0.06em, title),
  line(length: 100%, stroke: 0.6pt + theme.rule),
), above: 2.1, below: 1.4)

#let _entry(theme, item) = {
  let label = {
    set par(justify: false)
    let name = linked-title(theme, item, 1.14em)
    if item.period == none {
      name
    } else {
      grid(
        columns: (1fr, auto), column-gutter: 0.65em, align: horizon,
        name, text(size: 0.9em, fill: theme.accent, weight: "medium", number-width: "tabular", item.period),
      )
    }
    let details = (item.subtitle, item.location).filter(value => value != none) + item.tags
    if details.len() > 0 {
      v(theme.spacing * 0.82, weak: true)
      text(size: 0.94em, fill: theme.secondary, details.join(h(0.4em) + [·] + h(0.4em)))
    }
  }
  block(above: theme.spacing * 1.75, below: theme.spacing, stack(label, item.body, theme.spacing * 1.05))
}

#let _skills(theme, group) = {
  set par(justify: false, leading: theme.leading * 0.9)
  let values = if type(group.items) == array { inline-items(theme, group.items) } else { group.items }
  block(above: theme.spacing * 1.6, {
    block(sticky: true, below: 1.05em, text(fill: theme.strong, weight: "bold", group.category))
    text(size: 0.95em, values)
  })
}

#let sidebar = (
  ..defaults,
  accent: rgb("#34568c"), secondary: rgb("#50617b"),
  ink: rgb("#283646"), strong: rgb("#192c48"),
  display-font: sans, margin: (x: 1.45cm, y: 1.6cm), leading: 0.93em, spacing: 1.15em, justify: true,
  sidebar-width: 32%, sidebar-sections: ("skills",),
  layout: _layout, header: _header, section: _section, entry: _entry, skills: _skills,
)

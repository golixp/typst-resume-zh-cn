#import "../lib.typ": resume

// 有外链的标题沿用正文标题色，只有箭头使用强调色。
#show regex("↗"): it => context [#metadata(text.fill)<arrow>#it]

#let check-font(family, stretch: 100%) = context {
  assert.eq(text.font.first(), family)
  assert.eq(text.stretch, stretch)
}

// 标题可翻译或重名，分栏只取决于 id。未指定的章节留在主栏。
#let data = (
  profile: (
    name: [#check-font("glow sans sc", stretch: 75%)#box[Alex]<name>],
    role: [#check-font("glow sans sc", stretch: 75%)Engineer], contacts: ("alex@example.org",),
  ),
  summary: [#check-font("sarasa ui sc")#box[About]<summary>],
  sections: (
    (id: "skills", title: [Skills], items: ((category: [#box[Tools]<tools>], items: ("Git",)),)),
    (id: "languages", title: [Skills], items: ((category: [#box[Languages]<languages>], items: [English]),)),
    (id: "work", title: [#check-font("glow sans sc", stretch: 75%)Experience], items: ((
      title: [#context assert.eq(text.fill, rgb("#18212a"))#box[Team]<job>],
      subtitle: "Engineer", location: [Shanghai], period: [#check-font("sarasa mono sc")#box[2025]<period>],
      link: "https://example.org", tags: ("Go", "Rust"),
      body: {
        for i in range(90) {
          [Paragraph #i]
          parbreak()
        }
        [#box[Last]<last>]
      },
    ),)),
  ),
)
#resume(theme: (base: "sidebar", sidebar-sections: ("languages",)), data: data)
#context {
  let pos = label => locate(label).position()
  assert(pos(<name>).x < pos(<summary>).x)
  assert.eq(pos(<languages>).x, pos(<name>).x)
  assert.eq(pos(<tools>).x, pos(<summary>).x)
  assert.eq(pos(<job>).x, pos(<summary>).x)
  assert(pos(<period>).x > pos(<job>).x)
  assert(pos(<last>).page >= 3)
  assert.eq(pos(<last>).x, pos(<job>).x)
  assert.eq(query(heading.where(level: 1).before(here())).len(), 3)
  assert.eq(query(link).map(it => it.dest), ("https://example.org",))
  assert.eq(query(<arrow>).map(it => it.value), (rgb("#13743b"),))
  for label in (<name>, <summary>, <languages>, <tools>, <job>, <period>, <last>) {
    assert.eq(query(label).len(), 1)
  }
}

// 技能与经历标签共用强调色。标签按整项折行，放不下的日期独占下一行。
#let accent = rgb("#4057ab")
#let theme = (
  base: "sidebar", sidebar-width: 13em, accent: accent,
  avatar: (t, name) => [#box((t.base.avatar)(t, name))<mark>],
)
#resume(theme: theme, data: (
  profile: (name: [#box[林青]<short>], contacts: (
    (icon: "email", content: "alexandra.cunningham@example.org"),
  )),
  summary: [#box[信息设计师]<intro>],
  sections: (
    (id: "work", title: [作品], items: ((
      title: [#box(width: 8cm)[导览系统]<project>], period: [#box(width: 5cm)[2024–2026]<date>],
      subtitle: [#box[设计师]<role>], tags: ([#context assert.eq(text.fill, accent)#box[SVG]<tag>],),
    ),)),
    (id: "skills", title: [工具], items: (
      (category: [#box[设计]<group>], items: (
        [#context assert.eq(text.fill, accent)#box(width: 7em)[Figma]<first>],
        [#box(width: 7em)[Illustrator]<second>],
      )),
      (category: [研究], items: [#box[访谈]<start>，分析用户需求和使用场景，确定#box[改进方向。]<end>]),
    )),
  ),
))
#context {
  let pos = label => locate(label).position()
  assert(pos(<short>).x < pos(<mark>).x and pos(<mark>).x < pos(<intro>).x)
  assert.eq(pos(<short>).x, pos(<group>).x)
  assert(pos(<group>).y < pos(<first>).y and pos(<first>).y < pos(<second>).y)
  assert.eq(pos(<first>).x, pos(<second>).x)
  assert(pos(<start>).y < pos(<end>).y)
  assert.eq(pos(<date>).x, pos(<project>).x)
  assert(pos(<project>).y < pos(<date>).y and pos(<date>).y < pos(<role>).y)
  assert(pos(<tag>).x > pos(<role>).x)
}

// 窄页按输入顺序单栏排列，显式指定技能列宽仍然生效。
#resume(theme: theme, display-font: "Noto Sans CJK SC", margin: (x: 5cm, y: 1cm), icons: none, data: (
  profile: (name: [#context assert.eq(text.stretch, 100%)#box[林青]<narrow-name>]),
  summary: [#box[简介]<narrow-summary>],
  sections: (
    (id: "projects", title: [#context assert.eq(text.stretch, 100%)项目], items: ((title: [#box[地图]<map>],),)),
    (id: "skills", title: [技能], items: (
      (category: [#box[绘图]<drawing>], items: [#box[GIS]<gis>], width: 2cm),
    )),
  ),
))
#context {
  let pos = label => locate(label).position()
  assert.eq(pos(<narrow-name>).x, pos(<narrow-summary>).x)
  assert.eq(pos(<map>).x, pos(<drawing>).x)
  assert(pos(<map>).y < pos(<drawing>).y)
  assert(pos(<gis>).x >= pos(<drawing>).x + 2cm)
}

// 照片替换图案。侧栏内容比主栏长时也能连续跨页。
#resume(theme: theme, data: (
  profile: (name: [#box[林青]<photo-name>], photo: [#rect(width: 100%, height: 3.5cm)<photo>]),
  summary: [#box[简介]<main>],
  sections: ((id: "skills", title: [技能], items: ((
    category: [工具], items: {
      for i in range(55) { [Tool #i]; parbreak() }
      [#box[End]<side-end>]
    },
  ),)),),
))
#context {
  let pos = label => locate(label).position()
  assert.eq(query(<mark>).len(), 1)
  assert.eq(query(<photo>).len(), 1)
  assert(pos(<photo>).y < pos(<photo-name>).y)
  assert(pos(<side-end>).page > pos(<main>).page)
  assert.eq(pos(<side-end>).x, pos(<photo-name>).x)
}

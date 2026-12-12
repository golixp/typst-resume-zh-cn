#import "../lib.typ": resume

// 标题可翻译或重名，分栏只取决于 id。未指定的章节留在主栏。
#let data = (
  profile: (name: [#box[Alex]<name>], contacts: ("alex@example.org",)),
  summary: [#box[About]<summary>],
  sections: (
    (id: "skills", title: [Skills], items: ((category: [#box[Tools]<tools>], items: ("Git",)),)),
    (id: "languages", title: [Skills], items: ((category: [#box[Languages]<languages>], items: [English]),)),
    (id: "work", title: [Experience], items: ((
      title: [#box[Team]<job>], subtitle: "Engineer", location: [Shanghai], period: [#box[2025]<period>],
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
  assert.eq(query(heading.where(level: 1)).len(), 3)
  assert.eq(query(link).map(it => it.dest), ("https://example.org",))
  for label in (<name>, <summary>, <languages>, <tools>, <job>, <period>, <last>) {
    assert.eq(query(label).len(), 1)
  }
}

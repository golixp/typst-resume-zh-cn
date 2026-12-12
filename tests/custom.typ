// 仅从公开入口导入。两个入口应传入相同的原始记录。
#import "../lib.typ": resume

#let job = (
  title: [公司], subtitle: "工程师", location: [北京], period: "2023–2026",
  tags: ("Rust", [Go]), link: "https://example.org", body: [开发 *编译器*。],
)
#let custom = (
  base: "print", accent: navy, rule: auto, icons: none, size: 11pt,
  font: "Libertinus Serif", margin: 1.4cm, note: [自定义字段],
  document: (theme, body) => {
    assert.eq(theme.base.accent, cmyk(0%, 0%, 0%, 100%))
    assert.eq(theme.rule, red.lighten(68%))
    (theme.base.document)(theme, body)
  },
  layout: (theme, data, render) => {
    assert.eq(data.sections.first().items.first(), job)
    (render.profile)(data.profile)
    data.summary
    for section in data.sections.rev() { (render.section)(section) }
  },
  header: (theme, person) => {
    assert.eq(person.details, ("北京",))
    assert.eq(person.contacts, ((icon: "phone", content: "123"),))
    assert.eq(person.photo, none)
    (theme.base.header)(theme, person)
  },
  section: (theme, title) => {
    assert.eq(title.level, 1)
    block(above: 1em, text(fill: theme.accent, title))
  },
  entry: (theme, item) => {
    assert.eq(item, job)
    // 自定义排版把职位放在公司名之前。
    block(item.subtitle)
    block(link(item.link, item.title))
    item.body
  },
  skills: (theme, group) => {
    assert.eq(group.items, ("Typst", "Git"))
    assert.eq(group.width, auto)
    [#box(group.category)<category> #group.items.join(", ")]
  },
)

#let data = (
  profile: (
    name: [#context assert.eq(text.font, "libertinus serif")Alex],
    details: ("北京",), contacts: ((icon: "phone", content: "123"),),
  ),
  summary: [
    #context {
      assert.eq(page.margin, 1.4cm)
      assert.eq(text.size, 11pt)
    }
    #box[简介]<summary>
  ],
  sections: (
    (id: "work", title: [工作], items: (job,)),
    (id: "tools", title: [工具], items: (
      (category: [工具], items: ("Typst", "Git")),
      (category: [空], items: ()),
      [#box[补充]<note>],
    )),
  ),
)
#resume(theme: custom, data: data, accent: red)
#context {
  let headings = query(heading.where(level: 1))
  assert.eq(headings.map(h => h.body), ([工具], [工作]))
  assert(locate(<summary>).position().y < locate(<category>).position().y)
  assert(locate(<category>).position().y < locate(<note>).position().y)
  assert.eq(query(image).len(), 0)
}

// 单独调用组件依旧可以传字典主题，且不会影响上面的颜色和字号。
#let (entry, ..) = resume(theme: custom)
#entry(..job)
#context assert.eq(query(link).map(it => it.dest), (job.link, job.link))

#import "../lib.typ": resume

#let theme = sys.inputs.at("theme", default: "classic")
#let (doc, entry, ..) = resume(theme: theme, margin: 1cm)
#show: doc
#set page(width: 12cm, height: 8cm)

// 单条经历必须能跨页。样例中唯一的竖线来自时间轴。
#entry(title: [#box[Long entry]<title>], period: [#box[2021–2026]<date>], body: {
  for i in range(24) {
    [Paragraph #i]
    parbreak()
  }
})
#context {
  assert(counter(page).final().first() >= 3)
  let date = locate(<date>).position()
  let title = locate(<title>).position()
  assert.eq(date.page, title.page)
  if theme == "classic" { assert(date.x < title.x) }
  if theme in ("ivory", "mono", "sidebar") { assert(date.x > title.x) }
}

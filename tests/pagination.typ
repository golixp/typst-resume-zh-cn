#import "../lib.typ": resume

#let theme = sys.inputs.at("theme", default: "classic")
#let (doc, entry, ..) = resume(theme: theme, margin: 1cm)
#show: doc
#set page(width: 12cm, height: 8cm)
#show regex("[0-9]+ / [0-9]+"): it => [#metadata(it.text)<folio>#it]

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
  if theme in ("ivory", "clay", "print", "sidebar", "bloom") { assert(date.x > title.x) }
  if theme == "index" {
    assert.eq(date.x, title.x)
    assert(date.y > title.y)
  }
  if theme in ("print", "index") {
    let pages = counter(page).final().first()
    let numbers = range(1, pages + 1).map(n => str(n) + " / " + str(pages))
    assert.eq(query(<folio>).map(it => it.value), numbers)
  }
}

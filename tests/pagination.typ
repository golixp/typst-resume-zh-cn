#import "../lib.typ": resume, timeline, compact

#let layout = if sys.inputs.at("layout") == "timeline" { timeline.with(width: 3cm) } else { compact }
#let (doc, entry, ..) = resume(layout: layout, margin: 1cm)
#show: doc
#set page(width: 12cm, height: 8cm)

// 单条经历必须能跨页。样例中唯一的竖线来自时间轴。
#entry(title: [Long entry], period: [2021–2026], body: {
  for i in range(24) {
    [Paragraph #i]
    parbreak()
  }
})
#context assert(counter(page).final().first() >= 3)

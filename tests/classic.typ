#import "../lib.typ": resume

#let accent = rgb("#36507a")
#let (doc, header, entry, skills) = resume(accent: accent, icons: none)
#show: doc

#header("林青", contacts: ((icon: "email", content: "lin@example.org"),))

= 工作与项目经历

#entry(
  title: [#box[调度平台]<title>],
  period: [#box[2024.05]<date>],
  tags: ([#box[Go]<short>],),
  body: [开发 *#context assert.eq(text.fill, accent)任务队列*。],
)

// 用确定的宽度触发折行，避免测试依赖本机安装的字体。
#entry(
  title: [#box(width: 8cm)[城市公共服务平台]<project>],
  subtitle: [#box(width: 6cm)[交互设计负责人]<role>],
  location: [#box[上海]<city>],
  period: [2023.06],
  tags: ([#box(width: 4cm)[交互原型设计]<wide>], "Figma"),
  body: [负责交互设计。],
)
#entry(title: [#box[独立作品]<full>], tags: ([#box[SVG]<single>],))

= 专业技能

#skills([开发工具], ([#box(width: 9cm)[Git]<skill>], [#box(width: 6cm)[Docker]<wrapped>]))
#skills([数据库])[#box[分析执行计划]<description>，优化慢查询。]
#skills([运维])[
  - #box[监控服务延迟]<bullet>
]

#context {
  let pos = label => locate(label).position()
  let main = pos(<title>).x
  assert(pos(<date>).x < main and pos(<short>).x < main)
  assert(pos(<short>).y > pos(<date>).y)
  assert(pos(<wide>).x >= main and pos(<wide>).y > pos(<role>).y)
  assert(pos(<role>).y > pos(<project>).y and pos(<role>).x == main)
  assert(pos(<city>).y < pos(<role>).y)
  assert(pos(<full>).x < main and pos(<single>).x < main)
  assert.eq(pos(<skill>).x, main)
  assert.eq(pos(<wrapped>).x, main)
  assert(pos(<wrapped>).y > pos(<skill>).y)
  assert.eq(pos(<description>).x, main)
  assert(pos(<bullet>).x > main)
  assert.eq(query(image).len(), 0)
}

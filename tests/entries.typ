#import "../lib.typ": resume

#let (doc, entry, ..) = resume(theme: sys.inputs.at("theme", default: "teal"))
#show: doc

= 教育经历

// 简短的补充信息可以直接写成一段话。
#entry(
  title: [某某大学],
  subtitle: [视觉传达设计 · 本科],
  period: [2022.09 – 2026.06],
  body: [主修信息设计、交互设计与字体设计。],
)

= 实习与项目经历

// 独立项目可以保留作品链接和日期，奖项随获奖作品一起写。
#entry(
  title: [城市记忆毕业设计展],
  subtitle: [交互设计负责人],
  period: [2026.03 – 2026.06],
  location: [上海],
  link: "https://example.org/exhibition",
  tags: ("Figma", "Illustrator"),
  body: [
    负责展厅触摸屏的交互设计，作品获校级优秀毕业设计奖。

    - 在地图上展示街区的历史照片，支持拖动分隔线对比同一街景的变化。
    - 根据试展反馈放大地图上的触控区域，减少相邻地点的误选。
  ],
)

// 两个项目共用同一段任职时间，在 body 内分组即可。
#entry(
  title: [某设计工作室],
  subtitle: [交互设计实习生],
  period: [2025.07 – 2025.10],
  location: [上海],
  body: [
    *展览预约小程序*
    - 合并场次选择和余票查询，将预约流程从 5 步缩短至 *3 步*。

    *场馆导览地图*
    - 跟随首次到访的观众记录易走错的路口，为这些路口补充地标和方向提示。
  ],
)

#context assert.eq(query(heading.where(level: 1)).map(h => h.body), ([教育经历], [实习与项目经历]))

#import "../lib.typ": resume, compact

#let (doc, header, entry, ..) = resume(layout: compact, icons: none)
#show: doc

#header("张三", role: [后端开发工程师], contacts: ("zhangsan@example.com", "北京"))

= 工作经历

#entry(
  title: [某科技公司],
  period: [2021.06 – 至今],
  body: [
    - 将订单接口响应时间从 200 ms 降至 *50 ms*。
  ],
)

#import "../lib.typ": resume
#import "../template/content.typ": data

// 从经历中选取希望读者先看到的成果。只填一项也可以，省略 highlights 会移除整组。
#let profile = (
  ..data.profile,
  highlights: (
    (value: [200 → 50 ms], label: [核心接口响应时间]),
    (value: [15 个], label: [可独立发布的服务]),
    (value: [10 万次/秒], label: [限时抢购时的请求量]),
  ),
)

#resume(theme: "focus", data: (..data, profile: profile))

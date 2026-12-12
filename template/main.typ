#import "../lib.typ": resume

// 修改默认主题，或在编译时传入 --input theme=clay。
#let (doc, header, entry, skills) = resume(
  theme: sys.inputs.at("theme", default: "classic"), // classic、clay、mono
)
#show: doc
#set document(title: "张三 · 后端开发工程师", author: "张三")

#header(
  "张三",
  role: [后端开发工程师],
  contacts: (
    (icon: "phone", content: "138-0000-0000", link: "tel:+8613800000000"),
    (icon: "email", content: "zhangsan@example.com", link: "mailto:zhangsan@example.com"),
    (icon: "location", content: [北京]),
    (icon: "github", content: "github.com/zhangsan", link: "https://github.com/zhangsan"),
  ),
  // photo: image("photo.jpg", width: 100%),
)

= 个人总结

专注交易系统和分布式任务调度。曾带领 5 人团队拆分订单服务，负责接口设计、数据迁移和上线监控。

= 工作经历

#entry(
  title: [某科技有限公司],
  subtitle: [高级后端工程师],
  location: [北京],
  period: [2021.06 – 至今],
  body: [
    - 负责日均百万级订单的交易系统，设计支付回调的幂等处理与异常补偿机制。
    - 将单体应用拆分为 15 个服务，按业务域分批迁移流量，支持各模块独立发布。
    - 优化 PostgreSQL 订单表索引，将核心接口响应时间从 200 ms 降至 *50 ms*。
  ],
)

// 同一份工作涉及多个项目时，在正文中用加粗的项目名分组。
#entry(
  title: [某互联网公司],
  subtitle: [后端开发工程师],
  location: [上海],
  period: [2019.07 – 2021.05],
  body: [
    *电商交易系统*
    - 用 Redis 预扣库存并将请求排队，支持限时抢购期间每秒 *10 万次* 请求。
    - 为支付超时、重复回调和订单取消等场景补充自动化测试。

    *实时数据分析平台*
    - 使用 Flink 清洗和聚合每日数 TB 的交易日志，按分钟更新业务指标。
    - 根据看板查询模式调整 ClickHouse 分区与排序键，减少历史数据扫描量。
  ],
)

= 项目经历

// 独立项目用 subtitle 说明个人角色，用 tags 列出技术栈。
#entry(
  title: [分布式任务调度平台],
  subtitle: [开源项目维护者],
  period: [2022.03 – 2022.08],
  link: "https://github.com/example/scheduler",
  tags: ("Go", "gRPC", "etcd"),
  body: [
    - 用 etcd 实现选主，在调度节点故障时将任务转移到新节点。
    - 设计 gRPC 接口，支持按依赖关系编排任务、失败重试和状态追踪。
  ],
)

= 专业技能

#skills([后端开发], ("Go", "Python", "Java", "Gin", "gRPC"))
#skills([数据处理], ("PostgreSQL", "Redis", "ClickHouse", "Kafka", "Flink"))
#skills([运维与监控], ("Docker", "Kubernetes", "Prometheus", "Grafana"))

= 教育经历

#entry(
  title: [某某大学],
  subtitle: [计算机科学与技术 · 本科],
  period: [2015.09 – 2019.06],
  body: [GPA 3.8/4.0，获校级一等奖学金、优秀毕业生称号。],
)

= 获奖荣誉

#entry(title: [技术创新奖], subtitle: [某科技有限公司], period: [2023.12])
#entry(title: [ACM 区域赛银牌], subtitle: [ACM-ICPC], period: [2018.05])

#import "../lib.typ": resume, timeline, compact

// 将默认值 "timeline" 改成 "compact"，或编译时传入 --input layout=compact。
#let layouts = (timeline: timeline, compact: compact)
#let (doc, header, entry, skills, ..) = resume(
  layout: layouts.at(sys.inputs.at("layout", default: "timeline")),
  accent: rgb("#15556b"),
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

专注交易系统和分布式任务调度，熟悉 Go、Python 与 Kubernetes。曾带领 5 人团队拆分订单服务，负责从接口设计、数据迁移到上线监控的全过程。

= 工作经历

#entry(
  title: [某科技有限公司],
  subtitle: [高级后端工程师],
  location: [北京],
  period: [2021.06 – 至今],
  tags: ("Go", "Python", "Kubernetes", "PostgreSQL"),
  body: [
    - 负责日均百万级订单的交易系统，设计支付回调的幂等处理与异常补偿机制。
    - 将单体应用拆分为 15 个服务，按业务域分批迁移流量，支持各模块独立发布。
    - 调整订单表索引和查询策略，将核心接口响应时间从 200 ms 降至 *50 ms*。
  ],
)

#entry(
  title: [某互联网公司],
  subtitle: [后端开发工程师],
  location: [上海],
  period: [2019.07 – 2021.05],
  tags: ("Java", "Spring Boot", "MySQL", "Redis"),
  body: [
    - 开发电商平台的订单和支付模块，补充订单状态流转的自动化测试。
    - 通过库存预扣和请求排队，支持限时抢购期间每秒 *10 万次* 请求。
  ],
)

= 项目经历

// 多条记录也可以放入数组，按投递岗位筛选、排序。
#let projects = (
  (
    title: [分布式任务调度平台],
    subtitle: [Go · gRPC · etcd],
    link: "https://github.com/example/scheduler",
    period: [2022.03 – 2022.08],
    body: [
      - 基于 etcd 选主，在调度节点故障时转移任务，避免重复执行。
      - 按依赖关系编排任务，支持失败重试和运行状态追踪。
    ],
  ),
  (
    title: [实时数据分析平台],
    subtitle: [Python · Flink · Kafka · ClickHouse],
    period: [2020.08 – 2021.03],
    body: [
      - 使用 Flink 清洗和聚合每日数 TB 的交易日志，按分钟更新业务指标。
      - 根据看板查询模式调整 ClickHouse 分区与排序键，减少历史数据扫描量。
    ],
  ),
)
#for project in projects { entry(..project) }

= 专业技能

#skills([编程语言], ((name: "Go", level: [精通]), (name: "Python", level: [熟练]), "Java", "TypeScript"))
#skills([后端技术], ("Gin", "FastAPI", "Spring Boot", "gRPC", "GraphQL"))
#skills([数据存储], ("PostgreSQL", "MySQL", "Redis", "MongoDB", "ClickHouse"))
#skills([运维与监控], ("Docker", "Kubernetes", "Prometheus", "Grafana", "Helm"))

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

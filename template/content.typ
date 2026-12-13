// 在这里编辑简历内容。main.typ 负责选择主题和渲染。
#let name = "张三"
#let role = "后端开发工程师"

#let profile = (
  name: name,
  role: role,
  details: ([7 年工作经验], [北京], [两周内到岗]),
  contacts: (
    (icon: "phone", content: "138-0000-0000", link: "tel:+8613800000000"),
    (icon: "email", content: "zhangsan@example.com", link: "mailto:zhangsan@example.com"),
    (icon: "github", content: "github.com/zhangsan", link: "https://github.com/zhangsan"),
  ),
  // photo: path("photo.jpg"),
  // 聚焦主题可选，按需取消下一行注释。
  // highlights: ((value: [200 → 50 ms], label: [核心接口响应时间]),),
)

#let summary = [专注交易系统与分布式调度。曾带领 5 人团队完成订单服务拆分、数据迁移和上线验证。]

#let experience = (
  (
    title: [某科技有限公司],
    subtitle: [高级后端工程师],
    location: [北京],
    period: [2021.06 – 至今],
    body: [
      负责日均百万级订单的交易系统，2023 年 12 月获公司技术创新奖。

      - 设计支付回调的幂等处理与异常补偿机制，防止同一笔订单重复入账。
      - 将单体应用拆分为 15 个服务，按业务域分批迁移流量，支持各模块独立发布。
      - 优化 PostgreSQL 订单表索引，将核心接口响应时间从 200 ms 降至 *50 ms*。
    ],
  ),

  // 独立项目与工作按时间排列，用 subtitle 说明角色，用 tags 列出技术栈。
  (
    title: [分布式任务调度平台],
    subtitle: [开源项目维护者],
    period: [2022.03 – 2022.08],
    link: "https://github.com/example/scheduler",
    tags: ("Go", "gRPC", "etcd"),
    body: [
      - 用 etcd 实现选主，在调度节点故障时将任务转移到新节点。
      - 设计 gRPC 接口，支持按依赖关系编排任务、失败重试和状态追踪。
    ],
  ),

  // 同一份工作涉及多个项目时，在正文中用加粗的项目名分组。
  (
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
  ),
)

// 技能可以是关键词、描述或列表。
#let skills = (
  (category: [编程语言], items: ("Go", "Python", "Java", "SQL")),
  (category: [服务开发], items: [使用 Gin 和 gRPC 开发服务，为跨服务调用设置超时、重试和限流策略。]),
  (category: [数据处理], items: ("PostgreSQL", "Redis", "ClickHouse", "Kafka", "Flink")),
  (category: [运维与监控], items: [
    - 使用 Docker 构建镜像，在 Kubernetes 上执行滚动更新和版本回退。
    - 用 Prometheus 采集请求延迟和错误率，在 Grafana 中定位异常服务。
  ]),
)

#let education = (
  (
    title: [某某大学],
    subtitle: [计算机科学与技术 · 本科],
    period: [2015.09 – 2019.06],
    body: [
      GPA 3.8/4.0，获校级一等奖学金、优秀毕业生称号。\
      2018 年 5 月获 ACM-ICPC 区域赛银牌。
    ],
  ),
)

// id 标识章节，标题可以自由修改。具体分栏和顺序由主题决定。
#let data = (
  profile: profile,
  summary: summary,
  sections: (
    (id: "experience", title: [工作与项目经历], items: experience),
    (id: "skills", title: [专业技能], items: skills),
    (id: "education", title: [教育经历], items: education),
  ),
)

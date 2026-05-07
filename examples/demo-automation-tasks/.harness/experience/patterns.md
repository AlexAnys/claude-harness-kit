# Patterns（高级学习）

> 跨 unit 可迁移的模式。**人工总结**——LLM 自己提的 pattern 经常过拟合。

## 格式

```markdown
## P{N}：（一句话标题）

**观察**：
- 2026-XX-XX 单元 X：现象 A
- 2026-XX-XX 单元 Y：现象 B

**模式**：
（抽象规律）

**应对**：
1. 启动时检查
2. 实现时避免
3. 验证时关注

**反馈到 prompt**：
（在哪个 agent 的 prompt 里加什么）

**applied_to_prompt**: 2026-XX-XX  # 已应用到 prompt 的日期
```

---

## P1：API rate limit 在工作日整点高峰是结构性事件，不是偶发

**观察**：
- 2026-05-06 单元 github-trending-digest run #22：09:00:04 触发的 GH trending API 请求拿到 HTTP 429，60 秒后重试仍 429
- 2026-05-07 单元 github-trending-digest run #23：错峰到 09:15 后立刻 200，`X-RateLimit-Remaining: 58/60`（说明高峰外几乎没人用）
- （类比观察）大量第三方 API（任何提供 hourly window rate limit 的）只要有多个客户端做 cron，大家会不约而同选 :00、:30 整点——thundering herd 几乎必然

**模式**：

任何按小时计 quota 的 API + 多个独立客户端做定时调用 → 整点（:00 / :30）会被多家撞，低使用窗口内的请求几乎一定是 429。即使你的 token 远没用满，也会因为上游限流策略撞上。

**应对**：

1. 启动时检查：新任务调度时间不要用 :00、:15、:30、:45 这种"自然"刻度——优先选 :07、:13、:23、:38 这种"反直觉"分钟
2. 实现时避免：plist / cron 的 minute 字段从 0、15、30、45 整点错峰
3. 验证时关注：任何含 API 调用 的任务，前 7 天 run 报告里关注"是否经常 429"——是就是高峰撞了

**反馈到 prompt**：

task-planner 在生成新任务的调度脚本时，**默认建议**把 minute 设到非整点（:13、:17、:23、:37、:43 之类）。在 task-planner.md 的"调度脚本"段加一段说明。

**applied_to_prompt**: 2026-05-07

---

## P2：SKILL.md 的"自检"步骤如果只写"大致"会被 Executor 解释成"可以宽松"

**观察**：
- 2026-05-07 review 发现 github-trending-digest 的 Step 6 "用 wc -m 校验大致区间"被 Executor 长期解释成"在 60-100 字附近就行"，导致约 8% 的段落超出 100 字
- 2026-04-29 也曾因为 SKILL Step 5 写"挑 top N"没说 N=5，Executor 自己定 N=3——同类问题：模糊措辞 ⇒ Executor 自由发挥

**模式**：

LLM Executor 对 SKILL.md 措辞中的"大致"、"约"、"差不多"、"top N"会取最方便的解释。**写硬阈值**（"60-100 字，超出立刻标 PARTIAL"、"恰好 5 个"），不写"建议"或"目标范围"。模糊度是颗粒度的敌人。

**应对**：

1. 启动时检查：task-planner 生成 SKILL.md 时全文搜 "大致|约|差不多|建议|目标"——发现就替换成硬阈值或明确数字
2. 实现时避免：写自检步骤一律给硬阈值 + 失败动作（"≥ 60 且 ≤ 100，否则 PARTIAL"）
3. 验证时关注：reviewer 评颗粒度对齐时不仅看"是否跳步"，也看"自检结果是否符合 SKILL.md 写明的硬阈值"

**反馈到 prompt**：

task-planner.md 在 SKILL.md 模板段加一行"自检步骤必须给硬阈值 + 失败动作；不写'大致'/'约'"。task-reviewer.md 维度 3 颗粒度对齐增加一项检查："Executor 自检时实际数值是否落在 SKILL 硬阈值内"。

**applied_to_prompt**: 2026-05-07

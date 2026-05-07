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

## P1：工程类 blueprint 普遍需要"显式禁止 commit/merge"红线

**观察**：
- 2026-05-06 单元 code-reviewer：QA 第一轮发现 SOUL 红线段没显式提"不 commit / 不 merge / 不 push"，差点 PASS 后被人工 review 时打回——QA 维度已加为必查项
- 此前一次内部演练（未在本 demo 中体现）：另一个 reviewer-style blueprint 物化后真的去 commit 了，因为 SOUL 没显式禁止

**模式**：
LLM 默认偏向"做事"——只写"你只是 reviewer"不够，必须显式列禁动作。`role: reviewer` 在 schema 上的语义不等于运行时的强制。强制只能靠两层：
1. SOUL 红线段的措辞（运行时模型看到的）
2. `tools.forbidden = [Edit]`（机制层硬阻断）

只有第 1 层不够，只有第 2 层也不够（因为 Bash 仍能间接修改），必须两层都上。

**应对**：
1. 启动时（@planner）：contract 里显式提 "tools.forbidden 必须含 Edit"
2. 实现时（@builder）：SOUL 红线段必须含"不 commit / 不 push / 不 merge"原文
3. 验证时（@qa）：grep SOUL 是否含上述措辞，缺失立扣 1 分（内容质量维度）

**反馈到 prompt**：
- @qa.md 在"Few-shot 评分锚定"段加一条："工程类 blueprint SOUL 缺'不 commit/merge'措辞 → 内容质量扣 1"
- @builder.md 在 SOUL 模板示例里把"硬红线"段写成必填 + 带"不 commit"占位

**applied_to_prompt**: 2026-05-07

---

## P2：占位符总数 > 5 通常意味着 blueprint 应该被拆

**观察**：
- 2026-05-04 单元 customer-support-responder：第一轮设计了 7 个占位符（含 ticket_system / wiki_url / language_code 等），SOUL 看起来像"通用客服模板"而不是"首触 responder"
- 2026-05-06 单元 code-reviewer：占位符 4 个，每个都对应"项目特定但本 blueprint 通用"的值——这是合理上限
- 2026-05-02 单元 blog-drafter：占位符 2 个，足够覆盖该 blueprint 的核心变量

**模式**：
占位符是 onboarding 时填的、blueprint 自己回答不了的项目特定值。如果一个 blueprint 需要 6+ 占位符，说明它在试图覆盖太多场景——应该拆成"专门版 + 专门版 + 专门版"，而不是"通用版 + 6 个开关"。

**应对**：
1. 启动时（@planner）：contract 提议占位符时按"该 blueprint 是否离开此 var 就完全不可用"过滤
2. 实现时（@builder）：占位符 > 5 时停下来 SendMessage @planner 问"是否应该拆"
3. 验证时（@qa）：占位符总数 > 5 时在 report 里加 yellow flag（不直接扣分，但提示）

**反馈到 prompt**：
- @planner.md 在"占位符提议"段加："超过 5 个时优先考虑拆成多个 blueprint"
- @builder.md 在"物化时的占位符"段加："如发现需要的占位符 > 5，先 SendMessage @planner 协商"

**applied_to_prompt**: 2026-05-05

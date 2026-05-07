# Patterns（高级学习）

> 跨项目可迁移的模式。**人工总结**——LLM 自己提的 pattern 经常过拟合。
> 本 demo 在 2 周内沉淀了 3 条 pattern。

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

**applied_to_prompt**: 2026-XX-XX
```

---

## P1：sam-vault active 状态有 2-3 周生命周期

**观察**：
- 2026-04-26 sam-vault 从 idle → active（Sam 重启写作流）
- 2026-04-12（上一周期）sam-vault 从 active → idle（停了 2 周）
- 2025-12-XX（更早周期）类似 active → idle（持续 4 周后停）

**模式**：
sam-vault 不是持续生产型项目，而是**周期型写作流**。active 段平均 2-3 周后转 idle，再几周后被 Sam 重启。CoS 看到 vault active 不要假定它会一直 active。

**应对**：
1. 启动时检查：vault 状态切换到 active 后超过 14 天，自动提醒 Sam"vault 还在活跃吗"
2. 实现时避免：不要把 vault active 当作长期约束做跨项目规划（例如不要把它作为"每周必须 ingest"的硬指标）
3. 验证时关注：周报里 vault commit 数为 0 时主动提一句

**反馈到 prompt**：
CoS prompt 加："sam-vault 状态切到 active 后第 14 天提醒一次写作流是否仍在维持。"

**applied_to_prompt**: 2026-05-07

---

## P2：战略问题必须派 Advisor，CoS 自己想会丢"什么都不做"基线

**观察**：
- 2026-05-01 priority-review：Sam 偏好"什么都不做"基线，Advisor 给出含 3 选项的报告 → PASS
- 2026-04-19（上一周期，未记录在本 demo 但 Sam 提过）CoS 自己回答类似问题，没给"不做"选项，Sam reject 让重做
- 2026-05-07 ml-experiments-eval：Advisor 同样给"暂不装 harness"作为基线之一 → PASS

**模式**：
CoS 倾向于回答用户问题，但战略类问题里 CoS 自己想容易**漏掉"什么都不做"基线**。Advisor 的工作模式（必须读多源 + 写 contract）天然强迫考虑基线选项。

**应对**：
1. 启动时检查：Sam 的提问里出现"怎么排"、"该不该"、"要不要"等结构 → 直接派 Advisor
2. 实现时避免：CoS 不在没有派 Advisor 的情况下回答 3 项目以上的优先级问题
3. 验证时关注：Advisor 报告里的"什么都不做"选项是否真的被认真分析（不是占位）

**反馈到 prompt**：
CoS prompt 规则 3 加补充："出现'怎么排/该不该/要不要'结构 → 必须派 Advisor，不要自己想。"

**applied_to_prompt**: 2026-05-07

---

## P3：跨项目依赖扫描的传递依赖一致性问题比直接依赖更值得关注

**观察**：
- 2026-05-03 dependency-scan：demo-app-frontend 间接依赖 `node-fetch@2.x`（被某 SDK 拉进来），daily-automation 直接依赖 `node-fetch@2.x`。两个项目都有 EOL 风险，但单独看每个项目时只有 daily-automation 显眼
- 2026-05-03 同次扫描：3 个 npm 项目里 axios 版本三种（1.6.2 / 1.7.0 / 1.7.4），最旧的有 CVE，但只有一项目显示

**模式**：
跨项目依赖扫描时，**单项目"healthy"加起来不等于跨项目 healthy**。传递依赖（间接 deps）会把一个项目的旧版本拖累到另一个项目，单看 lockfile 看不出。

**应对**：
1. 启动时检查：Ops 跨项目扫描必须输出"跨项目共性发现"段（间接依赖一致性）
2. 实现时避免：不要按单项目报"healthy/risky"，要在扫描完所有项目后做交叉
3. 验证时关注：每次跨项目扫描的 contract 里加"必须列举至少 1 条跨项目共性"

**反馈到 prompt**：
- Advisor prompt 加："写依赖扫描 contract 时必须要求 Ops 输出'跨项目共性'段"
- Ops prompt 加："扫描完所有项目后必须做一次交叉 grep 找传递依赖一致性"

**applied_to_prompt**: 2026-05-07

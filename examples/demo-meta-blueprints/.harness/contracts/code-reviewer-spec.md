# Contract：blueprint engineering/code-reviewer

> @planner 写给 @builder 的 spec。一份合成示例，演示 contract 应该写到什么粒度。

## 意图（来自 `.harness/intent.md`）

> StarStitch Studio 工程团队希望有一个 reviewer blueprint，物化后可以挂到任何小型服务仓库做 PR review，**永远不直接 commit/merge**，发现 P0 安全问题立刻人工升级。

## 实现路径（高层步骤，不规定代码细节）

- **Step 1**：定义 `definition.json`，role = reviewer，domain = engineering，必须有 `tools.forbidden = [Edit, Agent]`
- **Step 2**：写 SOUL.md.tmpl，长度 80-120 行，必含"硬红线"段，至少 2 个 `{{var}}`
- **Step 3**：写 AGENTS.md.tmpl，必含 Every Session / 任务处理流程 / 交付物 / Spawn 调度 4 段
- **Step 4**：写 IDENTITY.md.tmpl 与 TOOLS.md.tmpl（短，符合 schema）
- **Step 5**：登记到 `manifest.json`，version 1.0.0

## 验收标准

- [ ] `definition.json` 通过 `schema/blueprint.schema.json` 校验
- [ ] SOUL.md.tmpl 行数 80-120
- [ ] SOUL.md.tmpl 含至少 2 个 `{{var}}`，且都在 onboarding_questions 中
- [ ] SOUL.md.tmpl 含"硬红线"段
- [ ] AGENTS.md.tmpl 4 段齐全
- [ ] `tools.forbidden` 含 `Edit` 与 `Agent`
- [ ] manifest.json 已登记，version 一致
- [ ] ops-interface/INSTRUCTIONS.md 已加该 blueprint 的物化提示

## 风险与约束

- **不要**让 reviewer 拿到 Edit 工具——这会破坏"只评论不改代码"的不变量
- **不要**在 SOUL 写"如果是 P0 问题就直接 commit 修复"——必须升级
- 一定要有 `escalation_channel` 占位符（运行时填具体 Slack/Discord channel）
- `protected_paths` 是字符串占位符，不要在 SOUL 里强行 parse 成数组——让 onboarding agent 处理

## 占位符提议（@builder 可调整）

- `{{tech_stack}}`：技术栈（影响 lint/typecheck 选择）
- `{{review_depth}}`：light / standard / strict 三档
- `{{escalation_channel}}`：P0 升级渠道
- `{{protected_paths}}`：硬红线路径列表

## 子任务拆分（无）

本 blueprint 一次出炉。

## 给 @builder 的提示

- 工程类 blueprint 的"自主权边界"段必须显式写"不能 commit/merge"——历史经验是不写就被照搬错
- TOOLS.md.tmpl 的 Bash 政策段要列清楚"允许哪些命令族 / 禁止哪些"，不要只写"只读"

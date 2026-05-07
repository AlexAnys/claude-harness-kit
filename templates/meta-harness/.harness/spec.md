# Spec：Meta Harness 评分维度

> 每个 blueprint 出炉时按这 6 维评分。

## QA 维度

| 维度 | 满分 | 说明 |
|---|---|---|
| Schema 有效性 | 2 | `definition.json` 通过 schema/blueprint.schema.json |
| Manifest 同步 | 1 | manifest.json 已登记，version 匹配 |
| 模板完整性 | 2 | 4 .tmpl 文件齐全且非空，行数 80-120（SOUL） |
| 内容质量 | 3 | SOUL 含必备段落、无错字、有明确职责与红线 |
| 参数覆盖 | 1 | onboarding_questions 覆盖所有 {{var}} |
| Onboarding 就绪 | 1 | ops-interface/INSTRUCTIONS.md 含物化步骤 |
| **总分** | **10** | |

**Pass threshold**：8

## 评分锚定（few-shot）

- "schema 通过 + manifest 同步 + 4 templates 齐全 + SOUL 105 行内容详实 + 占位符全覆盖 + Onboarding ready" ✓ → 10/10
- "schema 通过但 manifest 没登记" ✗ → 扣 1 分（manifest）
- "{{foo}} 在 SOUL 但 onboarding_questions 漏了" ✗ → 扣 1 分（参数覆盖）
- "AGENTS.md.tmpl Spawn 调度段空" ✗ → 内容质量扣 1
- "definition.json 含 schema 不允许的字段" ✗ → schema 维度归零

## 通用约束

### Layer 分离
- Meta Harness（这里）只做 Layer 1：模板定义
- Onboarding 是另一个 agent 的职责（不在本 Harness 范围）
- Layer 3（运行时）由具体 blueprint 物化后的 agent 自己负责

### 不绕过 QA
即使 @planner 与 @builder 都觉得"这个改动很小"，仍要走 @qa 流程。每个 blueprint 都有 qa report。

### 版本严格
- 重大改动（红线变化、必需工具变化、占位符变化）→ bump major
- 内容打磨（SOUL 文字优化、AGENTS 例子调整）→ bump minor
- 错字修复 → bump patch

## 动态退出

- 单 blueprint 连续 2 轮 PASS → commit + manifest 更新
- 连续 3 轮同问题 → @planner 重写 contract
- 跨 5+ blueprint review 平均分 < 7 → 暂停产出，刷新方法论

## Frontier Signals

- 首轮 PASS 率：基线 50%（blueprint 设计本身复杂）
- 平均轮数：基线 2.5
- @qa 同问题复发率：基线 < 15%（高 = patterns 没反馈到 prompt）

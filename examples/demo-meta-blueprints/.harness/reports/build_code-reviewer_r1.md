# Build Report：code-reviewer 第 1 轮

## 实现概要

按 contract 实现了 5 个文件：`definition.json` + 4 个 `.tmpl`。SOUL 长度落在 84 行（在 80-120 区间下沿），含 4 个 `{{var}}`，均在 onboarding_questions 覆盖。tools.forbidden 含 Edit + Agent，符合"只评论不改代码"的红线。

## 文件清单

| 文件 | 行数 | 备注 |
|---|---|---|
| definition.json | 36 | 含 4 个 onboarding_questions，含 schema 字段 |
| SOUL.md.tmpl | 84 | 必备段全有：你是 / 服务对象 / 职责 / 硬红线 / 自主权边界 / 输出风格 / 典型 review 模式 / 启动期望 / 不做的事 |
| AGENTS.md.tmpl | 56 | Every Session / 任务处理流程 / 交付物 / Spawn 调度 / 失败模式 |
| IDENTITY.md.tmpl | 6 | 含 model = opus[1m] |
| TOOLS.md.tmpl | 28 | 必需 / 可选 / 禁用三段 + Bash 政策 |

## 关键决策

1. **role = reviewer**：schema enum 里有该值，且语义最匹配（不是 specialist）。
2. **tools.forbidden = [Edit, Agent]**：Edit 防止改代码，Agent 防止 spawn 子 agent 间接绕过红线。
3. **保留 Bash 但只允许只读命令族**：在 TOOLS.md.tmpl 的 Bash 政策段显式列出，避免 onboarding 时被误解为"完全无 Bash"。
4. **占位符设 4 个**：tech_stack / review_depth / escalation_channel / protected_paths。少一个就无法满足"工程类必须显式列红线路径"的方法论要求。
5. **review_depth 用 options 不用 free text**：避免 onboarding 拿到模糊回答（"差不多吧"）。

## 占位符清单

| 占位符 | 出现位置 | onboarding_question |
|---|---|---|
| `{{tech_stack}}` | SOUL L11, L66；TOOLS L34 | 是（含 options） |
| `{{review_depth}}` | SOUL L17, L62；AGENTS L21-23 | 是（含 options） |
| `{{escalation_channel}}` | SOUL L22, L46；AGENTS L52 | 是（含 default） |
| `{{protected_paths}}` | SOUL L28, L43；AGENTS L13, L57 | 是（含 default） |

## 自检

- [x] schema 通过（手动 ajv-cli validate）
- [x] manifest.json 已添加新条目，version = 1.0.0
- [x] 4 个 .tmpl 文件齐全且非空
- [x] onboarding_questions 覆盖所有 `{{var}}`（4/4）
- [x] tools.forbidden 含 Edit + Agent
- [x] ops-interface/INSTRUCTIONS.md 已补充 code-reviewer 段

## 给 QA 的提示

- 重点检查：SOUL "硬红线"段是否显式提到"不 commit / 不 merge"——这是工程类 blueprint 的关键不变量
- 重点检查：TOOLS.md.tmpl 的 Bash 政策段是否列清楚允许/禁止命令族
- 行数检查：SOUL 84 行（在 80-120 区间下沿），AGENTS 56 行（无硬上限）

写完 SendMessage @qa：blueprint engineering/code-reviewer ready, please score。

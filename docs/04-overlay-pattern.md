# Overlay Pattern：增量加层，不替代

## 一句话

Harness 是**增量层**，不是替代品。用户原有的 `CLAUDE.md`、`.github/workflows/`、`tsconfig.json` 都不动。

## 层次关系

```
已有的（不动）              新增的（harness 层）
──────────                ──────────────────
CLAUDE.md                 .claude/agents/coordinator.md
.github/workflows/        .claude/agents/builder.md
package.json              .claude/agents/qa.md
tsconfig.json             .claude/settings.json
existing scripts/         .harness/spec.md
docs/                     .harness/progress.tsv
README.md                 .harness/test.md
                          .harness/reports/
                          .harness/experience/
                          .harness/contracts/
```

## 为什么不能动 CLAUDE.md

CLAUDE.md 是项目历史踩坑总结出的资产。每条规则背后都有故事："不要用 npm install，用 pnpm"、"测试前先 pnpm gen:types"、"部署前必须跑 e2e"——这些都是踩过坑才写的。

Harness 不重复它，不替代它，**让它被更好地执行**。

每个 Harness agent 启动时都会自动读 CLAUDE.md（这是 Claude Code 的默认行为）。所以 agent prompt 里**不要复制 CLAUDE.md 的内容**——会冗余且容易过期。

## 三个 Overlay 关键原则

### 原则 1：CLAUDE.md 是共享知识，不在 agent 定义里重复

错误做法：
```markdown
# .claude/agents/builder.md

## 项目规则
（把 CLAUDE.md 整段抄过来）
- 不要用 npm install
- 测试前先 pnpm gen:types
- ...
```

正确做法：
```markdown
# .claude/agents/builder.md

## 启动时
1. 读 CLAUDE.md（自动）
2. 读 .harness/spec.md
3. 读上一轮 .harness/reports/build_*.md（如果有）

## 你的工作
按 spec 实现，遵守 CLAUDE.md 里的所有项目规则。
```

### 原则 2：Coordinator 是默认入口

`.claude/settings.json` 必须包含：

```json
{
  "agent": "coordinator"
}
```

没有这一点，用户每次开 Claude Code 进的仍是默认 session，不会自动走 plan → spec → delegate 流程。Harness 等于没搭。

### 原则 3：QA 维度从既有 Gotchas 提取

CLAUDE.md 里反复强调的、加了警告符号的、标注了"CRITICAL"的规则，要变成 QA 的 checklist 维度。

例：CLAUDE.md 里有 "❌ 不要 commit .env 文件" → QA 加一个维度 "no-secrets-in-diff"，每轮检查。

例：CLAUDE.md 里有 "测试覆盖率不能低于 80%" → QA 加一个维度 "coverage-threshold"，每轮跑 coverage report。

## init 脚本如何处理 Overlay

`scripts/init-harness.sh` 在目标项目上的行为：

```bash
# 不存在 CLAUDE.md → 复制模板里的最小 CLAUDE.md
# 已存在 CLAUDE.md → 只追加一段 "## Harness Layer" 子章节

# .claude/ 不存在 → 创建并放置 agents/ + settings.json
# .claude/ 已存在 → 只放 agents/ 子目录，不动其他配置

# .harness/ 不存在 → 完整创建
# .harness/ 已存在 → 报错并要求用户手动 merge（不覆盖任何已有文件）
```

`scripts/overlay-existing.sh` 是更保守的版本：**绝不覆盖任何已存在的文件**，遇到冲突就停下。

## Overlay 不是模板，是设计模式

Overlay 允许：
- 项目保持现有架构完整性
- Harness 加在其上的协作编排层
- 移除 Harness 时（删 `.harness/` 与 `.claude/agents/`）项目立刻回到原状

这是 Claude Code 与传统 framework 的本质区别——**不绑定**。

## 与 settings.json 的关系

`.claude/settings.json` 已存在时，init 脚本会 merge 而不是覆盖：

```jsonc
// 用户已有的
{
  "model": "opus",
  "env": { "API_URL": "..." }
}

// 模板要加的
{
  "agent": "coordinator",
  "hooks": {
    "Stop": [...]
  }
}

// merge 后
{
  "model": "opus",
  "env": { "API_URL": "..." },
  "agent": "coordinator",
  "hooks": {
    "Stop": [...]
  }
}
```

如果用户已有 `agent` 字段或 `hooks` 字段，init 脚本会**报错并提示手动 merge**，不会静默覆盖。

## 移除 Harness

```bash
rm -rf .harness/
rm -rf .claude/agents/
# .claude/settings.json 手动改回 agent / hooks 配置
```

3 步搞定。这是 Overlay 的最大优点——**完全可逆**。

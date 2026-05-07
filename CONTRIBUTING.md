# Contributing

> 欢迎贡献。本仓库面向"使用 Claude Code 订阅的超级个体"，所以贡献也鼓励来自真实使用场景。

## 三种最有价值的贡献

### 1. 分享你迭代出的 pattern

如果你用某个模板迭代了一段时间，发现新的 pattern（不只是单次失败的修复，是可迁移的模式），用 [`harness-pattern-share`](.github/ISSUE_TEMPLATE/harness-pattern-share.md) issue 模板提交。

格式：
- 你用的模板（software-dev / knowledge-wiki / ...）
- 观察（至少 3 个具体实例）
- 提炼出的 pattern
- 反馈到哪个 agent 的 prompt
- 你已经在自己项目里跑了多久

### 2. 提议新模板

如果你的使用场景不在现有 6 套模板里，提 [`new-template-request`](.github/ISSUE_TEMPLATE/new-template-request.md)。先讨论再 PR。

新模板的高门槛：
- 必须有真实使用过 1+ 个月的项目作为来源
- 必须遵守三角色分离 + Coordinator 对齐意图 + 工具限制即流程强制
- 必须包含 spec.md / test.md / 至少 3 个 .claude/agents/*.md / hooks
- 必须有合成 example 配套

### 3. 报告 bug

[`bug-report`](.github/ISSUE_TEMPLATE/bug-report.md) 模板。重现步骤 + 期望 vs 实际。

## 贡献的 don'ts

- ❌ 把方法论改成"代码框架"（违反不变量 4，反模式 4）
- ❌ 让 Evaluator 拿到 Edit（违反不变量 5，反模式 2）
- ❌ 引入对外部库的强依赖（kit 必须只依赖 Claude Code 自身）
- ❌ 在 examples/ 用真实数据（合成必须严格）

## 工作流

```
1. fork
2. 在你的项目里真实跑一段时间，迭代你的改动
3. 等到改动稳定（你自己用了 2+ 周不再改），再开 PR
4. PR 描述里说明你在哪个项目跑过、跑了多久、解决什么问题
```

我们倾向于"已被自己用够"的贡献，不接受 unsubstantiated 的"方法论改进"。

## 开发约定

- 文档：中文主体 + 关键概念配英文
- 文件命名：英文 kebab-case
- shell 脚本：bash + `set -euo pipefail`
- 模板里的 agent 模型默认 `opus[1m]`，但应明确说明"Pro 订阅可改 sonnet[1m]"

## License

所有贡献按 MIT 许可。提交 PR 即代表你同意。

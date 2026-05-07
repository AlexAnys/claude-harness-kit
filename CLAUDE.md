# claude-harness-kit — 仓库内的 Harness 上下文

> 这个仓库本身就遵守它倡导的原则。当你（Claude Code）在这个目录下被启动时，先读这份文件。

## 仓库定位
本仓库提供 Claude Code 订阅者搭建多智能体 Harness 的基础设施：原则文档 + 6 套模板 + 5 套合成案例 + init/overlay/upgrade 脚本。

## 你（Claude Code）应当做什么

1. **先读 PRINCIPLES.md**：这 10 条不变量是仓库内所有改动的硬约束。
2. **再看 manifest.json**：所有模板/示例都登记在这里，改任何模板都要同步更新它的版本与变更说明。
3. **改模板时遵守 Overlay 原则**：模板里 `.harness/` 是新增层，绝不要在模板里覆盖用户原有 `CLAUDE.md` 的语义。
4. **保留三角色分离**：模板里 Coordinator / Generator / Evaluator 任何文件改动，必须保持三者工具集互不重叠（Evaluator 永远没有 Edit）。
5. **示例必须合成**：`examples/` 下任何内容都不得引用真实 vault、健康档案、个人画像。所有数据都是虚构的。

## 写作风格
- 文档：中文主体 + 关键概念配英文术语（首次出现括注）。README 顶部含英文 TL;DR。
- 代码注释：除非约束/陷阱不显然，默认不写注释。
- 文件命名：英文 kebab-case；docs 用编号前缀（00-、01-、…）保排序。

## 重要不变量（速查）
- Planner ≠ Generator ≠ Evaluator
- Coordinator = Planner（默认合并；只在 planning 工作量压垮 Coordinator 时拆分）
- Agent Teams 必须独立隔离，通过 Coordinator 对齐用户意图
- 工具限制即流程强制（Evaluator 无 Edit、Advisor 无 Bash、Ops 无 Agent）

## 不要做
- 不要把示例改成真实数据。
- 不要在 templates/ 里加项目特定的依赖（保持通用）。
- 不要在不更新 manifest.json 的情况下新增模板。
- 不要写"Co-Authored-By: Claude"或类似 attribution（用户偏好）。

# FAQ

## 设置类

### Q：我已经有 CLAUDE.md，init 会覆盖吗？

不会。`scripts/init-harness.sh` 检测到已有 CLAUDE.md 时只追加一段 `## Harness Layer`，不动原内容。如果连这段都不希望加，用 `scripts/overlay-existing.sh`，它绝不动 CLAUDE.md。

### Q：我的 .claude/settings.json 已经有自定义内容，会冲突吗？

init 脚本会做 JSON merge。如果你已有 `agent` 字段或 `hooks` 字段，脚本会**报错并退出**，要求你手动 merge。绝不静默覆盖。

### Q：模板里 agent 的 model 都是 opus[1m]，我只有 Pro 订阅怎么办？

把模板里所有 `model: opus[1m]` 改成 `model: sonnet[1m]`。Coordinator 用 sonnet[1m] 也能跑得很好；Builder/QA 用 sonnet（200k）也够。Opus[1m] 是最佳推荐，不是硬要求。

### Q：我能不能只用 Coordinator+Generator，不要 Evaluator？

技术上能，但你失去了 Harness 的核心价值（反馈环）。建议至少用最低限度的 Evaluator——哪怕只是一个跑 `npm test && npm run typecheck` 的脚本。Evaluator 不必是大 agent，关键是它**独立判断**。

## 工作流类

### Q：每次 session 都要 spawn 完整 Team 吗？

不一定。三档分流：
- A 档（信息查询，30 秒）：Coordinator 直答，不 spawn
- B 档（轻量改动，3-5 分钟）：spawn 一次性 Generator subagent
- C 档（多轮迭代，10+ 分钟）：TeamCreate + persistent Generator + persistent Evaluator

详见 `docs/03-agent-teams.md`。

### Q：Coordinator 能直接跑 git log 吗？还是必须 spawn agent？

直接跑。git log 是信息查询（A 档），不需要 spawn。Coordinator 工具集本来就有 Bash。

### Q：连续 3 轮 fail 同一个问题，我应该手动介入还是让 Coordinator 自己处理？

Coordinator 设计上会自动 escalate（连续 3 轮同问题 → 重写 spec）。如果它没有，那是你的 coordinator.md prompt 没写到这一条。模板里的 coordinator.md 已经包含了。

### Q：Evaluator 发现一个 typo，让 Generator 修是不是太重了？

不重。这是为了维护反馈环完整性。Evaluator 写 1 行 report："typo: line 42, 'recieve' → 'receive'"，Coordinator 调度 Generator 修，5 分钟搞定。

如果你觉得这个流程对一字 typo 太重，可以在 spec.md 里加 `trivial_fix_allowed: true`，让 QA 自己修一字 typo（但仍需写 report）。但默认行为是 QA 不改。

## 与 Claude Code 关系

### Q：这个 kit 跟 Claude Code 自带的 `/init`、`/plan` 命令冲突吗？

不冲突。本 kit 是 overlay 在 Claude Code 之上的协作模式，不替换任何内置命令。你仍然可以用 `/help`、`/plan` 等。

### Q：跟 `/agents` 命令的关系？

`.claude/agents/*.md` 就是 Claude Code 原生的 agent 定义机制。`/agents` 命令可以列出当前项目的所有 agent。本 kit 没有自己的 agent 系统，完全用 Claude Code 原生的。

### Q：`.harness/` 跟 Claude Code 的 hooks 是什么关系？

不是同一层。`.harness/` 是 Harness 自己的状态目录（spec / progress / reports / experience）。Claude Code 的 hooks 配置在 `.claude/settings.json` 里。本 kit 模板里的 hooks 用 command 类型调用 `.claude/hooks/*.sh` 脚本。

## 不该用的场景

### Q：我的项目只跑过 2 次 Claude Code 会话，应该搭 Harness 吗？

不应该。先用 10+ 次，让你自己理解什么"摩擦"是真实的。然后再决定是否搭 Harness。本 kit 是减少摩擦的工具，不是正确性保证。

### Q：我没有 Claude Code 订阅，能用这个 kit 吗？

不能。本 kit 重度依赖：
- Agent 工具（spawn 持久成员）
- TeamCreate / SendMessage（多 agent 通信）
- Hook 系统（settings.json 中的 SessionStart / Stop）
- `agent` 字段（默认入口 agent）

这些都是 Claude Code 订阅功能。

### Q：我可以用 OpenAI Codex / Cursor 跑这个 kit 吗？

不能直接跑。Coordinator/Generator/Evaluator 的方法论是通用的，但本 kit 的具体实现绑定 Claude Code 的工具体系。你可以参考 PRINCIPLES.md 与 METHODOLOGY.md 的方法论，自己适配到 Codex/Cursor。

## 升级与维护

### Q：模板版本升级了，我的项目里的 Harness 怎么跟进？

`bash scripts/upgrade-harness.sh` 检测目标项目里 Harness 版本与当前 manifest.json 版本的 diff，给出迁移建议。它**不自动覆盖**——只生成 diff 和迁移脚本，你手动确认后执行。

### Q：我自己改了 coordinator.md，升级时会丢吗？

不会。upgrade 脚本检测到本地修改时会：
1. 生成 `.harness/upgrade-2026-05-07/` 含上游新版本
2. 跑 3-way merge（base = 上次 init 时的版本，local = 你改的，remote = 新版本）
3. 冲突点列出来给你手动决定

### Q：experience/patterns.md 我改了一堆，会被覆盖吗？

不会。`experience/` 整个目录在 init / upgrade 时都是**保护目录**，永不覆盖。

## 贡献

### Q：我自己迭代出一个新模板（比如 research 类），怎么贡献？

提 issue 用 `harness-pattern-share` 模板。如果验证可复用且符合三角色分离原则，会被纳入 `templates/`。

### Q：我能 fork 这个 kit 做商业版吗？

可以。MIT 许可。fork 后随便改、商用、卖、retitle 都行。

### Q：我能在我的博客 / 培训里用这套方法论吗？

可以。方法论本身（PRINCIPLES、METHODOLOGY）也在 MIT 范围内。要求只是基本的归因（mention this repo and Anthropic's harness design article）。

## 故障

### Q：跑 init 后 Claude Code 启动没有自动进 Coordinator？

检查 `.claude/settings.json` 是否有 `"agent": "coordinator"`。这个字段是 Claude Code 的"默认 agent" 入口。如果没有，每次 session 都是 default agent。

### Q：Stop hook 不触发？

两个常见原因：
1. settings.json 里 hook 配置格式错误（用 `bash scripts/verify-harness.sh` 自检）
2. hook 脚本没 +x 权限（`chmod +x .claude/hooks/*.sh`）

### Q：spawn agent 时报 "tool not authorized"？

Coordinator 的工具集在 agent 定义文件 frontmatter 里写了 `tools:` 列表，但漏了 `Agent` 工具。检查 `.claude/agents/coordinator.md` 的 frontmatter。

## 哲学

### Q：Harness 会让我变笨吗？

如果你只用 Harness 做你不理解的事，会。如果你用 Harness 做你已经理解但不想反复手动跑的事，不会——你只是把"反复跑"自动化了。

意图对齐这一步永远是你的责任。Coordinator 不会替你想清楚要什么。

### Q：未来的 Claude 模型能力提升后，Harness 会过期吗？

部分会。每层脚手架都是"模型在某件事上做不好"的隐式声明。模型变强后，原本需要的脚手架变累赘。

但三角色分离的**结构**是不变的（甚至 GAN 在 GPT-7 时代也仍然需要分离 Generator 与 Discriminator）。变的是每个角色的"含量"——Coordinator 可能需要更少澄清，Generator 可能需要更少 spec 细节，Evaluator 可能需要更少校准 examples。

策略：每隔 6 个月重新评估一次。删掉不再需要的 prompt 段落，保留结构。

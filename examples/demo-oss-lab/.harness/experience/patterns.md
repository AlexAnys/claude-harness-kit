# Patterns（高级学习）

> 跨工具可迁移的模式。**人工总结**——LLM 自己提的 pattern 经常过拟合。每条 pattern 由 ≥ 3 条 failures 沉淀升级而来。

## P1：声明的内存数字 = 稳态 +20% 经验值

**观察**：
- 2026-04-27 PineLog：声称 200 MB / 实测 248 MB（+24%）
- 2026-04-29 GlimmerFmt：声称 80 MB / 实测 96 MB（+20%）
- 2026-05-06 FooSearch：声称 600 MB / 实测 742 MB（+24%）

**模式**：
README 标注的内存几乎总是 idle 状态最低水位，灌入实际数据后稳态平均 +20% 到 +25%。"看起来内存够"≠"实际能跑"。

**应对**：
1. plan.md 的"已知风险点"里：内存预算按 README × 1.25 估算
2. setup-log.md 必须记 `docker stats` 或 `htop` 截屏，至少 3 个时间点
3. qa-report 的 Docs 维度：偏离 +25% 内可接受不扣分；超过 +40% 视为虚假宣传，扣 4 分

**反馈到 prompt**：
Coordinator 写 plan.md 时套这条；Monitor 在 Docs 维度评分时套这条阈值。

**applied_to_prompt**: 2026-04-30

---

## P2：Node 原生模块每次 major 切换会失败

**观察**：
- 2026-04-29 GlimmerFmt：sharp 装在 node 22，切到 node 24 后 `Error: dlopen failed: incompatible architecture`
- 2026-04-15（未立项试装）：better-sqlite3 类似踩坑
- 2026-03-22（未立项试装）：node-canvas 类似踩坑

**模式**：
任何带原生 binary 编译产物的 npm 包（sharp / better-sqlite3 / node-canvas / argon2 / bcrypt），跨 node major 版本切换时**必失败**。需 `npm rebuild` 或 `npm ci --force` 重编。

**应对**：
1. plan.md 在选 playbook A（Node SSG）或 B（Bun CLI）时，**必须**锁 node 版本到 `.nvmrc` / `.tool-versions`
2. setup-log 任何切版操作后第一步：`npm rebuild`，不要等运行时炸
3. patterns.md 引用此 pattern 的 plan 优先用 mise 的 sandboxed env，不用全局 node

**反馈到 prompt**：
Executor 在 playbook A/B 触发时自动追加 rebuild 步骤；Coordinator 在 plan.md 模板里强制 .nvmrc 检查项。

**applied_to_prompt**: 2026-04-30

---

## P3：ONNX runtime 在 Apple Silicon 上默认 amd64 必踩坑（草稿）

**观察**：
- 2026-03-12（未立项试装 SemSearch）：`onnxruntime_pybind11_state.NoSuchFile`
- 2026-04-08（未立项试装 EmbedGo）：同类错误，sentinel 在 platform string
- 2026-05-06 FooSearch：完全相同错误（setup-log 21:28 节点）

**模式**：
任何把 ONNX 模型嵌进 docker 镜像的 ML 工具，Dockerfile 默认 `--platform linux/amd64`。在 M 系列 Mac 上 docker buildx 会成功，但运行时模型加载失败（amd64 模型 + arm64 runtime 不兼容）。

**应对**：
1. plan.md 涉及 ONNX / 向量模型 / embedding 的工具：风险点段必须列 platform string 检查
2. setup-log 在 build 前先 `docker info | grep Architecture` 确认本机
3. 默认 `docker buildx build --platform linux/arm64`（M 系列）/ `linux/amd64`（Intel/AMD），不要依赖 Dockerfile 默认值

**反馈到 prompt**：
Coordinator 在 plan.md 模板里加 ML/embedding 工具的 platform 风险段；Executor 在 playbook D / E 触发且涉及 ONNX 时强制覆盖 --platform。

**applied_to_prompt**: 2026-05-07（终稿待 Coordinator 提交）

---

（在这下面追加新 patterns。从 failures.md 同类 ≥ 3 次时升级。）

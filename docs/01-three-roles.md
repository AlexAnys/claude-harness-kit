# 三角色分离：Coordinator / Generator / Evaluator

## 一句话

写计划、做事、判分必须是**三个 agent**。任何两个合并都会以可预测的方式失效。

## 为什么不能合并

### Planner ≠ Generator

边规划边执行时，规划者会**把"我刚才怎么做的"反向写进 spec**。Spec 变成事后说明，不再约束生成阶段。

具体表现：
- "应该实现 X 功能" 变成 "我已经实现了 X 功能"
- "验收标准是 Y" 变成 "我已经做到了 Y"
- 下一轮需要重新规划时没有干净的 spec 可参考

实际后果：第二个 unit / 第二天的 session 没有可复用的规划框架，每次都要重新写。

### Generator ≠ Evaluator

LLM 评价自己的产出**系统性偏高**。这不是 prompt 写得不好，是结构性偏差（self-persuasion bias）。

实验观察：
- 让 Generator 自评："这个实现已经满足所有 spec 要求"——通过率虚高，bug 漏检
- 让独立 Evaluator 评："实现方式 X 在边界条件 Y 下会失败"——发现问题能力高一个数量级

类比：GAN（生成对抗网络）。Generator 试图通过，Evaluator 试图挑刺，对抗驱动质量。LLM 自评相当于让 Generator 和 Discriminator 共用一个 model——训练就崩。

## 三角色的职责矩阵

| 角色 | 必做 | 不做 | 工具集 |
|---|---|---|---|
| **Coordinator** | 澄清意图、写 spec、调度、裁决 | 自己写代码、绕过 Generator | Read / Write(spec) / Bash / Agent / SendMessage |
| **Generator** | 读 spec、实现、写 build report | 改 spec、自评 | Read / Write / Edit / Bash / SendMessage |
| **Evaluator** | 实际跑产品、独立评分、写 QA report | 修代码、覆盖判断 | Read / Bash / Write(reports only) / SendMessage |

## Coordinator 的 4 个职能

1. **澄清**：模糊或多解的请求必须先澄清
2. **写 spec**：固化到 `.harness/spec.md`，定义"做什么 + 验收标准"，不规定"怎么做"
3. **调度**：通过 Agent + SendMessage 启动 Generator
4. **裁决**：Evaluator 出报告后，Coordinator 决定是否 PASS、是否重写 spec

## Generator 的 4 个职能

1. **读取**：CLAUDE.md（项目历史规则）+ spec.md + 上轮 Evaluator 反馈
2. **实现**：自由决定怎么做，但必须满足 spec 验收标准
3. **写 build report**：每轮产出写入 `.harness/reports/build_{unit}_r{N}.md`
4. **回应反馈**：Evaluator 提出问题时通过 SendMessage 直接对话，必要时修改实现

## Evaluator 的 4 个职能

1. **实际操作产品**：UI 跑 Playwright，CLI 实际执行，API 实际调用——**不只读 diff**
2. **按维度评分**：spec 里的验收标准 + 项目通用质量维度
3. **写 QA report**：`.harness/reports/qa_{unit}_r{N}.md`，含证据（截图、日志、失败重现）
4. **不修代码**：发现问题只上报，由 Generator 修。**Evaluator 工具集没有 Edit**。

## 为什么 Evaluator 不能有 Edit

写"你不该修代码"在 prompt 里时，模型在压力下仍会修。

观察过的真实场景：
- 用户催"快点"
- Evaluator 看到一个 typo
- Evaluator 心想"这是 1 行的事，修一下不就完了"
- 修了，没写报告
- Coordinator 不知道发生过什么
- 下次 spec 没改，同类问题还会发生

把 Edit 工具拿走是唯一能 100% 阻止这种漂移的办法。

## 为什么这是"角色分离"不是"agent 数量"

合并三角色 ≠ 用一个 agent。三角色可以由：

- **3 个独立 Team 成员**（标准）
- **2 个 Team 成员**（Coordinator = Planner 默认合并，见 `02-coordinator-vs-planner.md`）
- **1 个 Coordinator + N 次 spawn 的 Generator/Evaluator**（轻量级用法）

关键是**调用上下文要分离**：Generator 实例不知道 Evaluator 在想什么，反之亦然。共享的只有文件（spec / reports / progress）。

## 当 Generator 与 Evaluator 意见不合

Coordinator 做最终裁决，但要警惕两种偏差：

- **同意 Generator**：因为 Generator 的输出更具体、看起来更"努力"
- **同意 Evaluator**：因为 Evaluator 的批评更专业、看起来更"严格"

正确做法：让 Coordinator 看 spec.md 原文，问"用户最初到底要什么"。意图原文是仲裁的最终标尺。

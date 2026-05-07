# Spec：（当前任务标题）

> Coordinator 在每个 unit 开始时重写本文件。文件是合同，不是日志。

## 意图（What）
（用户原话或精炼版。一段话以内。）

## 验收标准（Done = ?）
- [ ] 可验证条件 1
- [ ] 可验证条件 2
- [ ] 可验证条件 3

## 风险等级
- low / medium / high
- 如 high：列出关键约束（不可破坏的接口、数据安全要求）

## 不在范围
- 明确不做的事

## 交付路径
- 代码：path/to/...
- 测试：path/to/...
- 文档：path/to/...

---

## QA 评分维度

每轮 QA 按这些维度打分。总分 10。

| 维度 | 满分 | 说明 |
|---|---|---|
| 验收标准 1 | 2 | 上面 checklist 第 1 条 |
| 验收标准 2 | 2 | 上面 checklist 第 2 条 |
| 验收标准 3 | 2 | 上面 checklist 第 3 条 |
| 代码质量 | 1 | CLAUDE.md 约束 + typecheck pass |
| 测试覆盖 | 1 | 新代码有测试 |
| 文档同步 | 1 | README / docstring 已更新 |
| 无 regression | 1 | 既有测试仍 pass |
| **总分** | **10** | |

**Pass threshold**：8

## QA 评分锚定（few-shot）

以下 3 个示例是评分校准锚点。QA 评分应一致地参考它们。

- "loads without errors" ✓ → 给满
- "matches the description in the issue" ✓ → 给满  
- "console errors when input is null" ✗ → 关键扣分

## 动态退出

- 连续 2 轮 PASS → unit 完成，git commit
- 连续 3 轮同问题 → 重新澄清意图，重写 spec
- QA 连续 2 次 GAP/MISS → 怀疑 Coordinator 路由错误

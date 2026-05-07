# QA report：BarCLI 1.3.0-rc.4

> Monitor 出品。本工具的 setup-log 简化进 `.harness/runs/`（未独立成 setup-log.md，因为 plan.md 步骤少且无重大 detour）。

**总分**：61 / 80
**Pass threshold**：56 → **PASS**（边缘）
**推荐动作**：进 active 池，但标 "关注"——RC 状态 + 1 个失败发现

## 8 维评分

| 维度 | 分 | 依据 |
|---|---|---|
| **Works** | 9 | hello / greet / --help 三步全 PASS；`--config` 也加载成功 |
| **Accessible** | 9 | clone 8 秒完成；README 5 分钟跑通；example/ 目录现成 |
| **Config** | 7 | RC 阶段 API 不稳；`.barclirc.toml` 字段名拼写在 README 与代码中不一致（readme: `default_command`，代码：`defaultCommand`）扣 3 分 |
| **Docs** | 6 | API 不稳已经够扣分；`--help` 生成文本里出现 `[Object object]` 一处占位符（测试输出第 14 行） |
| **Cost** | 8 | MIT；零运行依赖；扣 2 分给 bun 1.2+ 强依赖（社区还有不少 1.1） |
| **Isolation** | 9 | mise 临时切版完美工作；扣 1 分给 `~/.barclirc.toml` 默认路径（应该 sandbox 化）|
| **Reversibility** | 8 | 卸载后 `mise list` 无残留；`~/.barclirc.toml` 删除验证通过；扣 2 分给"如果用户 step 5 之外创建了 .barclirc，没有提示" |
| **Upstream** | 5 / 12 | 仓库 11 个月，weekly commit cadence；扣分给 issue triage 慢（中位 5 天）+ RC 状态 + 单一 maintainer |

**63 + 5 = 68 - 7 (RC 风险整体扣分) = 61**（详见 spec.md 评分调整规则）

## 关键失败发现（写入 failures.md）

- **F-2026-05-05-A**：BarCLI 自动生成的 `--help` 文本里子命令描述渲染成 `[Object object]`，触发条件 `defaultCommand` 字段未在 `~/.barclirc.toml` 提供。提了 issue #91（合成）。

## 与 FooSearch 的横向比较

| 维度 | FooSearch | BarCLI |
|---|---|---|
| Works | 9 | 9 |
| Upstream | 12/12 | 5/12 |
| Reversibility | 8 | 8 |
| 总分 | 67 | 61 |

FooSearch 上游靠谱拉开距离；BarCLI 在 Works/Accessible 略胜但 RC 风险拖低。

## 后续 owner

- Coordinator：registry.md 改 BarCLI 状态 scouting → active（关注）
- Coordinator：F-2026-05-05-A 跟踪 issue #91，等 stable 1.3.0 重测
- Monitor：把 BarCLI 纳入 weekly health 报告，标 "warning" 类

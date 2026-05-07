# Spec：OSS Lab pipeline

## Pipeline 类型
OSS 工具研究：从 trending 候选 → trial 安装 → 8 维评估 → 注册表决策。每周 3 个工具的稳态吞吐。

## 处理范围

- **每项 = 一个候选工具**：input = `intake/<候选>.md`；output = `projects/<tool>/{plan,setup-log,qa-report}.md` + `registry.md` 状态更新
- **不处理**：性能压测、生产部署、跨工具集成（这些进 active 后另立项）

## Pipeline 步骤

1. **intake**：读 `intake/<candidate>.md`，确认信息完整（仓库、license、首版日期、HN/trending 链接）
2. **classify**：在 `experience/playbooks.md` 找匹配（A=Node SSG / B=Bun CLI / C=Python TUI / D=Docker Compose / E=Build-from-scratch）
3. **plan**：Coordinator 写 `projects/<tool>/plan.md`，**必须**含卸载命令段（OSS Lab 硬规则）
4. **execute**：Executor 在 `~/lab-sandbox/<tool>/` 跑 plan，写 `setup-log.md` + `.harness/runs/<tool>_r<N>.md`
5. **verify**：Monitor 读 setup-log，按 8 维评分，写 `qa-report.md`
6. **decide**：Coordinator 据 qa-report 更新 `registry.md`，追加 `progress.tsv`
7. **uninstall**：Executor 跑 plan 的卸载段，验证 sandbox 归位

## 验收标准（每项）

- [ ] 三份产物都齐：plan.md / setup-log.md / qa-report.md（BarCLI 这种小工具允许把 setup-log 合进 runs/）
- [ ] 8 维评分都有 setup-log 引用作依据（不能凭印象）
- [ ] plan.md 含卸载命令段，且执行通过
- [ ] registry.md 与 progress.tsv 一致

---

## Frontier Signals

| 信号 | 健康基线 | 退化阈值 | 行动 |
|---|---|---|---|
| 接纳率（PASS / total） | 50% | <30% 持续 5 项 | Coordinator 重审筛选漏斗（候选源是否变差） |
| 平均轮数 | 1.2 | >2 持续 5 项 | 重审 plan 模板 |
| 同失败复发率 | <15% | >35% | failures 升级到 patterns 没跟上 |
| First-encounter playbook 比 | <20% | >40% | playbooks.md 漏覆盖类型，新增范式 |
| 卸载验证失败率 | 0% | 任一失败 | 立即暂停，暴露隔离漏洞 |

## 8 维评分（OSS Lab 标志）

| 维度 | 满分 | 说明 |
|---|---|---|
| Works | 10 | 跑得起来吗 |
| Accessible | 10 | 拿到代码 / 文档可读性 |
| Config | 10 | 默认配置摩擦 |
| Docs | 10 | 文档兑现承诺 |
| Cost | 10 | 长用 / 进生产代价 |
| Isolation | 10 | 装拆隔离强度 |
| Reversibility | 10 | 卸载干净度 |
| Upstream | 12 | 上游可持续性（OSS Lab 加权 +2，长期最大风险） |

**计分约定**：分母按 80 显示给可读性（其它 7 维 70 分 + Upstream 至多 12 分 = 82，但 Upstream 超 10 的 "+2 buffer" 不展示给 PASS 判定，仅展示给比较）。**RC / pre-1.0 工具整体 -7 分**反映 API 不稳风险。

**Pass threshold**：56 / 80（70%）

## 评分锚定（few-shot）

- "Works 9 / Upstream 12 / 卸载干净" ✓ → 总分 ≥ 60，进 active
- "Works 9 但 Upstream 3（半年无 commit）" ✗ → 总分压在 archived 边缘，建议 blocked
- "Works 4（跑不起来）" ✗ → 直接 archived，不浪费 Monitor 时间

## 动态退出

- 连续 2 项 PASS → pipeline 健康，继续
- 连续 3 项 First-encounter（playbook 不匹配）→ 暂停 plan，先扩 playbooks.md
- 任一项卸载失败 → 立即全停，patterns + failures 双更新后才能重启

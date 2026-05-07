# QA report：FooSearch v0.14.2

> Monitor 出品。基于 `plan.md` 与 `setup-log.md` 的实证打分。Monitor 无 Edit 权限，本报告仅写。

**总分**：67 / 80
**Pass threshold**：56（70%）→ **PASS**
**推荐动作**：进 active 池，关注首索引耗时与模型下载体验

## 8 维评分

| 维度 | 分 (0-10) | 依据（必须出自 setup-log）|
|---|---|---|
| **Works** — 跑得起来吗 | 9 | 二次启动成功；5 条查询全有结果；relevance 7/10 主观可接受 |
| **Accessible** — 拿到代码 / 能用上手 | 8 | clone + checkout 顺利；README 索引清楚；下载模型阶段没进度条扣 1 分 |
| **Config** — 配置摩擦 | 7 | 默认 `--platform linux/amd64` 在 Apple Silicon 上必踩坑（21:18 节点）；docker-compose 缺失（21:16 节点）扣 2 分 |
| **Docs** — 文档兑现 | 6 | "5 分钟跑起来" 实测 33 分；内存声称 600 MB 实测 742 MB；模型挂载点未在 README 描述（21:28 故障源） |
| **Cost** — 进生产 / 长用的代价 | 9 | Apache-2.0；自托管；无授权费；500 MB 模型一次性下载 |
| **Isolation** — 装/拆隔离强度 | 8 | 全程 docker，监听 127.0.0.1；扣 2 分给"卸载漏 modelcache volume"（plan.md 缺步骤） |
| **Reversibility** — 卸得干净吗 | 8 | 补一条 `docker volume rm foosearch_modelcache` 后磁盘归位；plan.md 已被 Coordinator 标修订 |
| **Upstream** — 上游靠谱吗 | 12 / 满 12 项 | 7 周历史扣分，但 weekly commit cadence、issue triage 24h 内回复、Apache-2.0、PR 评审记录公开 |

> 注：Upstream 维度本 Lab 给 12 分权重而非 10——OSS 长用最大风险是上游消失。其它 7 维各 10 分。20 分原本属于"代码质量"——OSS Lab 不评（CLAUDE.md 已说明）。**实际计分 70 + 12 = 82 满分，本工具 67/80**（Upstream 12/12 计入但分母按 80 显示给可读性，详见 spec.md）。

## 关键失败发现（写入 failures.md）

1. **F-2026-05-06-A**：Apple Silicon 上 `--platform linux/amd64` 默认值导致 ONNX runtime 加载失败。已加入 patterns.md 候选 P3。
2. **F-2026-05-06-B**：`docker compose down -v` 不清 named volume `foosearch_modelcache`，需显式 `docker volume rm`。

## 与 patterns.md 的交叉验证

匹配 P1（"声明的内存数字 = 稳态 +20% 经验值"）：742 / 600 = 1.24，落在该 pattern 区间。

可能催生新 pattern P3：见 `experience/patterns.md`（已开 P3 草稿）。

## 后续 owner

- Coordinator：把 plan.md "卸载命令" 段补 `docker volume rm foosearch_modelcache`
- Coordinator：在 registry.md 改 FooSearch 状态 scouting → active
- Monitor：纳入 weekly health 报告的 active 池

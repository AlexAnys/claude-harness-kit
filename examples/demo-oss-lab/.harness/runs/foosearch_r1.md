# Run：foosearch r1

**触发**：`intake/2026-05-foo-search-candidate.md`
**起始**：2026-05-06T20:50:11Z
**结束**：2026-05-06T22:08:54Z
**总耗时**：78 分钟（Coordinator 14 + Executor 33 + Monitor 21 + 缓冲 10）
**最终状态**：PASS（67/80）

## 路由

| 步骤 | 角色 | 文件 | 关键事件 |
|---|---|---|---|
| intake | coordinator | `intake/2026-05-foo-search-candidate.md` | 候选信息齐 |
| classify | coordinator | playbook D 首选 | 上游无 compose，标记 fallback E 备选 |
| plan | coordinator | `projects/foosearch/plan.md` | 卸载段写完，端口分配 10082 |
| execute | executor | `projects/foosearch/setup-log.md` | playbook D 失败 → fallback E |
| verify | monitor | `projects/foosearch/qa-report.md` | 67/80，PASS |
| decide | coordinator | `registry.md` | scouting → active |
| uninstall | executor | （此 run 内嵌）| 验证发现 modelcache volume 漏 |

## 端口分配

- 10082 → foosearch（已 released @ 2026-05-06T22:00:00Z）

## 此 run 的关键发现（汇入 experience/）

1. **failures.md 新增 2 条**：F-2026-05-06-A（ONNX platform）/ F-2026-05-06-B（modelcache volume）
2. **patterns.md P3 草稿**：第 3 次踩"ONNX 模型在 Apple Silicon 上的默认值问题"（前两次 FooSearch、上周一个未立项的工具试装）→ 升级到 pattern
3. **playbooks.md E 段建议补充**：build-from-scratch 时的"named volume 清理 checklist"

## 偏差与重试

| 偏差 | 来源 | 影响 |
|---|---|---|
| README 声称 5 分钟，实测 33 分钟 | 上游夸大 | Docs 维度扣 4 分 |
| docker-compose.yml 不存在 | 上游不维护 | playbook D 失败 → E |
| 镜像 `--platform` 默认 amd64 | ONNX 兼容 | 第一次启动失败一次 |
| modelcache volume 不在 plan 卸载段 | plan 缺失 | Reversibility 维度扣 2 分；plan.md 已被 Coordinator 修订 |

## Frontier signal 即时影响

- 接纳率：上次 9/15 = 60%，本项 PASS → 10/16 = 62.5%（健康基线 ≥ 50%）
- 平均轮数：1.0（一轮 PASS）
- 卸载验证失败率：0%（手动补一条命令算修复，不算失败 unit）

## 后续 Coordinator owner

- [ ] `projects/foosearch/plan.md` 卸载段补 `docker volume rm foosearch_modelcache`
- [ ] `experience/patterns.md` 提交 P3 终稿
- [ ] `registry.md` 表行从 trialing → active（已完成 @ 22:09Z）

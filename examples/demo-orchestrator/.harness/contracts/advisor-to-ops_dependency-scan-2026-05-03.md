# 执行简报：跨项目依赖升级扫描（2026-05-03）

> Advisor → Ops。优先级评审延伸出来的具体动作：扫描 3 个有 lockfile 的项目，找出本周值得升的依赖。

## 背景

2026-05-01 priority-review 报告里的选项 B 是"扫一次跨项目依赖找高风险旧版本"。Sam 同意做轻量扫描（不是大升级）。Advisor 把它落成本 contract。

## 目标

- 跨 3 个有 lockfile 的项目（demo-app-frontend / demo-app-backend / daily-automation）扫描 production 依赖
- 输出：高风险（CVE 或 major 落后 ≥ 2）/ minor / 健康 三档分类
- 每个高风险给出"建议升到哪个版本 + 1 个验证点"

## 范围

**包含**：
- `~/dev/demo-app-frontend/pnpm-lock.yaml`
- `~/dev/demo-app-backend/uv.lock`
- `~/dev/daily-automation/package.json`（项目用 npm，无 lockfile，按 package.json 直接读）

**不包含**：
- sam-vault（knowledge-wiki，没生产依赖）
- ml-experiments（pre-harness，本周不动）
- 任何 dev-only 依赖（focus on prod）

## 风险与约束

- **不要 npm install / pnpm update / uv lock**——只读扫描，不改 lockfile
- **不要进项目工作区开新分支**——Sam 在 demo-app-backend 有未提交改动（`git status` 会显示），别污染
- 跨项目操作前必须先 `git -C $PATH status` 确认（参见 failures.md F2）

## 验收标准

- [ ] 3 个项目各有一段扫描记录
- [ ] 高风险依赖列表（CVE 链接或 major 版本差）
- [ ] 每个高风险有"建议版本 + 验证点"
- [ ] 报告自检段含"未污染工作区"确认

## 注意事项

Ops 没 Agent，所以不能 spawn 子 agent 并发扫 3 项目。**自己串行跑** Bash + Read。每个项目处理完写一段 report 再切下一个，避免出错难定位（参见 ops.md 的"每个项目一段操作"硬规则）。

## 输出位置

`.harness/reports/ops_dependency-scan.md`

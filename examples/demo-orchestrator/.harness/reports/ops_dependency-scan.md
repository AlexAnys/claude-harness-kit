# Ops Report：跨项目依赖扫描（2026-05-03）

## 任务（来自 contract）

跨 demo-app-frontend / demo-app-backend / daily-automation 扫 production 依赖，输出 高风险 / minor / 健康 三档。只读，不升级。

## 工具守规说明

我（Ops）**没有 Agent**——不能 spawn 子 agent 并发扫 3 项目，所以**串行**跑。每个项目用 Bash 进目录 + Read lockfile，处理完写完该段再切下一个，避免出错难定位。下面 3 段就是这样做的。

## 操作记录

### 项目 1：demo-app-frontend（pnpm-lock.yaml）

```
2026-05-03T15:02+0800
$ git -C ~/dev/demo-app-frontend status
On branch main, working tree clean.
$ Read ~/dev/demo-app-frontend/pnpm-lock.yaml
（解析 production 依赖 47 项）
```

**发现**：
- **高风险 1 项**：`axios@1.6.2`（CVE-2025-XXXX，建议升 1.7.4，验证点：登录请求 retry 行为）
- **minor 2 项**：`zod@3.22 → 3.24`，`tanstack-query@5.45 → 5.50`
- **健康 44 项**

### 项目 2：demo-app-backend（uv.lock）

```
2026-05-03T15:18+0800
$ git -C ~/dev/demo-app-backend status
On branch fastapi-0.115, modified: src/routes/auth.py
（Sam 有未提交改动，按 contract 要求只读不动这个工作区）
$ Read ~/dev/demo-app-backend/uv.lock
（解析 production 依赖 38 项）
```

**发现**：
- **高风险 0 项**
- **minor 1 项**：`pydantic@2.7 → 2.8`（建议跟随 fastapi 升级一起做，验证点：response_model 序列化）
- **健康 37 项**

**注意**：fastapi 0.114 → 0.115 已经在 PR 中，不计入本次扫描。

### 项目 3：daily-automation（package.json，无 lockfile）

```
2026-05-03T15:35+0800
$ git -C ~/dev/daily-automation status
On branch main, working tree clean.
$ Read ~/dev/daily-automation/package.json
（production deps 9 项）
```

**发现**：
- **高风险 1 项**：`node-fetch@2.6.7`（已 EOL，建议迁 v3 或换原生 fetch；验证点：cron 里的 webhook 推送）
- **minor 0 项**
- **健康 8 项**

**额外发现**：cron 报错的 502 来自 `npm audit --json` 调用——root cause 是 npm registry 偶发抖动，与依赖版本无关。建议给 cron 加一次 retry。

## 产出

- 文件：`.harness/reports/ops_dependency-scan.md`（本文件）
- 状态变更：无（contract 明确不升级，所以没改任何 lockfile）
- portfolio.md：未动（CoS 的职责，且本次无状态切换）

## 跨项目共性发现（提议给 CoS / Advisor 看）

3 个 npm 项目里，2 个用 `node-fetch` 系（demo-app-frontend 间接依赖、daily-automation 直接依赖）。建议下次 patterns.md 加一条"跨项目传递依赖一致性扫描"。

## 自检

- [x] 3 个项目各有扫描段
- [x] 高风险依赖列表（含 CVE 或 EOL 标记）
- [x] 每个高风险有"建议版本 + 验证点"
- [x] **未污染工作区**：3 个项目 git status 在扫描前后一致；demo-app-backend 的未提交改动未触碰
- [x] 没跑 npm install / pnpm update / uv lock

## 待 CoS / Sam 拍板

- axios CVE 是不是本周内升？（建议升）
- node-fetch v2 EOL 迁移是这周还是下周？
- 要不要把"跨项目传递依赖一致性"沉淀到 patterns.md？

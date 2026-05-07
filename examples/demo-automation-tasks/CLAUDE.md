# demo-automation-tasks — 项目规则

> 仅供阅读——本 demo 不是可调度的自动化项目。但 CLAUDE.md 写法是真实样板。

## 项目定位

虚构开发者 K 的 2 个 cron 自动化：`github-trending-digest`（每天）+ `weekly-stack-overflow-pulse`（每周一）。本目录是 3 周运行后的快照（2026-04-15 至 2026-05-07）。

## 自动化任务通用规则

### 颗粒度守护
所有任务的 SKILL.md 步骤**不可被 Executor 自主省略**。如果觉得某步多余，executor 在 run 报告"优化建议"段提出，**让 reviewer 决定**。Coordinator 才是改 SKILL.md 的人。

### 诚实记录
`runs/{date}.md` 是真相，不是给用户的报告。失败、API 报错、token 过期一律照实写。本 demo 的 `runs/2026-05-06.md` 就是反面演示——失败时不删、不美化。

### 增量编辑
`runs/`、`memory.md`、`progress.tsv` 全部**只 append**，不覆盖。

### Token 与认证
所有合成 token 名以 `_API_TOKEN` 结尾。真实使用时从 keychain / bws 读，不写到 context/tools.md 里。本 demo 的 token 名（`GH_TRENDING_API_TOKEN`、`SO_PULSE_API_TOKEN`）都是化名。

## 命名规范

- 任务目录：英文 kebab-case，与 `registry.md` 一致
- run / review 文件名：`YYYY-MM-DD.md`（一天一个）
- launchd plist：`com.example.{task-name}.plist`（demo 里都用 `com.example.*`，不要改成 `com.<你的域名>.*` 直接 load）

## 不变量

- `tasks/{name}/` 自治——一个任务的所有上下文都在它的目录里
- `registry.md` 与 `tasks/` 子目录一致：注册过的任务 = 目录存在 + registry.md 列出
- `runs/` 永不删除（哪怕失败 run）
- Reviewer 不直接改 SKILL.md / context/——只写建议

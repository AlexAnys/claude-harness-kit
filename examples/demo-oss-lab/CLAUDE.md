# OSS Lab — 实验室规则

> 本目录是 OSS 工具研究实验室。所有 agent 启动时先读这份。**虚构示例，所有工具/版本/错误均为合成数据。**

## 三条不可破的规则

### 1. 隔离至上

新工具**只**在 `~/lab-sandbox/<tool>/` 下安装，不污染全局：

- 全局命令禁止：`brew install -g`、`npm install -g`、`pip install --user`
- 必须用：`asdf`、`mise`、`pyenv`、本地 `node_modules`、`venv`、`Dockerfile`
- 网络服务监听 `127.0.0.1` + 非标端口（10080+）

违反隔离 = QA 直接判 Isolation 维度 0 分。

### 2. 可逆至上

`projects/<tool>/plan.md` **必须**含 "## 卸载命令" 段。**没卸载步骤的 plan 不进入 Executor**。

典型卸载内容：
- 反向命令清单（rm 路径、launchctl unload、docker compose down -v）
- 验证残留（端口 / 目录 / launchd plist / 防火墙规则）
- 数据备份去向（如果安装时录入了样本数据）

### 3. 注册表至上

`registry.md` 是 single source of truth。任一状态变更（scouting → active / archived）必须**同时**：

1. 更新 `registry.md` 表格行
2. 在 `progress.tsv` 追加 `tool_status_change` 事件
3. 如果 active → archived，写 `projects/<tool>/sunset.md`（本 demo 没演示，但是规则）

注册表与 progress.tsv 对不上 = pipeline 暂停。

## 评分锚定

8 维评分见 `.harness/spec.md`。OSS Lab 与软件项目的关键差异：

- **不评估"代码质量"**：我们不维护这个工具，写得多优雅与我们无关
- **重评估"集成成本"**：装上线之后我们要用多少自己的运维时间
- **Cost / Reversibility / Upstream 是 OSS Lab 独有维度**

## 命名约定

| 文件 | 作者 | 命名 |
|---|---|---|
| intake/ | 人/Coordinator | `YYYY-MM-<tool>-candidate.md` |
| projects/<tool>/plan.md | Coordinator | 固定 |
| projects/<tool>/setup-log.md | Executor | 固定 |
| projects/<tool>/qa-report.md | Monitor | 固定 |
| .harness/runs/ | Executor | `<tool>_r<N>.md` |
| .harness/reports/ | Monitor | `health_YYYY-MM-DD.md` |

## 不要做

- 不要给"看起来 cool 但没有 README" 的项目花超过 30 分钟（直接归档）
- 不要在没跑过 demo 的情况下打分（QA 必须基于 setup-log 里的实证）
- 不要把 patterns.md 写成 failures 的复制（patterns 是抽象规律）

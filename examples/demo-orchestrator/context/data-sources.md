# 数据源索引（合成）

> CoS / Advisor / Ops 跨项目操作时只读这里登记的源。新增源必须先在这里注册。

## 项目根路径（5 个）

| 项目 | 路径（化名） | 默认分支 | 关键文件 |
|---|---|---|---|
| demo-app-frontend | `~/dev/demo-app-frontend` | main | `package.json`, `pnpm-lock.yaml` |
| demo-app-backend | `~/dev/demo-app-backend` | main | `pyproject.toml`, `uv.lock` |
| sam-vault | `~/notes/sam-vault` | main | `wiki/index.md`, `.harness/spec.md` |
| daily-automation | `~/dev/daily-automation` | main | `package.json`, `crontab.txt` |
| ml-experiments | `~/dev/ml-experiments` | main | `requirements.txt`（无 lockfile） |

## 外部 API（1 个）

| 名称 | 用途 | 鉴权 | 凭证位置 |
|---|---|---|---|
| `npm-registry-mirror` | 跨项目 npm 包版本扫描时查最新版本 | 公开只读，无需鉴权 | n/a |

## 跨项目读取约定

- **永远先 `git -C $PATH status` 确认工作区干净**（详见 `failures.md` F2）
- **只读模式优先**：Ops 跨项目执行前先 Read，再决定要不要 Edit
- **统一时区**：所有时间戳用本地 ISO（`2026-05-07T21:30+0800`）

## 不在此索引的源 = 不允许访问

Advisor / Ops 看到 portfolio.md 之外的路径不要主动扫描。需要时让 CoS 先把新路径登记进本文件。

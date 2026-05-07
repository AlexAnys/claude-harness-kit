# progress.tsv 格式规范

`.harness/progress.tsv` 是 append-only 的进度时间序列。**永远只追加，不修改既有行**。

## 列定义

| # | 列名 | 类型 | 说明 |
|---|---|---|---|
| 1 | timestamp | ISO 8601 (UTC) | `2026-05-07T14:30:22Z` |
| 2 | unit | string | 任务单元 ID（unit-001、issue-42、source-foo） |
| 3 | event | enum | 事件类型，见下方 |
| 4 | round | int | 第几轮迭代（同一 unit 内累计） |
| 5 | status | enum | PASS / GAP / FAIL / IN_PROGRESS |
| 6 | actor | string | 触发事件的 agent 名 |
| 7 | duration_s | int | 本次操作耗时（秒），可空 |
| 8 | note | string | 一句话摘要（避免换行；用 `\\n` 转义） |

## 事件类型（event 列）

| 值 | 含义 |
|---|---|
| `intake` | Coordinator 接到任务 |
| `spec_written` | spec.md 完成 |
| `build_start` | Builder/Compiler/Executor 开始工作 |
| `build_done` | 该轮实现完成 |
| `qa_start` | Evaluator 开始验证 |
| `qa_done` | QA report 完成 |
| `verdict` | Coordinator 裁决 |
| `commit` | git commit 完成 |
| `escalate` | 触发动态退出条件，escalate 给用户 |
| `pause` | pipeline 暂停 |
| `resume` | pipeline 恢复 |
| `pattern_proposed` | 新 pattern 候选 |
| `pattern_applied` | pattern 反馈到 prompt |

## 示例

```tsv
timestamp	unit	event	round	status	actor	duration_s	note
2026-05-07T14:30:22Z	unit-001	intake	1	IN_PROGRESS	coordinator		new feature: dark mode toggle
2026-05-07T14:32:10Z	unit-001	spec_written	1	IN_PROGRESS	coordinator	108	3 acceptance criteria
2026-05-07T14:33:05Z	unit-001	build_start	1	IN_PROGRESS	builder		
2026-05-07T14:48:55Z	unit-001	build_done	1	IN_PROGRESS	builder	950	implemented in src/theme/
2026-05-07T14:49:10Z	unit-001	qa_start	1	IN_PROGRESS	qa		
2026-05-07T14:55:30Z	unit-001	qa_done	1	GAP	qa	380	8/10 — missing aria-pressed on toggle
2026-05-07T14:55:45Z	unit-001	verdict	1	GAP	coordinator		send back to builder
2026-05-07T14:58:10Z	unit-001	build_done	2	IN_PROGRESS	builder	145	added aria-pressed
2026-05-07T15:01:20Z	unit-001	qa_done	2	PASS	qa	190	10/10
2026-05-07T15:01:45Z	unit-001	commit	2	PASS	coordinator		feat: dark mode toggle (unit-001)
```

## 写入约定

- **谁触发谁写**：Builder 自己 append `build_*` 行，QA 自己 append `qa_*` 行
- **顺序保证**：在 git pre-commit hook 里检查 timestamp 单调递增
- **永不修改既有行**：发现错误时 append 一行 `corrigendum` 事件，不删旧行
- **Header 必须存在**：第一行是 tab 分隔的列名

## 用途

1. SessionStart hook 显示最近活动
2. Monitor agent 计算 frontier signals（接纳率、平均轮数）
3. Coordinator 检查"连续 N 轮同问题"决定 escalate
4. 长期 retro 分析（每月 / 每季度）

## 解析

awk 一行查最近 5 个 PASS：

```bash
awk -F'\t' '$5 == "PASS"' .harness/progress.tsv | tail -5
```

近 50 项 PASS 率：

```bash
awk -F'\t' 'NR > 1 {n++; if ($5 == "PASS") p++} END {printf "%.1f%%\n", p*100/n}' .harness/progress.tsv
```

# Memory

## 执行统计

- 总执行次数：22（自 2026-04-15 注册）
- 成功：20
- 失败：1（2026-05-06 rate limit）
- 部分成功：1（2026-04-29 trending 当日只有 3 个落在 K 关心方向，照实交付 3 个）

## 教训（按时间倒序累积）

### 2026-05-06：API rate limit 集中在 09:00 整点高峰
- 当天 09:00:04 触发的请求拿到 HTTP 429
- 同时观察到内部其他几个 cron 也撞 09:00（不是孤例）
- 修复方向：错峰到 09:15（reviewer 建议 1）
- 已应用：见 `runs/2026-05-07.md`

### 2026-04-29：项目质量门槛要硬
- 当天 trending 只有 3 个落在 K 关心方向（agent / RAG / CLI tools）
- 第一次跑时 Executor 凑了 5 个把 2 个无关项目（一个 web framework + 一个 awesome-list）也写进去
- 用户反馈："这两个我看了一眼就跳过，下次少点也行"
- 修复方向：soul.md 加了"找不齐就少交付，不凑数"
- 已应用：soul.md 当天更新

### 2026-04-23：响应字段名一度变了
- API 响应里 `summary` 字段曾短暂叫 `description`（API 端 bug，2 小时后恢复）
- 当天 Executor 没做 schema 校验直接 access `summary`，整批 fallback 成空字符串
- 修复方向：SKILL.md Step 3 加 schema 校验
- 已应用：SKILL.md Step 3 当天加上

### 2026-04-19：日期 timezone 踩坑
- Executor 用 `date +%Y-%m-%d` 但服务器时区是 UTC，凌晨那几次写错了文件名
- 修复方向：plist 设 `EnvironmentVariables/TZ=Asia/Shanghai`
- 已应用：plist 当天改

### 2026-04-15：初次跑只输出了 3 个项目
- 第一天 SKILL.md Step 5 只说"挑 top N"没说 N=5，Executor 自己选了 3
- 修复方向：SKILL.md Step 5 明确 "恰好 5 个"
- 已应用：当天

## 已知问题

（暂无未解决项）

## 不再重复犯的错（速查）

- 09:00 整点不要碰这个 API
- 字段缺失立刻报 anomaly，不 fallback
- 凑数 < 不凑数（少交付一两个项目优于交付不相关项目）

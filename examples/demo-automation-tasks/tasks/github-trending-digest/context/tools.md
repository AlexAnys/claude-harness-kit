# Tools

## 数据源

- **GitHub Trending API**（合成，化名）
  - Endpoint: `https://api.github-trending-digest.example/v1/trending`
  - Method: GET
  - Query params: `since=daily`，`spoken_language=zh-CN,en`
  - 认证：Bearer token 从 env `GH_TRENDING_API_TOKEN` 读
  - 真实部署里 token 来自 `bws secret get github-trending-api-token`，写到 launchd plist 的 `EnvironmentVariables`

## 写入目标

- digest 文件：`outputs/digest-{YYYY-MM-DD}.md`
- run 日志：`tasks/github-trending-digest/runs/{YYYY-MM-DD}.md`
- 异常累积：`tasks/github-trending-digest/context/memory.md`

## 外部 API 限制

- Rate limit：60 次 / 小时 / token
- 已知高峰：工作日 09:00 整点附近会被多个客户端撞，触发 429（见 `memory.md` 2026-05-06 教训）
- 推荐错峰：09:15 之后请求几乎不会撞 429
- Retry policy：失败立即 retry 1 次，间隔 60 秒；仍 429 则放弃，run 标 FAILED

## Schema（API 响应）

```json
{
  "fetched_at": "2026-05-07T09:15:03Z",
  "since": "daily",
  "items": [
    {
      "repo": "owner/name",
      "url": "https://github.com/owner/name",
      "stars_today": 412,
      "stars_total": 8923,
      "language": "Rust",
      "summary": "..."
    },
    ...
  ]
}
```

任何字段缺失即视为 schema 变更——不静默 fallback，写 anomaly 到 memory.md。

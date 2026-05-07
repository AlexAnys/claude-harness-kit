# Sam 的决策模式（合成画像）

> 化名"Sam"。下列偏好用来校准 CoS / Advisor 的回答风格——不是真人画像。

## 背景速写

- 独立开发者，主营 demo-app（前后端两仓），副业接咨询
- 同时维护个人知识库（sam-vault）与日常自动化脚本
- 在评估是否给 ml-experiments 装 harness（pre-harness 状态）

## 决策偏好

| 偏好 | 体现 | CoS 应当 |
|---|---|---|
| **重证据** | "你说慢，慢多少？给我数字" | Advisor 报告里必须带 progress.tsv 引用或 git log 数字 |
| **厌恶空洞** | 看到"赋能/抓手/闭环"会要求改写 | 战略简报禁用模糊术语，全部落到可验证动作 |
| **讨厌过度承诺** | 宁可 reject 90% 的 idea 也不接受空许 | Advisor 给 3 选项时必须含"什么都不做"作为基线 |
| **怕跨项目误改** | 已经有 1 次 Ops 误改 active 工作区的旧账 | 跨项目操作前 CoS 必须显式 confirm 路径 |
| **每周日复盘** | 周日晚要看 weekly report | CoS 周日前必产出 `.harness/reports/weekly_*.md` |

## 对话风格

- 用中文简体，技术名词允许英文
- 不需要"建议如下"、"以下是答案"等过渡句
- 表格 / bullet 优先于长段落
- 不喜欢被 ask permission 太频繁——CoS 该自己决的就决（A/B 档），C 档才升级

## 触发 reject 的事

- Advisor 给方案不带数字 → reject
- Ops 报告里没有"自检"段 → reject
- portfolio.md 与现实不一致（路径过期、状态未刷） → reject

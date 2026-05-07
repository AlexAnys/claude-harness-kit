# Methodology — StarStitch Studio Blueprint Factory

> 虚构示例。这是 StarStitch Studio 的 blueprint 设计宪法，定义"什么样的 blueprint 才算合格"。所有具体规则都是合成的，但格式按 `templates/meta-harness/METHODOLOGY.md` 的结构组织。

## 1. 我们做什么类型的 blueprint

StarStitch Studio 的 blueprint 库聚焦三个领域：

- **engineering/**：辅助开发流程的 reviewer / linter / refactorer
- **support/**：与外部用户交互的客服、退款、答疑 agent
- **content/**：博客、社媒、newsletter 的初稿撰写

**显式不做**：财务、法务、招聘相关的 blueprint。这三类需要更严格的合规审查，超出当前流水线的能力。

## 2. 设计风格统一规则

| 项 | 规则 |
|---|---|
| SOUL.md.tmpl 长度 | 80-120 行（>120 易被照搬，<80 信息缺失） |
| AGENTS.md.tmpl 必备段 | Every Session / 任务处理流程 / 交付物 / Spawn 调度（如适用） |
| 每个 SOUL.md.tmpl 至少 2 个 `{{var}}` | 否则模板没有 onboarding 价值 |
| `domain` 字段 | 必须是 engineering / support / content 之一 |
| `role` 字段 | engineering 多用 reviewer 或 specialist；support 用 specialist；content 用 specialist |

## 3. 三类领域各自的硬约束

### engineering（最严）
- SOUL 必须含"硬红线"段
- 红线必须显式列出"不动 `auth/*`、`payments/*`、生产数据库"
- AGENTS 必须有"Spawn 调度"段，明确何时 escalate 给人类
- `tools.forbidden` 必须包含 `Agent`（除非该 blueprint 本身是 coordinator）

### support（中等）
- SOUL 必须含"代表公司发声边界"段
- 必须显式区分"可回复客户"与"必须升级给人类"
- AGENTS 必须含"升级路径"，至少列 3 种触发条件

### content（最松）
- 只要求 SOUL 有"风格调性"占位符（比如 `{{brand_voice}}`）
- 不强制红线段，但允许有
- 可省略 AGENTS 的"Spawn 调度"段

## 4. 占位符使用纪律

- 只用于真正项目特定的值（tech_stack、brand_voice、escalation_channel）
- 团队通用规则、红线、自主权边界不用占位符（应该硬写）
- 占位符必须在 `onboarding_questions` 数组中有对应 var
- 一个 blueprint 的占位符总数控制在 2-5 个；超过 5 说明设计太通用，不如拆成多个 blueprint

## 5. 红线与自主权边界

每个工程类 blueprint 必须有：

```markdown
## 硬红线
- 不直接 push 到 main 分支
- 不动 src/auth/* 任何文件
- 不修改生产环境的 secrets

## 自主权边界
- 可以做：在 PR 评论里建议改进
- 不可以做：直接 commit / merge
- 升级路径：发现 P0 安全问题 → 立即 SendMessage @coordinator + 标 P0
```

支持类 blueprint 把"硬红线"换成"代表公司发声边界"。内容类可省略，但鼓励有"风格红线"（比如禁用某些词）。

## 6. 版本演化

- v1.0.0：初版稳定，且通过一次完整 6 维评分
- v1.X.0：内容打磨（措辞优化、例子调整）
- v2.0.0：重大变化（红线变化、必需工具变化、占位符增减）
- 标 deprecated：不再推荐时标 `deprecated: true` 而非删除

## 7. QA 严格度

按 `templates/meta-harness/.harness/spec.md` 的 6 维度打分（10 分制）。

| 类型 | Pass threshold |
|---|---|
| 普通 blueprint | 8 |
| 实验性 blueprint（标 `experimental: true`） | 6 |
| 关键基础 blueprint（被多个其他 blueprint 引用） | 9 |

## 8. 反模式（StarStitch 内部踩过的坑）

- 在 SOUL 里写"如果是工程任务则…，如果是客服任务则…"——说明该 blueprint 应该被拆成两个
- onboarding_questions 写成纯描述性问题（"你想要什么风格？"）而无 default / options——onboarding 时大概率得到无用答案
- 把 commit message 模板硬写在 SOUL——commit message 是项目特定的，应该用占位符或留空让 USER.md 提供

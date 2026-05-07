# Methodology — Your Blueprint Factory

> 编辑这个文件定义你的 blueprint 设计哲学。这是你 Meta Harness 的"宪法"。

## 你做什么类型的 blueprint

（例：领域专家、跨职能协作、单点工具、组合 team）

## 设计风格

- SOUL.md.tmpl 长度：80-120 行（避免过长导致照搬，过短导致信息缺失）
- AGENTS.md.tmpl 必备段落：
  - Every Session
  - 任务处理流程
  - 交付物
  - Spawn 调度（如适用）

## 占位符使用规则

- 只用于真正项目特定的值（tech_stack、team_size、domain）
- 通用规则、红线、自主权边界不用占位符（应该硬写）
- 占位符必须在 onboarding_questions 中有对应问题

## 红线设计

每个 blueprint SOUL.md.tmpl 必须包含"硬红线"段。常见红线：
- 不操作生产数据库
- 不发对外通信
- 不修改安全相关文件
- 不绕过 review 流程

## 自主权边界

每个 blueprint 必须明确"可以做"与"不可以做"。例：

```markdown
## 自主权边界
- 可以做：在 src/components/ 下添加新组件
- 不可以做：修改 src/lib/auth/* 任何文件（safety critical）
- 升级路径：当遇到 unsupported 任务时升级给 @coordinator
```

## 版本演化

- v1.0.0：初版稳定
- v1.X.0：内容打磨（例子、措辞）
- v2.0.0：重大变化（红线变化、必需工具变化）
- 标 deprecated：不再推荐的 blueprint 标 `deprecated: true` 而非删除

## QA 严格度

按 `.harness/spec.md` 的 6 维度，pass threshold = 8。

特殊情况：
- 实验性 blueprint：threshold = 6（更宽松，但标 `experimental: true`）
- 关键基础 blueprint（被多个其他 blueprint 引用）：threshold = 9

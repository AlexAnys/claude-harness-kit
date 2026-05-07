# Failures（低级学习）

> 单次故障的事实记录。**自动累积**——Builder/QA 发现新故障即追加。

## 格式

```markdown
## YYYY-MM-DD — 一句话症状

**症状**：（具体现象）
**根因**：（最终定位的原因）
**修复**：（怎么解决的）
**触发条件**：（什么情况下复现）
**追溯**：commit hash 或 file:line
**类别**：（依赖 / 版本 / 配置 / 边界条件 / API 变更 / 环境差异 / 其他）
```

---

## 2026-05-04 — customer-support-responder 漏 wellbeing 升级路径

**症状**：第一轮 build 后的 SOUL 升级路径只列了"退款 / 法律 / 同客户多次"三条，QA 在内容质量维度扣 2 分。

**根因**：planner 的 contract 里只举了 3 个升级例子，builder 照抄；StarStitch 内部其实早就要求所有客服 blueprint 必须含"健康/心理风险关键词"升级路径。

**修复**：第二轮在 SOUL 与 AGENTS 都加 `wellbeing-flag` 路径；contract 模板里加上"必含 wellbeing-flag"的提醒。

**触发条件**：planner 写 contract 时仅列示例升级路径而不给 must-have 清单。

**追溯**：`.harness/contracts/customer-support-responder-spec.md`（虚构 file）；progress.tsv L11-13

**类别**：配置（contract 模板缺项）

---

## 2026-05-02 — blog-drafter 第一轮 SOUL 只有 38 行

**症状**：QA 在模板完整性维度扣 1（SOUL < 80 行下限），且参数覆盖维度发现 `{{brand_voice}}` 在 SOUL 出现但 onboarding_questions 里 var 写错为 `{{brand}}`，扣 1 分。

**根因**：builder 把"简化示例"理解成"省略所有非核心段"，结果连"输出风格细节"都被砍掉；同时 onboarding_questions 的 var 名由编辑器自动补全错误生成，没人工核对。

**修复**：第二轮把 SOUL 扩到 76 行（接近下限但不达），加回风格细节表；onboarding_questions 修正 `brand_voice`。该 blueprint 接受为 experimental（pass threshold = 6），qa_score = 7。

**触发条件**：建简化版 blueprint 时没有显式说明"哪些段可以省，哪些段不能省"。

**追溯**：progress.tsv L17-19；`blueprints/content/blog-drafter/SOUL.md.tmpl`（最终版）

**类别**：边界条件（极简 blueprint 的下限定义不明）

---

## 2026-05-06 — code-reviewer manifest version 与 definition 不同步

**症状**：第一轮 build 后 manifest.json 的 code-reviewer 条目 version 写成 0.1.0，definition.json 里是 1.0.0；QA 在 manifest 同步维度扣 1 分。

**根因**：builder 同时改两个文件时把 manifest 写在前面，写完 manifest 才决定 definition 用 1.0.0（"初版稳定要从 1.0.0 起"），但忘了回头同步 manifest。

**修复**：在 build report 自检清单里加一条"manifest version == definition version"；下次先定 version 再同时写两处。

**触发条件**：版本号决策发生在文件写入之间。

**追溯**：build_code-reviewer_r1.md（修复前的早期草稿）；progress.tsv L4

**类别**：配置（多文件同步）

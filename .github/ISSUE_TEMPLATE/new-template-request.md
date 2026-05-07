---
name: New Template Request
about: 提议添加一个新的 Harness 模板
title: '[TEMPLATE] '
labels: enhancement, new-template
---

## 模板名称建议
（kebab-case，如 `research-paper`）

## 三角色定义

| 角色 | 职责 | 工具集（应有 / 不该有） |
|---|---|---|
| Coordinator | ... | 应有 ... / 不该有 ... |
| Generator | ... | 应有 ... / 不该有 ... |
| Evaluator | ... | 应有 ... / 不该有 ... |

## 适用场景
（什么样的项目用这个模板？）

## 与现有 6 套模板的区别
- 不同于 software-dev：...
- 不同于 knowledge-wiki：...
- ...

## 你已经用过吗？
- 在哪个项目用过：
- 用了多久：
- 解决了什么问题：

> 注：我们倾向已被你自己用过 1+ 个月的模板。

## 涉及的特殊文件 / 工件
（除了通用的 spec.md / test.md / progress.tsv，这个模板需要什么独有的文件？）

## QA 评分维度提议
（这个模板的 Evaluator 该按什么维度评分？）

## 不变量遵守自检
- [ ] Coordinator ≠ Generator
- [ ] Generator ≠ Evaluator
- [ ] Coordinator 是用户唯一对话方
- [ ] Evaluator 工具集不含 Edit
- [ ] Overlay 兼容（不替代用户已有 CLAUDE.md）
- [ ] 工具限制即流程强制

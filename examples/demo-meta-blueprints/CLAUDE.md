# demo-meta-blueprints — Blueprint 工厂规则（合成示例）

> 你（Claude Code）在这个目录被启动时先读本文。本目录是 `claude-harness-kit/examples/` 下的合成 demo，**所有 blueprint 内容都是虚构的**，仅用于演示 meta-harness 三角色流水线的产出。

## 你应当做什么
1. 先读 `README.md`，理解这是 StarStitch Studio 的虚构 blueprint 工厂
2. 再读 `METHODOLOGY.md` 与 `manifest.json`——前者是设计宪法，后者是登记簿
3. 改 blueprint 时按 `schema/blueprint.schema.json` 校验 `definition.json`
4. 改 manifest.json 必须同步 bump version 与该 blueprint 的 qa_date

## 不要做
- 不要把虚构内容改成任何真实公司、真人或真实业务
- 不要在这个目录直接物化 blueprint 到用户项目（那是 Layer 2 的 Onboarding Agent 的事）
- 不要绕过 6 维评分流程，即便改动很小也要走 @qa
- 不要在 commit/PR 中加 "Co-Authored-By: Claude" 之类 attribution

## 重要不变量
- Layer 1（本仓库）只产出 `blueprints/*/{definition.json,*.tmpl}`，不写运行时文件
- Planner ≠ Builder ≠ QA，三者工具集互不重叠（QA 永远没 Edit）
- 占位符 `{{var}}` 必须在 `onboarding_questions` 中有对应问题，否则 QA 在"参数覆盖"维度扣 1

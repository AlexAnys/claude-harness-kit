# Harness 自检清单（meta-harness）

## 配置
- [ ] `.claude/settings.json` 含 `"agent": "planner"`
- [ ] hooks 有执行权限

## Agent
- [ ] planner / builder / qa 三个文件存在
- [ ] planner 工具集不含 Bash、Edit、Agent
- [ ] builder 工具集不含 Agent
- [ ] qa 工具集不含 Edit、Agent

## 项目层
- [ ] `blueprints/` 目录存在
- [ ] `units/` 目录存在
- [ ] `schema/blueprint.schema.json` 存在
- [ ] `schema/manifest.schema.json` 存在
- [ ] `manifest.json` 存在（即使 blueprints 数组空）
- [ ] `ops-interface/INSTRUCTIONS.md` 存在
- [ ] `METHODOLOGY.md` 存在

## Schema 校验
- [ ] `manifest.json` 通过 `manifest.schema.json` 校验
- [ ] 所有 `blueprints/*/definition.json` 通过 `blueprint.schema.json` 校验

校验命令（需要 ajv-cli）：
```bash
npx ajv-cli validate -s schema/manifest.schema.json -d manifest.json
for bp in blueprints/*/definition.json; do
  npx ajv-cli validate -s schema/blueprint.schema.json -d "$bp"
done
```

## Harness 状态
- [ ] `.harness/spec.md` 含 6 维度评分定义
- [ ] `.harness/contracts/` 与 `reports/` 目录存在
- [ ] `.harness/experience/` 含 patterns.md 与 failures.md

## 行为验证
- [ ] 默认进 @planner（不是 coordinator）
- [ ] 试问"我要做一个 X blueprint" → @planner 写 contract
- [ ] @planner 完成后 SendMessage @builder
- [ ] @builder 产出 5 个文件
- [ ] @qa 出 6 维评分

## Onboarding 验证
- [ ] `ops-interface/INSTRUCTIONS.md` 含至少一个 blueprint 的物化流程
- [ ] 物化流程能被外部 agent 跟随执行（描述完整、占位符明确）

## 验证完成
追加 progress.tsv：
```
{ts}	bootstrap	verdict	1	PASS	user		meta-harness self-test passed
```

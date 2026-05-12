# opensource-lab-lean — Boris/Cherny 极简版

Open-source 项目装机 harness，**最小 prompt + hook 强制 + 行为分层**。适合「自己懂 / 要 token 省 / 要绝对规则确定性」的用户。

## 核心哲学

按 Boris Cherny 的 WHY/WHAT/HOW 原则：

- **WHY** (1-2 句)：lab 给非技术用户端到端装机，摩擦接近 0
- **WHAT** (5 条结果原则)：能默认就默认 / 用户感知才问 / 数据落 lab / 装好不丢用户 / silent idle = bug
- **HOW** (移到代码层)：lsof / symlink / port 找空 → scripts/utils；绝对规则 → PreToolUse hook，不靠 prompt 提醒

prompt 只管「建议 + 引导」，hook 管「红线」。两层不混。

## What you get

```
你说: "https://github.com/multica-ai/multica 装一下"
↓
coordinator → planner（≤7 min 装机生存研究）→ 0-N 个 user-perceptible 问题 → executor 装（hook 兜底任何 0.0.0.0 binding）→ qa 验证 → 项目特性化 onboarding
```

## 与完整版（`opensource-lab/`）的区别

| | `opensource-lab` | **opensource-lab-lean**（this） |
|---|---|---|
| CLAUDE.md 大小 | ~150 行（详细 hard rules + workflow + conventions）| **~30 行**（WHY/WHAT/HOW + Bootstrap + pointers）|
| ARCHITECTURE.md | 混在 CLAUDE.md 里 | **独立文件**，按需 read |
| 数字配额 (≤2/≤5 inquiries) | 写死在 prompt | 删了，用「能默认就默认」原则替代 |
| Question format 模板 | 强制 4 字段 (方向/影响/时长) | 删了，由 intent 引导 |
| QA 维度 | 锁死 3 维 | 3 维 baseline + 项目特定 risk 自由扩展 |
| LAN 安全 | qa 事后抓 + executor 修 | **PreToolUse hook 装机前阻断** 0.0.0.0 |
| Onboarding 场景 | planner 装机前 pre-bake | coordinator 装好后基于真实状态生成 |
| 装机时长（multica 实测）| 53 min | **24 min**（-55%）|
| Friction（实测）| 1 步 | 1 步（同） |

## 4 agents

- **coordinator** — 极简 routing + Mandatory Surface（CLAUDE.md 里 Universal Action Rule 一句话覆盖）
- **executor** — Local authority + 知道 hook 会拦 0.0.0.0，所以装前就配好
- **qa** — 「列出本项目 install risks，PASS/FAIL/UNKNOWN」(不锁维度)
- **planner**（lazy）— **5-7 min 装机生存研究**（不写 feature inventory / similar projects / lifecycle / 30K 模板）

## Hook：lan-bind-block.sh

```bash
# PreToolUse 拦截 docker compose / docker run -p 任何 0.0.0.0 binding
# 实测：执行 `docker run -p 8080:8080 nginx` → BLOCK
#       执行 `docker run -p 127.0.0.1:8080:8080 nginx` → ALLOW
```

executor 的 prompt 只说「default 127.0.0.1，hook 会兜底」，hook 是真红线。

## Setup

```bash
cp -r opensource-lab-lean ~/dev/my-lab
cd ~/dev/my-lab
claude
```

## 文件结构

```
opensource-lab-lean/
├── CLAUDE.md                         # ~30 行 WHY/WHAT/HOW + Bootstrap + pointers
├── ARCHITECTURE.md                   # 已结案的架构决策 + 历史
├── registry.md / test.md
├── .claude/
│   ├── settings.json                 # default agent + PreToolUse hook + Stop hook
│   ├── hooks/
│   │   ├── qa-gate.sh                # 运行后扫 hygiene
│   │   └── lan-bind-block.sh         # 拦 0.0.0.0 binding (绝对红线)
│   └── agents/{coordinator,executor,qa,planner}.md  # 全部精简版
├── .harness/
│   ├── progress.tsv / ports.tsv
│   ├── secrets-map.md
│   ├── experience/
│   │   ├── failures.md               # 跨项目真实踩坑
│   │   └── playbook.md               # patterns + playbooks + runtimes 合并
│   └── templates/
├── scripts/
└── projects/
```

## 何时选 lean

✅ 你已经熟悉 lab 怎么工作，不需要详细 prompt 引导
✅ 在意 token 成本（每 turn 加载 prompt 少 ~80%）
✅ 想要绝对规则确定性（hook > prompt）
✅ 装项目数量大（lean 装机省 30-50% 时长）

## 何时选 `opensource-lab`（完整版）

✅ 第一次用，想看 agent 怎么思考
✅ 要更详细的 prompt 引导（debugging / 教学场景）
✅ token 不在意

## License

MIT

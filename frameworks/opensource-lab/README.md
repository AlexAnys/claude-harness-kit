# opensource-lab — friction=1 经验驱动版

Open-source 项目装机 / 上手 / 运维的 4-agent harness。**完整 prompt 引导 + 经验积累**，适合「想看 lab 怎么思考、要 gradient 友好上手」的用户。

## What you get

把整个 `opensource-lab/` 文件夹拷到你想用的位置（不要覆盖到家目录），在里面打开 Claude Code，对 coordinator 说一句 `https://github.com/X/Y` —— 整套 agent 团队帮你装、引导、维护。

```
你说: "https://github.com/multica-ai/multica 装一下"
↓
similarity-check → planner（深度研究 + 装机前问题）→ 你审批 → executor 装 → qa 验证 → coordinator 给项目特性化 onboarding 场景
```

## 4 agents（3 persistent + 1 lazy）

- **coordinator** — 你唯一对话面，路由 / 派活 / surface 结果
- **executor** — 装机 / 配置 / debug / update，full local authority 现场解决问题
- **qa** — 独立验证 (works / safe / uninstallable)，不评价值（用户决定）
- **planner**（lazy）— 第一次装机时 spawn，深度研究 + 出 plan.md

## 设计哲学

- **Mandatory Surface Rule**：任何 phase-completion 消息必须 surface 给用户
- **Local authority**：executor 可现场决策（端口冲突 / yaml 改写 / 凭证修复），无需事事请示
- **Universal Action Rule**：silent idle = bug
- **经验 compound**：`.harness/experience/{failures,patterns,playbooks,runtimes}.md` 跨项目积累
- **3 维 QA**：works / safe / uninstallable，不评价值

## 选我 vs 选 lean 版本

| | **opensource-lab**（this） | `opensource-lab-lean` |
|---|---|---|
| 风格 | 完整 prompt 引导 | 极简 prompt + hook 强制 |
| 适合 | 想看 lab 思考过程 / gradient 上手 | 自己懂 / 要 token 省 / 要确定性 |
| Token 用量 | 每 turn 加载完整 CLAUDE.md + agent rules | 30 行 CLAUDE.md，按需 link |
| Friction 实测 | 1 步（装 multica）| 1 步（同） |
| 装机时长 | 53 min（multica） | 24 min（multica，-55%）|
| LAN 安全保障 | qa 事后抓 + executor 修 | hook 装机前阻断 0.0.0.0 binding |

两个 framework **可独立使用**，不用合并不用切换。看你 taste。

## Setup

```bash
# 复制到任意位置（不要在 home 根目录展开会污染状态）
cp -r opensource-lab ~/dev/my-lab
cd ~/dev/my-lab
claude  # opens Claude Code，settings.json 自动加载 coordinator 作为默认 agent
```

第一次 coordinator 启动时 Step 0 会自动 TeamCreate("lab") + 请求 team-lead spawn executor + qa。

## 文件结构

```
opensource-lab/
├── CLAUDE.md                         # Bootstrap protocol + universal rules
├── registry.md                       # Lifecycle source of truth (空，等你装)
├── test.md                           # Acceptance test for the harness itself
├── .claude/
│   ├── settings.json                 # default agent = coordinator + Stop hook
│   ├── hooks/qa-gate.sh              # 运行后扫 hygiene + silent-failure
│   └── agents/
│       ├── coordinator.md / executor.md / qa.md / planner.md
│       └── _archived/                # scout/curator/comparator (前身，已砍)
├── .harness/
│   ├── progress.tsv / ports.tsv      # 运行时 ledger
│   ├── secrets-map.md                # bws project × secret × consumer
│   ├── experience/                   # compound asset, 跨项目 carryover
│   │   ├── failures.md               # 真实踩坑 + 修法
│   │   ├── patterns.md               # 已验证模式
│   │   ├── playbooks.md              # 装机 recipe
│   │   └── runtimes.md               # 已知 toolchain 版本
│   └── templates/                    # plan.md / .envrc 等模板
├── scripts/                          # similarity-check / port-registry / archive 等
└── projects/                         # 装好的项目自动落这里（每个项目独立子目录）
```

## 已验证的踩坑（在 failures.md 里）

5+ 个真实装机踩点 + 修法已 compound。比如：

- multica daemon hardcoded `--permission-mode bypassPermissions` for spawned Claude
- OrbStack uninstall 留死链 `/usr/local/bin/docker-credential-osxkeychain`
- compose 默认 0.0.0.0 暴露 LAN（lean 版用 hook 防）
- multica `/health` 不是 `/api/health`（README 谎言，grep 源码才知）

每装一个新项目都会进 failures.md 给以后参考。

## License

MIT

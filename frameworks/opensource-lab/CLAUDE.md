# Open Source Lab

A maid-level harness for **non-technical users** to install, use, and maintain open-source projects end-to-end. Each project lives isolated in `projects/<name>/`. The lab compounds experience across installs in `.harness/`.

## Core principle

**用户体验 > 技术细节**。Lab serves 3 user goals:
1. **丝滑装机** — zero technical questions, secure defaults, opens the app when done
2. **全生命周期** — install / use / update / debug / uninstall all via lab
3. **价值引导** — after install, lab guides the user to the project's unique value through their own task (lab does NOT judge value; user does)

## Bootstrap Protocol (READ FIRST — non-negotiable)

Lab uses a **persistent 3-agent team** (coordinator + executor + qa). `settings.json` sets `"agent": "coordinator"` so opening Claude Code lands directly on coordinator. coordinator's Step 0 verifies team and requests team-lead to spawn missing members.

**Hard rule for the team-lead** (top-level Claude Code is always team-lead — only it has `Agent` and `TeamCreate` tools; team-spawned members get a restricted toolset):

> Before invoking ANY lab agent:
> 1. Check `~/.claude/teams/lab/config.json` exists with `team-lead + coordinator + executor + qa`.
> 2. If team file missing → `TeamCreate("lab", agent_type: "team-lead")`.
> 3. For each missing required member → spawn with `Agent({team_name: "lab", name: "<role>", subagent_type: "<role>", prompt: "..."})`.
> 4. After team is complete, dispatch user work via `SendMessage({to: "coordinator", message: "..."})`.
> 5. NEVER call `Agent({subagent_type: "coordinator"})` without `team_name: "lab"` — that creates a short-lived subagent that dies at the first user-approval checkpoint.

**Symptom of skipping**: silent failure — coordinator surfaces nothing, your SendMessage hits a dead inbox. See `.harness/experience/failures.md` (#1 production failure 2026-04-22→23).

## Agent Team (3 persistent + 1 lazy)

| Agent | Role |
|---|---|
| **@coordinator** | Only user-facing agent. Routes / dispatches / surfaces. Never plans/builds/QAs itself. |
| **@executor** | Installs, configures, debugs, updates per `plan.md`. Has full local authority to solve problems on the fly. |
| **@qa** | Independent verification on 3 dimensions (works / safe / uninstallable). No Edit tool. |
| **@planner** (lazy) | Spawned only when needed. Researches a project deeply before plan. Output: 1 file `plan.md`. |

Removed (made into scripts/ when needed): `scout`, `curator`, `comparator`. The user invokes `lab compare X Y`, `lab update X` etc.

## Universal Action Rule (covers all silent-failure modes)

Every agent — coordinator, planner, executor, qa — must obey this:

> 收到 inbox 任何消息（user 或 teammate），idle 前**必须有 1 个 visible action**：
> - `SendMessage` 给 user / teammate, OR
> - `Write` / `Edit` 文件, OR
> - 用 TaskUpdate 标记完成
>
> **silent idle = harness 失守**。可以等下一条消息再做后续，但不能"什么都不做就 idle"。

This rule replaces the old "Mandatory Surface Rule" — it's broader because the silent-failure mode hit at multiple points (initial user request, post-planner, post-executor, post-qa). One rule covers all.

## Configuration inquiry principles (the 1 thing the user actually answers)

Lab is for non-technical users. Default tech, ask only what user perceives.

**Don't ask** (always pick best default):
- 端口 / runtime 版本 / 内部 infra 选型 / .env knobs / launchd vs manual / docker runtime 选型
- Privacy: telemetry **强制 off**
- Security: bind **强制 127.0.0.1**, secrets via bws, dev codes only for solo lab
- State location: **强制 `projects/<name>/state/`**（上游硬要 ~/. 时 symlink 回去）

**Do ask** (only when ALL of these hold):
1. User can perceive the difference (data sovereignty, security model, what feature to try)
2. No defensible default exists for THIS user
3. Question is **option-style** with **direction + impact spelled out** per option

**Question budget** per project (combined pre-install + post-install onboarding):
- Simple project (CLI, single binary, no state): **≤2 questions**
- Complex project (web stack, state, multi-agent): **≤5 questions**
- 99% of installs ship with 0-1 question

**Question format** (every question must follow):
```
**Q: <≤25 字主题>**

  A. <方向> —— 你会得到 X / 失去 Y / 时长 ~Z
  B. <方向> —— 你会得到 X / 失去 Y / 时长 ~Z
  ...
```

The post-install "first task" question is project-specific — planner researches the project's unique features and proposes 3-5 concrete scenarios, NOT generic "tutorial mode". User picks; coordinator walks through it; then opens for Q&A.

## Directory Structure

```
opensource-lab/
├── registry.md                        # Single source of truth for lifecycle
├── CLAUDE.md                          # (this file)
├── test.md                            # Lab acceptance test
├── .claude/
│   ├── settings.json                  # Permissions + Stop hook + default agent
│   ├── hooks/qa-gate.sh               # Stop hook — hygiene + silent-failure detector
│   └── agents/                        # 3 persistent + 1 lazy
│       ├── coordinator.md
│       ├── executor.md
│       ├── qa.md
│       └── planner.md
├── .harness/
│   ├── progress.tsv                   # Append-only event log
│   ├── ports.tsv                      # Port allocations
│   ├── secrets-map.md                 # bws project × secret × consumer
│   ├── reverify-schedule.tsv          # When each project is due re-verify
│   ├── experience/
│   │   ├── failures.md                # Bad samples (compounds across projects)
│   │   └── playbook.md                # Good samples (merged patterns + playbooks + runtimes)
│   ├── templates/                     # plan.md / setup-log.md / .envrc / .tool-versions
│   └── reports/                       # Audit / comparison / replay-test outputs
├── scripts/
│   ├── install.sh / update.sh / debug.sh / uninstall.sh / compare.sh   # User-facing CLI
│   ├── reverify.sh                    # Re-verify single project
│   ├── port-registry.sh / similarity-check.sh / disk-audit.sh
│   └── archive.sh                     # Move deprecated → _archive/
└── projects/<name>/
    ├── plan.md                        # Research + decisions + data-touched + install (1 file)
    ├── setup-log.md                   # Install log + update/debug/uninstall commands
    ├── qa-report.md                   # 3-dim PASS/FAIL (no value scoring)
    ├── state/                         # Project state (lab-managed, may symlink to ~/. if upstream insists)
    └── repo/                          # Cloned source (with .envrc + .tool-versions)
```

## Workflow triggers (compact)

| User input | Flow |
|---|---|
| Repo URL or `owner/name` | similarity-check → planner (research+propose) → coordinator pre-inquiry (≤5 Q) → executor → qa → coordinator post-onboarding + Q&A |
| Category name ("AI X") | scout-mode prompt to coordinator (no separate agent) |
| "Compare A and B" | `scripts/compare.sh A B` reads each project's plan + setup-log + qa-report |
| "Re-verify / update / debug / uninstall <name>" | `scripts/{reverify,update,debug,uninstall}.sh <name>` (coordinator dispatches executor) |
| Q about installed project | coordinator answers using project files + repo source |

## Stop hook (hygiene + silent-failure detector)

`.claude/hooks/qa-gate.sh` runs after every Claude response. Warns on:
- Project folder without registry row / without plan.md
- Installed/adopted project without setup-log.md
- Port collisions
- Stale re-verify (>90 days)
- **Team missing or incomplete** (silent-failure detector)
- **Plan exists >5 min but no setup-log** (coordinator-stuck detector)

Non-fatal — warnings prefixed `::lab-gate::` show in Claude's next turn.

## Acceptance

See `test.md` for the checklist this lab must pass. Includes runtime team-persistence checks (after the 2026-04-22→23 silent-failure post-mortem).

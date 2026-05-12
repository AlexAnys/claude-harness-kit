# Lab Architecture (closed decisions, read on demand)

## Agent layout
3 persistent + 1 lazy:
- coordinator (user-facing router; dispatches, surfaces; never plans/builds/QAs)
- executor (install/config/debug per plan.md; full local authority)
- qa (independent verification; no Edit tool; baseline 3 dimensions works/safe/uninstallable + project-specific risks discovered)
- planner (lazy, spawned on install dispatch; outputs 1 file plan.md)

砍掉的 (改成 scripts/): scout, curator, comparator. 用户调用 `lab compare X Y` / `lab update X` 等。

## File layout
```
opensource-lab/
├── CLAUDE.md / ARCHITECTURE.md (this) / test.md
├── registry.md (lifecycle source of truth)
├── .claude/
│   ├── settings.json (default agent = coordinator, hooks)
│   ├── hooks/
│   │   ├── qa-gate.sh (Stop hook: hygiene + silent-failure detect)
│   │   └── lan-bind-block.sh (PreToolUse: block 0.0.0.0 bindings)
│   └── agents/{coordinator,executor,qa,planner}.md
├── .harness/
│   ├── progress.tsv (append-only)
│   ├── ports.tsv (port allocations)
│   ├── secrets-map.md (bws project × secret × consumer)
│   ├── reverify-schedule.tsv
│   └── experience/{failures.md, playbook.md}
├── scripts/{install,update,debug,uninstall,compare,reverify,...}.sh
└── projects/<name>/
    ├── plan.md / setup-log.md / qa-report.md
    ├── state/ (symlink from ~/. if upstream insists)
    └── repo/ (.envrc + .tool-versions)
```

## Why team-lead spawns, not coordinator
Claude Code platform strips `Agent`/`TeamCreate` from team-spawned agents. Only top-level Claude (team-lead) retains them. Coordinator can only `SendMessage` — dispatch, not spawn.

## Bootstrap silent-failure history (2026-04-22→23)
- coordinator.md originally had TeamCreate at Step 5, AFTER user-approval checkpoint
- Plan checkpoint = blocking I/O = task termination → coordinator died at checkpoint
- Subsequent `Agent({subagent_type: "coordinator"})` calls = fresh short-lived subagent each time, dies again
- Fix: TeamCreate moved to Step 0; team-lead spawn protocol made explicit in CLAUDE.md

## Skill feedback (`harness-design` skill gaps)
See `.harness/reports/skill-feedback-harness-design-2026-04-23.md` for 6 documented gaps in upstream skill.

## Why HOW lives in hooks/scripts, not prompts
Cherny principle: absolute rules → deterministic enforcement (hook/script). Suggestive guidance → prompt. Don't mix.

- LAN bind (127.0.0.1 only) → `.claude/hooks/lan-bind-block.sh` (PreToolUse, blocks docker compose with 0.0.0.0 ports)
- State location enforcement → executor.md prompt (soft) + future hook on Write/Edit paths to `~/.<projectname>/`
- Find free port → `scripts/utils/find-free-port.sh` (executor calls it, doesn't reinvent)
- Telemetry/bind/secrets defaults → `.harness/templates/.envrc.template` (template-level enforcement)

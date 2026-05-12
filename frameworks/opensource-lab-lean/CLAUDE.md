# Open Source Lab

## WHY
帮非技术用户端到端装机、上手、运维开源项目。**装机摩擦接近 0**。

## WHAT (5 outcome principles)
1. 能默认就默认
2. 用户感知不到差异 = 不问
3. 数据/状态永远落 `projects/<name>/state/` 内（symlink ~/. 如上游硬要）
4. 装好后主动引导上手，不丢用户在终端
5. silent idle = bug（任何 agent 收 inbox 必有 visible action）

## Bootstrap (only enforced runtime rule needing prompt — rest below this section is pointers)

Top-level Claude Code = team-lead. Only team-lead has `Agent`/`TeamCreate` (platform strips these from team members).

Before invoking ANY lab agent:
1. Check `~/.claude/teams/lab-cherny/config.json` has `coordinator + executor + qa`
2. Missing team → `TeamCreate("lab-cherny", agent_type: "team-lead")`
3. Missing required member → spawn with `Agent({team_name: "lab-cherny", name: "<role>", subagent_type: "<role>", prompt: "..."})`
4. Dispatch via `SendMessage({to: "coordinator", message: "..."})`. Never `Agent({subagent_type: "coordinator"})` without `team_name`.

Skipping → coordinator dies at first checkpoint, SendMessage hits dead inbox, silent failure.

## Pointers (按需读，不每次加载)
- `ARCHITECTURE.md` — agent layout, file structure, closed decisions
- `.claude/agents/{coordinator,executor,qa,planner}.md` — agent roles
- `.harness/experience/failures.md` — known traps（compound asset）
- `.harness/experience/playbook.md` — known good patterns
- `.claude/hooks/lan-bind-block.sh` — PreToolUse hook 阻断 0.0.0.0 端口绑定
- `test.md` — acceptance

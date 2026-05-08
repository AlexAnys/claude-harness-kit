# Open Source Lab — Framework

A 7-agent harness that turns Claude Code into a research-and-install assistant for open-source tools. Drop this folder onto your machine, open Claude Code in it, and the team will scout candidates, plan installs, run them, score results on an 8-dimension rubric, and re-verify them on a cadence — all while accumulating reusable patterns and failure lessons across projects.

## What's inside

```
opensource-lab/
├── CLAUDE.md                          # Bootstrap protocol + 6 + 1 agent overview + hard rules
├── registry.md                        # Single source of truth for lifecycle (empty schema; you fill it)
├── test.md                            # Acceptance checklist for the harness itself
├── .claude/
│   ├── settings.json                  # `"agent": "coordinator"` + Stop hook
│   ├── hooks/qa-gate.sh               # Drift / collision warnings
│   └── agents/
│       ├── coordinator.md             # User-facing router; never plans/builds/QAs
│       ├── scout.md                   # Category research → candidate table
│       ├── planner.md                 # Per-project plan.md + decisions.md + data-touched.md
│       ├── executor.md                # Install per plan, write setup-log.md
│       ├── qa.md                      # Independent verification + scorecard
│       ├── curator.md                 # Re-verify, upstream digest, lifecycle
│       └── comparator.md              # Cross-project comparison reports
├── .harness/
│   ├── progress.tsv                   # Append-only lifecycle log (header only on first deploy)
│   ├── ports.tsv                      # Port collision avoidance (header only)
│   ├── reverify-schedule.tsv          # Curator cadence tracker (header only)
│   ├── secrets-map.md                 # bws project × secret × consumer (placeholders only)
│   ├── scorecard-template.md          # 8-dimension rubric (Works / Accessible / Config / Docs / Cost / Isolation / Reversibility / Upstream)
│   ├── experience/
│   │   ├── patterns.md                # Cross-project patterns (pre-populated with real lessons, generalized)
│   │   ├── failures.md                # Real failure modes with root cause + fix (generalized)
│   │   ├── playbooks.md               # 5 install recipes (A=Node SSG / B=Bun CLI+DB / C=Python uv / D=Docker Compose / E=Build-from-scratch)
│   │   └── runtimes.md                # Toolchain conventions
│   └── templates/
│       ├── envrc.template
│       ├── tool-versions.template
│       ├── plan.md.template
│       ├── decisions.md.template
│       └── data-touched.md.template
├── scripts/
│   ├── reverify.sh <name>             # Re-run verification, write reverify-<date>.md
│   ├── archive.sh <name>              # Move deprecated → _archive/
│   ├── upstream-digest.sh             # GitHub releases since last_verified
│   ├── similarity-check.sh <name>     # Pre-install overlap detection
│   ├── port-registry.sh               # list / next / claim / check
│   └── disk-audit.sh                  # Lab-wide footprint report
└── projects/
    └── (empty — your installed projects will live here, one folder per project)
```

## How to deploy

1. Copy this folder to wherever you want your lab to live (e.g. `~/dev/opensource-lab/`).
2. Open Claude Code in that folder. `settings.json` opens you straight into the `coordinator` agent.
3. The first time, the coordinator runs the Bootstrap Protocol from `CLAUDE.md`: `TeamCreate("lab")` + spawns @executor + @qa as persistent team members.
4. Run `bash <kit>/scripts/verify-harness.sh .` (or just go through `test.md`) to confirm everything wired up.
5. Tell the coordinator what you want — a category to scout, a repo URL to install, "compare A vs B" — and it routes from there.

## What the framework gives you

- **Pre-populated experience layer**: `patterns.md`, `failures.md`, `playbooks.md`, `runtimes.md` ship with real lessons (project names generalized to shapes). Your @planner reads these before researching, so you don't re-discover the bws / `~/.zshrc` subshell trap, the `bun install -g` migration trap, the `node:sqlite` null-prototype RSC trap, etc.
- **8-dimension scorecard**: every QA pass produces a 0-40 score across Works, Accessible, Minimal config, Documented, Cost, Isolation, Reversibility, Upstream health. Comparable across projects.
- **Tool-restricted role separation**: `@qa` has no Edit (it can't fix what it finds — only report), `@coordinator` doesn't plan/build/QA itself. The platform enforces these via tool stripping for team-spawned agents.
- **Lifecycle tracking**: every install / re-verify / archive appends to `progress.tsv`. Drift between `registry.md` and disk → Stop hook warns.

## What you have to do yourself

- Fill in `registry.md` after your first install.
- Set up your bws projects + record their UUIDs in `secrets-map.md`.
- Run `scripts/reverify.sh --all` on a cadence (or wire it to launchd / cron).

## Origin

This framework is a generalized version of a working open-source lab the author has been running since early 2026. The `experience/` layer comes directly from real installs and real failures — only the project names have been generalized to shapes (`bun-cli-with-DB`, `docker-compose-app`, etc.). Every lesson is real; only the tool that produced it is anonymized.

## License

MIT (inherits from the parent repo).

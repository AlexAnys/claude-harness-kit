# Failures

What went wrong and why during project explorations.
Each row cites a project shape + symptom + a one-line fix.

> Project names below have been generalized to project shapes (e.g. `bun-cli-with-DB` instead of a specific tool). When you populate this file in your own lab, use real project names — they're the most useful index. The shape names are kept here so the technical lesson stays generic and reusable.

## Shell / environment

| Date | Project shape | Failure | Root cause | Fix |
|---|---|---|---|---|
| 2026-04-22 | bun-cli-with-DB | `<cmd> doctor` said "Missing access token" | `~/.zshrc` not sourced in Bash-tool subshell → `BWS_ACCESS_TOKEN` unset | Load inline from Keychain: `export BWS_ACCESS_TOKEN="$(security find-generic-password -a "$(whoami)" -s "bws" -w 2>/dev/null)"` |
| 2026-04-22 | bun-cli-with-DB | `<cmd> init --help` started real init instead of printing help | CLI doesn't recognize `--help` on subcommand, falls through to default args | Always check a tool's actual help pattern (`<cmd> help <sub>` vs `<cmd> <sub> --help`) before assuming |

## Package manager

| Date | Project shape | Failure | Root cause | Fix |
|---|---|---|---|---|
| 2026-04-22 | bun-cli-with-DB | README-documented gotcha: `bun install -g <name>` silently breaks migrations | Global install skips postinstall hook that runs schema migrations | Use `bun link` from cloned repo; never `bun install -g` |
| 2026-04-06 | node-ssg (Quartz-shape) | 8 vulnerabilities (2 moderate / 6 high) reported by npm audit | Upstream transitive deps; common for SSGs | Not blocking for local dev; document but don't fix unless deploying publicly |
| 2026-04-23 | docker-compose-app | `docker compose pull` failed: `error getting credentials - err: exec: "docker-credential-osxkeychain": executable file not found in $PATH` | OrbStack uninstall left `/usr/local/bin/docker-credential-{osxkeychain,desktop}` as dangling symlinks pointing into removed OrbStack paths | (1) Public images: temporarily remove `"credsStore": "osxkeychain"` from `~/.docker/config.json` (back it up first). (2) Long term: `sudo ln -sf /Applications/Docker.app/Contents/Resources/bin/docker-credential-osxkeychain /usr/local/bin/docker-credential-osxkeychain` |
| 2026-04-28 | local-first-app | `pnpm install` warned `Ignored build scripts: better-sqlite3, esbuild, sharp, unrs-resolver`. After approving via `pnpm.onlyBuiltDependencies`, `better-sqlite3@11.10.0` still failed to compile from source on Node 25.5.0 + Python 3.14 host (no prebuilt binary for Node 25; node-gyp `make` failed with `_XML_SetAllocTrackerActivationThreshold` mismatch in Python 3.14's `pyexpat`) | Switched the indexer to Node's built-in `node:sqlite` (stable in Node 25; experimental in 22). Removed `better-sqlite3` dep. Required `@types/node@^22.10` for typings + `vitest@^3` so vitest's vite resolver doesn't strip the `node:` prefix. |

## Content / import

| Date | Project shape | Failure | Root cause | Fix |
|---|---|---|---|---|
| 2026-04-22 | bun-cli-with-DB | 12 files of CJK-filename markdown vault failed import with `Invalid slug: ""` | Slugify falls back to empty string when filename has only non-ASCII chars | Upstream bug; workaround = rename or pre-slug; logged to that project's `import-log.md` |
| 2026-04-28 | local-first-app | Indexer tried to index seed-note copies but they had no YAML frontmatter (raw markdown copies of personal vault notes). Indexer raised `missing required frontmatter key "id"`. | Plan copied notes verbatim into the seed; they were never structured as objects of the project's schema. | At install time, prepend a small frontmatter header (`id`, `title`, `status`, `created_at`, `updated_at`, `parents:[]`, `tags:[seed,anchor]`) to each seed copy before the original body. Now indexable AND original content preserved verbatim under the H1 (with a callout describing them as anchor copies). |

## Runtime / version

| Date | Project shape | Failure | Root cause | Fix |
|---|---|---|---|---|
| planned | python-tui-agent | Will not run on Python 3.12+ | Project pins 3.11 (installer downloads 3.11 via uv if host has 3.12+) | Use uv-managed Python 3.11, not system Python |
| known | python-tui-agent | Ollama on macOS returns HTTP 503 | Upstream issue | Use OpenRouter or switch LLM provider |

## CLI flag drift (trust the code, not the docs)

| Date | Project shape | Failure | Root cause | Fix |
|---|---|---|---|---|
| 2026-04-23 | docker-compose-app | Plan said health endpoint was `/api/health`; got 404 | Planner trusted README/intuition; actual route in the project's `server/cmd/server/router.go:114` was `/health` | Always grep router source for actual paths before claiming success criteria. Pattern: trust the code, not the docs. |
| 2026-04-28 | local-first-app | `codex exec --output-format json <prompt>` (per plan §Spike) failed: codex CLI 0.125.0 has no `--output-format` flag. It uses `--json` (JSONL events) and `--output-last-message <FILE>`. | Plan was authored from intuition; actual `codex exec --help` lists different flags. | Use `--skip-git-repo-check` for non-git workdirs. For structured output, prefer claude `--output-format json --json-schema <schema>` (see next row). |
| 2026-04-28 | local-first-app | Spike run failed: `codex exec` exit 1, stderr `Not inside a trusted directory and --skip-git-repo-check was not specified.` | codex 0.125.0 default-refuses to run outside a git repo (per-task workdirs are intentionally non-git). | Always pass `--skip-git-repo-check` when invoking `codex exec` from per-task workdirs. |
| 2026-04-28 | local-first-app | Spike first dry-run: 0/3 parses succeeded. Stdout had `"result": ""` but a populated `"structured_output": {...}` field. The broker's extractor only read `result`. | claude CLI 2.1.121 with `--output-format json --json-schema <S>` puts the validated structured output in `structured_output` (and `result` is empty). The plan & extractor had assumed `result`. | Updated the extractor to try `structured_output` first, fall back to `result`. Re-run: 20/20 = 100% parse rate. |

## Framework / SSR boundary

| Date | Project shape | Failure | Root cause | Fix |
|---|---|---|---|---|
| 2026-04-29 | local-first-app | `/graph` SSR returned HTTP 500 with `Error: Only plain objects, and a few built-ins, can be passed to Client Components from Server Components. Classes or null prototypes are not supported.` from a `[{parent_id, child_id, source}]` array | Node 25's built-in `node:sqlite` (replacement for `better-sqlite3`) returns rows as objects with **null prototype**, not `Object.prototype`. Next.js 16 strict-checks the Server→Client Component boundary serialization and rejects null-prototype objects. The error fires whenever an RSC passes `db.prepare().all()` results (or any object derived from one) into a Client Component. | Add a `plain<T>()` helper that recursively shallow-clones into Object.prototype objects. Wrap the return values of any DB-reading function called from RSC. Tradeoff: one extra clone pass per query, negligible cost on dev-scale data. Pattern applies to anything bridging `node:sqlite` → React. |

## State / disk

| Date | Project shape | Failure | Root cause | Fix |
|---|---|---|---|---|
| 2026-04-22 | bun-cli-with-DB | Assumed local DB was a single file; backup docs lied | It's a PGDATA directory (~39 MB with WAL / base / global subdirs) | Backup = copy `~/.<name>/` whole tree |
| standing | all | Global state dirs (`~/.<name>/`) break the "projects are isolated" assumption | Upstream convention, not something we chose | Record state dir in setup-log; isolation layer (Phase C) may symlink state back into `projects/<name>/state/` |
| 2026-04-23 | docker-compose-app | Compose default ports (frontend 3000, postgres 5432) silently collided with another running project | Plan didn't preflight `lsof -i :PORT`; assumed defaults were free | Always `lsof -nP -i :<port> -sTCP:LISTEN` for each compose-published port BEFORE `up -d`. Remap via `${PORT:-default}` env vars in `.env` if any occupied. |
| 2026-04-23 | docker-compose-app | `<cmd> login --token` rejected JWT from `POST /api/cli-token` with "must start with `<prefix>_`" | Confused two real endpoints: `/api/cli-token` mints a session JWT (for web/SDK), `/api/tokens` mints a `<prefix>_`-style PAT (for CLI). Same auth, different formats. | Use `POST /api/tokens` with `{name, expires_in_days}` to get the right format for `<cmd> login --token`. |
| 2026-04-23 | docker-compose-app | Daemon hardcodes `--permission-mode bypassPermissions` when spawning agent — agent has unrestricted tool access in its task workdir | Upstream design choice for autonomous task execution. Workdir IS scoped, but tool calls themselves are not gated. | Document in setup-log security notes. For lab smoke testing acceptable; treat as red flag if scaling up agent assignments. |
| 2026-04-23 | (system) | `brew uninstall orbstack` does NOT clean `/usr/local/bin/docker*` symlinks it created during install | OrbStack hijacks `/usr/local/bin/docker`, `docker-compose`, `docker-credential-osxkeychain`, plus `~/.docker/cli-plugins/docker-{buildx,compose}`, then leaves them dangling on uninstall — breaks any pre-existing Docker Desktop install | After OrbStack uninstall, re-link to Docker.app: `sudo ln -sf /Applications/Docker.app/Contents/Resources/bin/{docker,docker-credential-osxkeychain} /usr/local/bin/` and `sudo ln -sf /Applications/Docker.app/Contents/Resources/cli-plugins/{docker-compose,docker-buildx} /usr/local/bin/` (and the user-owned plugins under `~/.docker/cli-plugins/`). Or just open Docker Desktop → Settings → Advanced → "Install command line tools". |

## Security

| Date | Project shape | Failure | Root cause | Fix |
|---|---|---|---|---|
| known | python-tui-agent | API server + webhook modes have unauthenticated RCE | Open upstream issues | Never expose `<cmd> gateway` publicly without auth; local CLI only |

## Harness infrastructure

| Date | Component | Failure | Root cause | Fix |
|---|---|---|---|---|
| 2026-04-22→23 | coordinator | A multi-day install never started despite 2 rounds of "spawn executor + qa" — silent failure across day boundary | `coordinator.md` had `TeamCreate` as Step 5, AFTER the plan-approval checkpoint. Plan checkpoint = blocking I/O = task termination. Coordinator died before reaching Step 5. Subsequent `Agent({subagent_type: "coordinator"})` calls = fresh short-lived subagents, each dying again at the same checkpoint. SendMessages went to dead inboxes. No error surfaced because nothing checked "is the team alive?" | Moved `TeamCreate` to **Step 0** (mandatory bootstrap before any user-facing work). Added top-of-CLAUDE.md "Bootstrap Protocol" hard rule for any entry point. Added `settings.json` `"agent": "coordinator"` so coordinator is the default. Added `qa-gate.sh` check that warns if `plan.md` files exist but `~/.claude/teams/lab/` doesn't. Added `test.md` runtime acceptance items that exercise team persistence. |
| 2026-04-23 | coordinator (recovery) | After fix above: spawned coordinator into lab team, its Step 0 immediately failed — "I don't have Agent or TeamCreate tools." | Claude Code platform strips `Agent` and `TeamCreate` from team-spawned agents regardless of frontmatter `tools:` declaration (likely to prevent recursive spawning). The original "coordinator spawns its own teammates" design assumes a tool the coordinator cannot have once spawned into a team. | Reframed responsibility: **team-lead spawns, coordinator dispatches**. Updated `coordinator.md` Step 0 to "verify members; if missing, SendMessage team-lead to spawn." Updated CLAUDE.md Bootstrap Protocol to make team-lead the spawning authority. Found by experiment during the incident's recovery. |

## How to use this log

- After every project install, append rows for anything that surprised you.
- If a failure recurs across projects (e.g. the `~/.zshrc` one), promote it to `patterns.md` as a pattern to watch for proactively.
- Planner must read this file during research — it's the short list of "has this bitten us before?"

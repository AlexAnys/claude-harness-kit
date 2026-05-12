# Failures

What went wrong and why during project explorations.
Each row must cite a project + file + a one-line fix.

## Shell / environment

| Date | Project | Failure | Root cause | Fix |
|---|---|---|---|---|
| 2026-04-22 | gbrain | `gbrain doctor` said "Missing access token" | `~/.zshrc` not sourced in Bash-tool subshell → `BWS_ACCESS_TOKEN` unset | Load inline from Keychain: `export BWS_ACCESS_TOKEN="$(security find-generic-password -a "$(whoami)" -s "bws" -w 2>/dev/null)"` |
| 2026-04-22 | gbrain | `gbrain init --help` started real init instead of printing help | CLI doesn't recognize `--help` on subcommand, falls through to default args | Always check a tool's actual help pattern (`<cmd> help <sub>` vs `<cmd> <sub> --help`) before assuming |

## Package manager

| Date | Project | Failure | Root cause | Fix |
|---|---|---|---|---|
| 2026-04-22 | gbrain | README-documented gotcha: `bun install -g gbrain` silently breaks migrations | Global install skips postinstall hook that runs schema migrations | Use `bun link` from cloned repo; never `bun install -g` for gbrain |
| 2026-04-06 | quartz | 8 vulnerabilities (2 moderate / 6 high) reported by npm audit | Upstream transitive deps; common for SSGs | Not blocking for local dev; document but don't fix unless deploying publicly |
| 2026-04-23 | multica | `docker compose pull` failed: `error getting credentials - err: exec: "docker-credential-osxkeychain": executable file not found in $PATH` | OrbStack uninstall left `/usr/local/bin/docker-credential-{osxkeychain,desktop}` as dangling symlinks pointing into removed OrbStack paths | (1) Public images: temporarily remove `"credsStore": "osxkeychain"` from `~/.docker/config.json` (back it up first). (2) Long term: `sudo ln -sf /Applications/Docker.app/Contents/Resources/bin/docker-credential-osxkeychain /usr/local/bin/docker-credential-osxkeychain` |
| 2026-04-28 | pando | `pnpm install` warned `Ignored build scripts: better-sqlite3, esbuild, sharp, unrs-resolver`. After approving via `pnpm.onlyBuiltDependencies`, `better-sqlite3@11.10.0` still failed to compile from source on Node 25.5.0 + Python 3.14 host (no prebuilt binary for Node 25; node-gyp `make` failed with `_XML_SetAllocTrackerActivationThreshold` mismatch in Python 3.14's `pyexpat`) | Switched the indexer to Node's built-in `node:sqlite` (stable in Node 25; experimental in 22). Removed `better-sqlite3` dep. Required `@types/node@^22.10` for typings + `vitest@^3` so vitest's vite resolver doesn't strip the `node:` prefix. |

## Content / import

| Date | Project | Failure | Root cause | Fix |
|---|---|---|---|---|
| 2026-04-22 | gbrain | 12 files of Chinese-filename vault failed import with `Invalid slug: ""` | Slugify falls back to empty string when filename has only non-ASCII chars | Upstream bug; workaround = rename or pre-slug; logged to `projects/gbrain/import-log.md` |
| 2026-04-28 | pando | `@pando/indexer` tried to index seed-note copies but they had no YAML frontmatter (raw markdown copies of AlexVault notes). Indexer raised `missing required frontmatter key "id"`. | Plan §10 copied `演化面板.md` + `GPR pro 关于演化面板讨论的研究.md` verbatim; they were never structured as Pando objects. | At install time, prepend a small frontmatter header (`id`, `title`, `status`, `created_at`, `updated_at`, `parents:[]`, `tags:[seed,anchor]`) to each seed copy before the original body. Now indexable AND original content preserved verbatim under the H1 (with a callout describing them as anchor copies). |

## Runtime / version

| Date | Project | Failure | Root cause | Fix |
|---|---|---|---|---|
| planned | hermes | Will not run on Python 3.12+ | Project pins 3.11 (installer downloads 3.11 via uv if host has 3.12+) | Use uv-managed Python 3.11, not system Python |
| known | hermes | Ollama on macOS returns HTTP 503 | Upstream issue | Use OpenRouter or switch LLM provider |

## CLI flag drift (trust the code, not the docs)

| Date | Project | Failure | Root cause | Fix |
|---|---|---|---|---|
| 2026-04-23 | multica | Plan said health endpoint was `/api/health`; got 404 | Planner trusted README/intuition; actual route in `server/cmd/server/router.go:114` is `/health` | Always grep router source for actual paths before claiming success criteria. Pattern: trust the code, not the docs. |
| 2026-04-28 | pando | `codex exec --output-format json <prompt>` (per plan §Spike E) failed: codex CLI 0.125.0 has no `--output-format` flag. It uses `--json` (JSONL events) and `--output-last-message <FILE>`. | Plan was authored from intuition; actual `codex exec --help` lists different flags. | Use `--skip-git-repo-check` for non-git workdirs (required since codex won't run outside a trusted repo). For structured output, prefer claude `--output-format json --json-schema <schema>` (see next row). |
| 2026-04-28 | pando | Spike B run failed: `codex exec` exit 1, stderr `Not inside a trusted directory and --skip-git-repo-check was not specified.` | codex 0.125.0 default-refuses to run outside a git repo (the per-task workdirs at `~/.pando/workspaces/<run-id>/workdir/` are intentionally non-git per Decision 4). | Always pass `--skip-git-repo-check` when invoking `codex exec` from per-task workdirs. Recorded in `apps/broker/cmd/broker/main.go:buildAgentCmd`. |
| 2026-04-28 | pando | Spike E first dry-run: 0/3 parses succeeded. Stdout had `"result": ""` but a populated `"structured_output": {...}` field. The broker's extractor only read `result`. | claude CLI 2.1.121 with `--output-format json --json-schema <S>` puts the validated structured output in `structured_output` (and `result` is empty). The plan & extractor had assumed `result`. | Updated `extractCognitiveStdout` (`apps/broker/cmd/broker/main.go`) to try `structured_output` first, fall back to `result`. Re-run: 20/20 = 100% parse rate. |

## Framework / SSR boundary

| Date | Project | Failure | Root cause | Fix |
|---|---|---|---|---|
| 2026-04-29 | pando | `/graph` SSR returned HTTP 500 with `Error: Only plain objects, and a few built-ins, can be passed to Client Components from Server Components. Classes or null prototypes are not supported.` from a `[{parent_id, child_id, source}]` array | Node 25's built-in `node:sqlite` (replacement for `better-sqlite3`) returns rows as objects with **null prototype**, not `Object.prototype`. Next.js 16 strict-checks the Server→Client Component boundary serialization and rejects null-prototype objects. The error fires whenever an RSC passes `db.prepare().all()` results (or any object derived from one) into a Client Component. | Added a `plain<T>()` helper in `@pando/indexer` that recursively shallow-clones into Object.prototype objects. Wrapped the return values of `listDirections`, `getDirection`, `getDirectionBySlug`, `listGraphEdges`. Tradeoff: one extra clone pass per query, negligible cost on dev-scale data. Pattern applies to anything bridging `node:sqlite` → React. |

## State / disk

| Date | Project | Failure | Root cause | Fix |
|---|---|---|---|---|
| 2026-04-22 | gbrain | Assumed `brain.pglite` was a single file; backup docs lied | It's a PGDATA directory (~39 MB with WAL / base / global subdirs) | Backup = copy `~/.gbrain/` whole tree |
| standing | all | Global state dirs (`~/.gbrain/`, `~/.hermes/`) break the "projects are isolated" assumption | Upstream convention, not something we chose | Record state dir in setup-log; isolation layer (Phase C) may symlink state back into `projects/<name>/state/` |
| 2026-04-23 | multica | Compose default ports (frontend 3000, postgres 5432) silently collided with another running project (finsim) | Plan didn't preflight `lsof -i :PORT`; assumed defaults were free | Always `lsof -nP -i :<port> -sTCP:LISTEN` for each compose-published port BEFORE `up -d`. Remap via `${PORT:-default}` env vars in `.env` if any occupied. |
| 2026-04-23 | multica | `multica login --token` rejected JWT from `POST /api/cli-token` with "must start with mul_" | Confused two real endpoints: `/api/cli-token` mints a session JWT (for web/SDK), `/api/tokens` mints a `mul_`-prefixed PAT (for CLI). Same auth, different formats. | Use `POST /api/tokens` with `{name, expires_in_days}` to get the right format for `multica login --token`. |
| 2026-04-23 | multica | Daemon hardcodes `--permission-mode bypassPermissions` when spawning Claude — agent has unrestricted tool access in its task workdir | Upstream design choice for autonomous task execution. Workdir IS scoped (`~/multica_workspaces/<wsid>/<taskid>/workdir/`) but tool calls themselves are not gated. | Document in setup-log security notes. For lab smoke testing acceptable; treat as red flag if scaling up agent assignments. |
| 2026-04-23 | OrbStack | `brew uninstall orbstack` does NOT clean `/usr/local/bin/docker*` symlinks it created during install | OrbStack hijacks `/usr/local/bin/docker`, `docker-compose`, `docker-credential-osxkeychain`, plus `~/.docker/cli-plugins/docker-{buildx,compose}`, then leaves them dangling on uninstall — breaks any pre-existing Docker Desktop install | After OrbStack uninstall, re-link to Docker.app: `sudo ln -sf /Applications/Docker.app/Contents/Resources/bin/{docker,docker-credential-osxkeychain} /usr/local/bin/` and `sudo ln -sf /Applications/Docker.app/Contents/Resources/cli-plugins/{docker-compose,docker-buildx} /usr/local/bin/` (and the user-owned plugins under `~/.docker/cli-plugins/`). Or just open Docker Desktop → Settings → Advanced → "Install command line tools". |
| 2026-05-08 | paperclip | Doctor's `Server port: Port 3100 is already in use` warning fires when running while paperclip's own server is up | Doctor checks port availability without checking if the listener is its own paperclipai process | Cosmetic only — non-blocking. Use `curl -s http://localhost:<port>/api/health` instead of `doctor` for live-server health. |

| 2026-05-12 | multica | Compose `ports:` override produced 2 bindings per port — one with empty HostIp (=0.0.0.0), one with 127.0.0.1. The 0.0.0.0 grabbed the port first; the 127.0.0.1 bind failed with "address already in use" referring to docker's own first bind. Confused because OS-level `lsof :PORT` showed free. | Docker Compose merges `ports:` lists by *concatenation*, not replacement. Override yml listing `["127.0.0.1:5633:5432"]` got appended to upstream's `["${POSTGRES_PORT:-5432}:5432"]`. `docker inspect` showed two PortBindings entries. | Use the `!override` YAML tag on the override file's `ports:` AND `volumes:` lists. Example: `ports: !override\n  - "127.0.0.1:5633:5432"`. Validates with `docker compose config` — should show ONE binding per port. (Same gotcha applies to `volumes:` when replacing named volumes with bind-mounts.) |
| 2026-05-12 | multica | `multica daemon start` (HOME-isolated, no profile) refused to start with "daemon is already running (pid 90252)" — that PID was the production daemon, not anything in this lab. State isolation alone (HOME hijack) does NOT isolate the daemon discovery probe. | Daemon start helper probes `127.0.0.1:19514` (the default health port) regardless of HOME. Any daemon process listening there is "the daemon" for that helper, even from a different user-config. | Use `--profile <name>` (e.g. `cherny`). Profile name is hashed into a deterministic health-port offset (`19514 + 1 + (sum(bytes) mod 1000)`), so each profile gets a distinct port. Each lab tenant on the same host should pick a unique profile name. |

## Security

| Date | Project | Failure | Root cause | Fix |
|---|---|---|---|---|
| known | hermes | API server + webhook modes have unauthenticated RCE | Open upstream issues | Never expose `hermes gateway` publicly without auth; local CLI only |
| 2026-05-08 | paperclip | After `npx onboard` with `PAPERCLIP_TELEMETRY_DISABLED=1` + `DO_NOT_TRACK=1`, the saved `state/instances/default/config.json` had `"telemetry": {"enabled": true}`. Env vars override at runtime (so install-time was actually off), but a future `paperclipai run` from a env-less shell would re-enable telemetry. | Onboard's `resolveTelemetryConfig` (`@paperclipai/shared/dist/telemetry/config.js`) only reads env at runtime; it does not write the user's intent back into the persisted config. | Defense-in-depth: after onboard, patch `config.json` → `telemetry.enabled = false`. Also add to project `.envrc`. Upstream fix would be: if onboard sees the disable env vars, write `telemetry.enabled = false` to config too. |
| 2026-05-08 | paperclip | GHSA-gqqj-85qm-8qhf (HIGH, 2026-04-16): paperclip's `codex_local` runtime inherits ChatGPT/OpenAI app connectors and defaults `dangerouslyBypassApprovalsAndSandbox: true`. PoC reported real outbound emails. First patched in `2026.403.0`. | `codex_local` adapter was given a default-bypass posture that, combined with connector-inheritance, lets a single agent silently exfiltrate via Gmail. | Default to `claude_local` adapter (npx mode supports it without skills materialization — `requiresMaterializedRuntimeSkills: false`). If `codex_local` is needed: ensure `~/.codex/` has no stale ChatGPT app connector cache, and explicitly set the agent's `dangerouslyBypassApprovalsAndSandbox: false`. Plan §201 carries the full doctrine. |

## Harness infrastructure

| Date | Component | Failure | Root cause | Fix |
|---|---|---|---|---|
| 2026-04-22→23 | coordinator | multica install never started despite 2 rounds of "派 executor + qa" — silent failure across day boundary | `coordinator.md` had `TeamCreate` as Step 5, AFTER the plan-approval checkpoint. Plan checkpoint = blocking I/O = task termination. Coordinator died before reaching Step 5. Subsequent `Agent({subagent_type: "coordinator"})` calls = fresh short-lived subagents, each dying again at the same checkpoint. SendMessages went to dead inboxes. No error surfaced because nothing checked "is the team alive?" | Moved `TeamCreate` to **Step 0** (mandatory bootstrap before any user-facing work). Added top-of-CLAUDE.md "Bootstrap Protocol" hard rule for any entry point. Added `settings.json` `"agent": "coordinator"` so coordinator is the default. Added `qa-gate.sh` check #6b that warns if `plan.md` files exist but `~/.claude/teams/lab/` doesn't. Added `test.md` runtime acceptance items that exercise team persistence. Reported 5 corresponding skill gaps to harness-design — see `.harness/reports/skill-feedback-harness-design-2026-04-23.md`. |
| 2026-04-23 | coordinator (recovery) | After fix above: spawned coordinator into lab team, its Step 0 immediately failed — "I don't have Agent or TeamCreate tools." | Claude Code platform strips `Agent` and `TeamCreate` from team-spawned agents regardless of frontmatter `tools:` declaration (likely to prevent recursive spawning). The original "coordinator spawns its own teammates" design assumes a tool the coordinator cannot have once spawned into a team. | Reframed responsibility: **team-lead spawns, coordinator dispatches**. Updated `coordinator.md` Step 0 to "verify members; if missing, SendMessage team-lead to spawn." Updated CLAUDE.md Bootstrap Protocol to make team-lead the spawning authority. Added Gap 6 to skill feedback. Found by experiment, confirmed in real-time during this incident's recovery. |

## How to use this log

- After every project install, append rows for anything that surprised you.
- If a failure recurs across projects (e.g. the `~/.zshrc` one), promote it to `patterns.md` as a pattern to watch for proactively.
- Planner must read this file during research — it's the short list of "has this bitten us before?"

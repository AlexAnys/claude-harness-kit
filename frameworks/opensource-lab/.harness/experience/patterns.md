# Patterns

Accumulated learnings from real project installs (quartz / gbrain / hermes-agent).
Every row is traceable to a concrete `projects/<name>/setup-log.md`.

## Install idiom by runtime

| Runtime | Typical install shape | Example | Source |
|---|---|---|---|
| **Node.js + npm** | `git clone → npm i → edit config → npx <cmd> build --serve` | quartz | `projects/quartz/setup-log.md` |
| **Bun** | `bun install → bun link` (NEVER `bun install -g`) + first-run `init`/`doctor` | gbrain | `projects/gbrain/setup-log.md` |
| **Python** | `uv venv --python X.Y → source venv/bin/activate → uv pip install -e ".[all]"` | hermes | `projects/hermes-agent/plan.md` |
| **curl-pipe-bash installer** | Vendor-provided `install.sh` writes to `~/.<tool>/` + symlinks into `~/.local/bin/` | hermes | `projects/hermes-agent/plan.md` |

## Smoke-test ladder (in this order, each is cheap)

1. **Binary on PATH** — `<cmd> --version` returns something
2. **Config sane** — `<cmd> doctor --json` / `<cmd> check` passes (or warns predictably)
3. **Empty init** — `<cmd> init` creates state dir; record exact location
4. **Tiny input** — feed 10-20 files / one URL; watch for error classes, not counts
5. **Real workload** — only after 1-4 pass

This ladder caught all 3 projects' issues early; skipping steps costs hours.

## Secrets injection (standard since 2026-04)

- Bitwarden Secrets Manager (bws) is the single source of truth.
- The `bws` access token itself lives in macOS Keychain (service name: `bws`).
- `~/.zshrc` bootstraps `BWS_ACCESS_TOKEN` from Keychain at interactive-shell start.
- Per-tool wrappers inject secrets at call time via `bws run --project-id <id> -- <tool>`.
- See `projects/gbrain/setup-bws.sh` for the reference bootstrap script.
- **Remap-on-fetch** when the upstream tool expects an env var name different from the secret's name in bws.
- Project IDs: `personal-ai-keys` = `67c4e20c-7f51-4588-9859-b43400693920` (gbrain), `myapp-dev` = `e73ea2c6-8f12-41b6-b592-b3dc000aff50` (primary).

## State-directory conventions

Most projects put runtime state in `~/.<name>/`, NOT in `projects/<name>/`. This is a source of hidden coupling — the lab thinks projects are isolated; they aren't.

| Project | Code lives | State lives | Isolated? |
|---|---|---|---|
| quartz | `projects/quartz/quartz/` | in-tree (`content/`, `public/`) | ✅ yes |
| gbrain | `projects/gbrain/repo/` | `~/.gbrain/` (PGLite 39MB+) | ❌ global |
| hermes | `~/.hermes/hermes-agent/` | `~/.hermes/` | ❌ global (code + state) |

**Rule**: record state location in each `setup-log.md` under a `State Locations` section. Backup and uninstall must reference this explicitly.

## Port allocation

Projects with web servers should reserve a port. See `.harness/ports.tsv`.

| Project | Default port | Reserved in lab? |
|---|---|---|
| quartz dev | 8080 | yes (default) |
| quartz Caddy | 8443 | yes |
| gbrain MCP | none (stdio) | n/a |
| hermes gateway | (not launched) | reserve if used |

New projects MUST claim a port in `ports.tsv` before starting a server; no overlap.

## Bash-tool vs interactive-shell gotcha (ALWAYS hits)

`~/.zshrc` is NOT sourced in Bash-tool subshells. Anything that relies on aliases, functions, or exports defined there will silently fail. Workarounds:

- Load from Keychain inline: `export BWS_ACCESS_TOKEN="$(security find-generic-password -a "$(whoami)" -s "bws" -w 2>/dev/null)"`
- Use `command <name>` to bypass shell-function wrappers
- When testing, verify the env is what the Bash tool sees, not what a login shell sees

Record this in `.harness/experience/failures.md` every time a new project trips over it.

## Content-import failure classes (generalizable)

Observed in gbrain import of 158-file Chinese vault:

| Class | Cause | Fix |
|---|---|---|
| Empty slug | non-ASCII filenames slugify to `""` | rename or patch slugify to fall back to UUID |
| Path traversal | `/` or `..` in title | sanitize before slug |
| Encoding | BOM, CRLF | normalize at ingest |

Any project that ingests user files should be tested with: ASCII-only, CJK, emoji, space-in-name, `../`, empty file, 10MB file. Write these test cases once per ingest-capable project.

## Config-file styles

| Style | Used by | Edit ceremony |
|---|---|---|
| `.env` (KEY=VALUE) | hermes | easy, merges cleanly |
| YAML | hermes `config.yaml` | watch indentation |
| TypeScript (`quartz.config.ts`) | quartz | re-runs TS on every build |
| JSON | generic | no comments, strict |
| CLI-managed (`<cmd> config set`) | hermes, gbrain (partial) | safest; reaches into secrets |

Prefer CLI-managed > .env > YAML > JSON > TS-config, when the choice exists.

## Verification that caught real bugs

- **`curl -s localhost:8080 | head -20`** caught Quartz baseUrl malformation
- **`gbrain doctor --json | jq '.checks[] | select(.status!="ok")'`** caught bws injection missing
- **`hermes doctor`** (planned) is the closest to a standard — any tool with a `doctor` subcommand is a good citizen; note it in the plan

## Project-type shapes (for future scout + comparator)

Three shapes seen so far:

1. **Static site generator** (Quartz) — input: markdown, output: HTML, verify: browser
2. **Headless service + CLI** (GBrain) — input: markdown/API, output: queries, verify: CLI + maybe MCP
3. **Interactive agent / TUI** (Hermes) — input: chat, output: actions, verify: manual interaction + TUI screenshot

These three map to three different QA strategies. Don't let the "verify with curl" habit from SSGs leak into agent/TUI verification.

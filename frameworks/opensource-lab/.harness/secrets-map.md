# Secrets Map

Single-page view of which lab project touches which bws secret. Cross-reference to each project's `data-touched.md`.

## bws projects in use

| bws project name | UUID | Used by | Key rotation policy |
|---|---|---|---|
| `personal-ai-keys` | `67c4e20c-7f51-4588-9859-b43400693920` | gbrain, future AI integrations | rotate yearly + on suspicion |
| `myapp-dev` | `e73ea2c6-8f12-41b6-b592-b3dc000aff50` | primary dev (per CLAUDE.md global) | per-project policy |

## Bootstrap

The bws token itself lives in macOS Keychain (`service=bws`), loaded into `BWS_ACCESS_TOKEN` by `~/.zshrc`.

For Bash-tool subshells that don't source `~/.zshrc`, load inline:
```bash
export BWS_ACCESS_TOKEN="$(security find-generic-password -a "$(whoami)" -s "bws" -w 2>/dev/null)"
```

## Secrets × projects matrix

| Secret | bws project | Used by | Last verified rotated | Notes |
|---|---|---|---|---|
| `OPENAI_API_KEY` | `personal-ai-keys` | gbrain (embeddings), future | 2026-04-22 (created) | **Rotate:** appeared in prior transcript — schedule rotation |
| `ANTHROPIC_API_KEY` | `personal-ai-keys` | gbrain (query expansion, optional), future | — | optional |

## How a project adopts a secret

1. Planner lists it in `projects/<name>/data-touched.md`.
2. Executor checks bws: is secret already in a project we own? → reuse, don't duplicate.
3. If new: `bws secret create <name> <value> <project-uuid>`.
4. Tool invocation wraps in `bws run --project-id <uuid> -- <cmd>`.
5. Append row here.

## Rules

- **Never** paste a secret into chat, plan.md, setup-log.md, or any lab file.
- **Never** write a secret into `~/.zshrc` as a literal — only the bootstrap line that reads Keychain.
- **Single source**: if a secret is migrated from Keychain to bws, delete the Keychain copy after round-trip verification (see `projects/gbrain/setup-bws.sh`).
- **Rotation schedule**: maintain a reverify entry for any secret >180 days old. Curator's audit routine surfaces these.
- **Scope by blast-radius**: grouping `personal-ai-keys` as one project is fine for same-class secrets. Sensitive / different-trust-level secrets get their own bws project.

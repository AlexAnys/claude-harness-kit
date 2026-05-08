# Open Source Lab Registry

Single source of truth for lab lifecycle. Every project here has a folder under `projects/` (or `projects/_archive/` if archived). Stop hook warns if this file drifts from disk.

**Lifecycle**: `scouting` → `planning` → `building` → `installed` → `adopted` → `deprecated` → `archived`

## Active

| # | Project | Repo | Category | Lifecycle | Installed | Last verified | Playbook | Scorecard | Port | Notes |
|---|---------|------|----------|-----------|-----------|---------------|----------|-----------|------|-------|
| _ | _none yet_ | | | | | | | | | |

## Archived

_(none yet — see `projects/_archive/` if populated)_

## Scouting in progress

_(none — see `projects/_scouting/` for category-level candidate lists)_

---

## How to add a row (example shapes)

After your first install, add a row using one of the playbook shapes from `.harness/experience/playbooks.md`. Examples:

```markdown
| 1 | <your-ssg-project>     | <github-owner>/<repo> | Digital Garden / SSG     | installed | 2026-MM-DD | 2026-MM-DD | A (Node SSG)            | see `projects/<name>/qa-report.md` | 8080      | brief notes — what's installed, where state lives |
| 2 | <your-bun-cli-project> | <github-owner>/<repo> | Agent Memory / RAG       | installed | 2026-MM-DD | 2026-MM-DD | B (Bun CLI + local DB)  | see `projects/<name>/qa-report.md` | —         | brief notes — secrets in bws `<bws-project>`, state in `~/.<name>/` |
| 3 | <your-python-tui>      | <github-owner>/<repo> | AI agent / TUI           | planning  | —          | —          | C (Python uv)           | —                                  | —         | Plan drafted, Python pin noted, not yet installed |
```

Keep notes short. Detail belongs in `projects/<name>/setup-log.md`.

## Schema

- **Lifecycle**:
  - `scouting` — under `_scouting/`, choosing among candidates
  - `planning` — plan.md exists, not yet installed
  - `building` — for build-from-scratch projects (Playbook E shape). Scaffold + Phase 0 spike in progress. Transition to `installed` on Phase 0 PASS + QA PASS + user approval.
  - `installed` — working in lab, re-verify monthly
  - `adopted` — used in daily workflow, re-verify weekly
  - `deprecated` — flagged, 30-day archive countdown
  - `archived` — moved to `projects/_archive/`, read-only
- **Playbook**: A / B / C / D / E / custom — see `.harness/experience/playbooks.md`
- **Port**: space-separated list; must match `.harness/ports.tsv`
- **Last verified**: YYYY-MM-DD of most recent @qa or @curator re-verify pass

## Update rules

- **@coordinator** adds rows after install; updates lifecycle on promotion.
- **@executor** flips `planning → building` at scaffold start (build-from-scratch projects only).
- **@coordinator** flips `building → installed` after Phase 0 PASS + QA PASS + user approval.
- **@curator** updates `Last verified` on each re-verify pass.
- **@scout** does NOT add rows here — scouting candidates live under `_scouting/`.
- **Stop hook** warns if any `projects/<name>/` folder is missing from the Active or Archived tables.

# Runtimes

Toolchain reality across installed projects. Updated after every install.

## System baseline (record this on first lab use)

| Tool | Version | Path | Installed via |
|---|---|---|---|
| node | (record) | `/opt/homebrew/bin/node` (typical) | Homebrew |
| npm | (record) | (alongside node) | Homebrew |
| bun | (record) | `/opt/homebrew/bin/bun` (typical) | Homebrew |
| python3 | system | `/usr/bin/python3` (typical) | macOS |
| uv | (on demand) | `~/.local/bin/uv` | astral install script |
| git | (record) | `/usr/bin/git` (typical) | Xcode CLT |
| bws | (record) | `~/bin/bws` (typical) | brew (bitwarden/tap/bws) |

> Replace `(record)` with actual `<tool> --version` output on your machine. Re-record after `brew upgrade`.

## Per-project pinned requirements

| Project | Runtime | Version constraint | Notes |
|---|---|---|---|
| `<your-node-ssg-project>` | Node | v22+ | example: System v25 fine |
| `<your-bun-cli-project>` | Bun | any recent (1.x) | `bun link`, NOT `bun install -g` |
| `<your-python-tui-project>` | Python | hard pin to a specific minor (e.g. 3.11) | uv downloads pinned version automatically |
| `<your-python-tui-project>` | Node | v22 LTS (for Playwright, if used) | vendor installer often puts a private Node under `~/.<tool>/node/` so it can differ from system Node |

> Replace placeholders with your installed projects. Each project's hard pins should also live in its own `.tool-versions` file (mise / asdf format).

## Risk: system Node version drift

Homebrew will one day ship Node v26/v27. Some projects pin `<= vNN`. Without per-project isolation (`.tool-versions`), `brew upgrade` can break multiple projects at once.

**Mitigation plan**: each project with a version constraint writes `projects/<name>/.tool-versions`. Executor runs commands from inside that directory so the constraint activates automatically — if mise/asdf is installed.

## Install-time quirks, per runtime

### Node / npm
- `npm audit` noise is common; log it but don't fix for local dev.
- `npx <cmd>` re-downloads on every invocation unless the project has a local bin.

### Bun
- `~/.bun/bin` is where `bun link` lands symlinks — make sure PATH picks it up.
- Bash-tool subshells: may not have `~/.bun/bin` on PATH. Prepend explicitly if needed.
- Never `bun install -g` for anything with postinstall hooks (migrations, symlinks).

### Python / uv
- Always `uv venv` inside the project dir; never install into system Python.
- `.[all]` installs every extra — can be slow (~minutes) but gives full functionality.
- uv is self-updating; record its version once per session, don't fight it.

### curl-pipe-bash installers
- Always `cat` (or at least `curl | tee /tmp/install.sh && less /tmp/install.sh`) before piping to bash for any new vendor.
- Installers commonly assume `~/.local/bin` is on PATH. Verify.
- Track what directories the installer creates — you'll need them for uninstall.

## Reported by `--version` vs actual

Trust `<cmd> --version` over human documentation. Tools lie about themselves in READMEs more than in `--version`.

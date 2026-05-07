# Playbooks — 5 种典型 OSS 项目的安装范式

> Executor 接到 plan.md 后第 1 件事：在这里找匹配的 playbook。匹配命中 → 按范式跑；不命中 → first-encounter 模式 + 写新 playbook 草稿。
>
> 目标：把"怎么装一个 X 类型的项目"从经验沉淀成规程，让重复工具不再每次摸索。

---

## Playbook A — Node 静态站点 / SSG（Astro / VitePress / Eleventy 类）

**特征**：
- 顶层有 `package.json` + `astro.config.*` / `.vitepress/config.*` / `.eleventy.js`
- README 出现 "static site" / "SSG" / "blog framework" 字样
- 输出目录 `dist/` / `_site/` / `.vitepress/dist/`

**安装步骤**：
1. `mise use node@<.nvmrc 指定>`（或 LTS）
2. `npm ci`（**禁用** `npm install`，避免 lockfile 漂移）
3. **如带原生模块**：`npm rebuild`（套 P2）
4. `npm run build` 验证构建
5. `npm run dev` / `npm run preview`，监听 `127.0.0.1:<sandbox 端口>`

**已知坑**：
- sharp / image 类原生模块切版必踩（P2）
- `dev` 模式默认监听 `0.0.0.0`，要改

**卸载范式**：
```bash
rm -rf ~/lab-sandbox/<tool>
mise current node    # 验证全局未变
```

---

## Playbook B — Bun 写的 CLI 框架

**特征**：
- 顶层有 `package.json` + `"engines": {"bun": ">=1.x"}`
- README 强调 "Bun-first" / "no Node required"
- `bunfig.toml` 存在

**安装步骤**：
1. `mise use bun@<指定版本>`（不要全局 `bun install`）
2. `bun install`
3. `bun run <example>` 验证

**已知坑**：
- bun 与 node ESM 在 monorepo 行为差异
- 部分 npm 包带 native binary 但只标 node，bun 兼容层会告警但不报错——容易被忽略
- 配置文件路径默认 `~/.<tool>rc`，**违反 sandbox**——qa-report Isolation 必扣分

**卸载范式**：
```bash
rm -rf ~/lab-sandbox/<tool>
ls ~/.<tool>rc.*    # 必须不存在；setup-log 创建过则手动删
mise list bun       # 验证全局未变
```

---

## Playbook C — Python TUI（Textual / Rich / Click 类）

**特征**：
- 顶层有 `pyproject.toml` 或 `setup.py`
- 依赖含 `textual` / `rich` / `prompt-toolkit`
- README 截图是终端 UI

**安装步骤**：
1. `python -m venv .venv && source .venv/bin/activate`（不用 `pip --user`）
2. `pip install -e .` 或 `pip install -r requirements.txt`
3. **如有 lockfile**：用 `uv sync` / `poetry install` 替代 pip 求确定性
4. `python -m <module>` 启动

**已知坑**：
- macOS terminal 默认 `TERM=xterm-256color`，部分 TUI 需要 `tmux-256color` 才能渲染颜色
- pyproject `[project.scripts]` 装的命令位于 `.venv/bin/`，不在 PATH 直到 activate

**卸载范式**：
```bash
deactivate 2>/dev/null
rm -rf ~/lab-sandbox/<tool>     # 含 .venv，整体删
which <tool-cmd>                # 应无输出
```

---

## Playbook D — Docker Compose 单体服务

**特征**：
- 顶层 `docker-compose.yml` 或 `compose.yaml`
- README 写 `docker compose up`
- 多容器协作（app + db + cache 类）

**安装步骤**：
1. 检查 compose 文件 `version` / `services.*.image`
2. **改 ports 段**：所有 `0.0.0.0:port` → `127.0.0.1:<sandbox 端口>:<container 端口>`
3. **如涉及 ML / ONNX**：build 段 `--platform linux/<arm64|amd64>`（套 P3）
4. `docker compose up -d`
5. `docker compose ps` 全 healthy
6. 跑功能 smoke test

**已知坑**：
- ports 默认 `0.0.0.0` 是 dev 默认，违反隔离
- ONNX / 向量模型类必踩 platform（P3）
- named volume 不在 `volumes:` 段定义会被 `down -v` 漏掉（F-2026-05-06-B）

**卸载范式**：
```bash
cd ~/lab-sandbox/<tool>
docker compose down -v
# **必查**：named external volumes
docker volume ls | grep <tool>     # 全删
docker images | grep <tool>        # docker rmi
rm -rf ~/lab-sandbox/<tool>
```

**checklist 待补**（见 health_2026-05-07.md 建议）：
- [ ] 列出所有 `volumes:` 段引用的 named external，逐个 `docker volume rm`

---

## Playbook E — Build-from-scratch（Rust / Go / 其它）

**特征**：
- 顶层 `Cargo.toml` / `go.mod` / `Makefile` / `Dockerfile`
- 没现成 compose / 包管理器一键安装
- README 写 "build from source"

**安装步骤**：
1. **先看 Dockerfile**：80% 的 Rust / Go 项目能套 docker build 路径，避免污染本机
2. 没 Dockerfile：用 `mise` 装对应 toolchain（rust@stable / go@1.22）
3. `cargo build --release` / `go build -o ./bin/<tool>`
4. **检查 cargo registry / go module proxy 健康**（F-2026-05-05 BazVault 提醒）
5. 跑 binary，监听 `127.0.0.1:<sandbox 端口>`

**已知坑**：
- cargo index 久未刷新 → build 卡死无错误（BazVault 案例）
- Go private module 需要 `GOPRIVATE` 或 `GONOSUMCHECK`，公开 OSS 一般不需要
- Dockerfile 的 platform 默认值（P3）

**卸载范式**：
```bash
rm -rf ~/lab-sandbox/<tool>
# 如装了 toolchain：
mise list rust   # 验证全局未变
# 如 build 出了二进制并 install 到 /usr/local：
ls /usr/local/bin/<tool>    # **不应**有；如果有，setup 阶段就违反隔离
```

---

## 选 playbook 的快速决策树

```
顶层有 docker-compose.yml？
├── 是 → playbook D
└── 否
    ├── package.json + bun？     → B
    ├── package.json + node SSG？ → A
    ├── pyproject.toml / setup.py？ → C
    ├── Cargo.toml / go.mod / Makefile？ → E
    └── 都没？ → first-encounter，写新 playbook 草稿
```

## 何时新增 playbook

- 同一 first-encounter 类型出现 3 次（如 Go binary 已 2 次，下次升）
- 现有 playbook 里"已知坑"段超过 6 条 → 拆分为更细 playbook

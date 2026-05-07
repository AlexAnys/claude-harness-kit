# Failures（低级学习）

> 单次故障的事实记录。**自动累积**——Executor / Monitor 发现新故障即追加。同类 ≥ 3 次后升级到 patterns.md。

## 2026-04-29 — GlimmerFmt sharp 编译失败

**症状**：
```
$ npm install
gyp ERR! find Python
gyp ERR! stack Error: dlopen failed: incompatible architecture
gyp ERR! At Object.<anonymous> (.../sharp/build/Release/sharp.node)
```
工作目录 `~/lab-sandbox/glimmerfmt`，node 24.0.1（mise 切版后）。

**根因**：
`sharp` 在 mise 之前的 node 22 环境装好；切到 node 24 触发原生模块 ABI 不兼容。`node_modules/sharp/build` 还是 22 的产物。

**修复**：
```
rm -rf node_modules
npm ci
npm rebuild sharp --update-binary
```

**触发条件**：
任何带原生 binary 的 npm 包，在切 node major 版本后未 rebuild。

**追溯**：
`projects/glimmerfmt/setup-log.md`，时间戳 2026-04-29T11:03:42Z。

**类别**：依赖（→ 已升级到 P2）

---

## 2026-05-05 — BazVault cargo build 卡 90 分钟

**症状**：
`cargo build --release` 在依赖 `tokio-rustls` 这一步卡了 90 分钟，无错误也无进度。

**根因**：
本机 cargo registry index 老旧（上次更新 2026-01）。`cargo build` 默认会刷新 index，对一万级 crate 拉取慢。**不是 BazVault 的问题**，是环境差异。

**修复**：
```
cargo install cargo-quickinstall   # 略
# 或更直接：
cargo build --offline   # 失败说明确实需要拉
# 实际方案：把 cargo registry 切到 USTC mirror
```

**触发条件**：
任何 Rust 工具 + 长时间未刷新 cargo index 的本机环境。

**追溯**：
`projects/bazvault/setup-log.md`（未在本 demo 演示），时间戳 2026-05-05T09:48:00Z。

**类别**：环境差异

---

## 2026-05-05 — BarCLI --help 输出 [Object object]

**症状**：
```
$ bun run examples/hello.ts --help
Usage: hello [Object object]

Commands:
  greet     [Object object]
```

**根因**：
BarCLI 1.3.0-rc.4 自动生成 help 文本时，子命令 `description` 字段如未在 `~/.barclirc.toml` 提供 `defaultCommand`，会渲染对象的 `toString()` 而不是友好字符串。源码 `src/help.ts:142` 缺 fallback。

**修复**：
临时 workaround：在 `.barclirc.toml` 显式写 `defaultCommand = "greet"`。
长期：等上游 patch（已开 issue #91）。

**触发条件**：
BarCLI < 1.3.0 final + `~/.barclirc.toml` 不含 `defaultCommand` 字段。

**追溯**：
`projects/barcli/qa-report.md` 的 F-2026-05-05-A，commit `c01abf3` 。

**类别**：API 变更（RC 阶段不稳）

---

## 2026-05-06 — FooSearch ONNX platform 不兼容

**症状**：
```
docker run --rm foosearch:7af3c19
# Error: failed to load model 'msmarco-distilbert-tas-b':
#   onnxruntime.capi.onnxruntime_pybind11_state.NoSuchFile:
#   /app/models/msmarco-distilbert-tas-b/model.onnx not found
```
后续诊断显示问题不是 path，而是 platform——上游 Dockerfile 默认 `--platform linux/amd64`，amd64 ONNX 模型与 arm64 runtime 不匹配，runtime 报"找不到"实际是"找到了但 ABI 错"。

**根因**：
Dockerfile 默认 platform 与 host 架构不匹配。M3 Pro 上 buildx 会"成功"地构出 amd64 镜像，运行时崩。

**修复**：
```
docker buildx build --platform linux/arm64 -t foosearch:7af3c19 .
```

**触发条件**：
任何 ONNX 模型嵌入 docker 镜像的 ML 工具，在 M 系列 Mac 上不显式指定 `--platform linux/arm64`。

**追溯**：
`projects/foosearch/setup-log.md` 21:28 节点。已升级 patterns P3。

**类别**：环境差异（→ P3）

---

## 2026-05-06 — FooSearch 卸载漏 modelcache volume

**症状**：
按 plan.md 卸载段执行 `docker compose down -v` 后 sandbox 磁盘只回收了 1.1 GB，期望应回收 1.6 GB。
```
$ docker volume ls | grep foosearch
local     foosearch_modelcache
```
named volume `foosearch_modelcache` 没被清。

**根因**：
`docker compose down -v` 只清匿名 volume + compose 顶层 `volumes:` 段定义的。`foosearch_modelcache` 是社区 compose 模板里 named external 引用，没纳入 down 清理范围。

**修复**：
```
docker volume rm foosearch_modelcache
```
长期：plan.md 卸载段已加这条命令。Monitor 在 Reversibility 维度扣 2 分。

**触发条件**：
docker compose 用 named external volume + plan.md 模板未列。

**追溯**：
`projects/foosearch/qa-report.md` F-2026-05-06-B，setup-log 21:45 节点。

**类别**：配置（→ playbook E 待加 checklist）

---

（在这下面追加新 failures。同类 ≥ 3 次后考虑升级到 patterns.md）

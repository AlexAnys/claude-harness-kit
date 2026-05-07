# Plan：BarCLI 1.3.0-rc.4

> Coordinator 出品。本工具为第二个示例，记录从简（FooSearch 已演示完整模板）。

## 验收目标
跑通"用 BarCLI 写一个 hello world 子命令 + 自动生成 --help" 的完整链路，拿到 8 维评分依据。

## Pipeline 步骤

| # | 步骤 | 期望结果 |
|---|---|---|
| 1 | clone @ commit `c01abf3`，checkout 1.3.0-rc.4 tag | 干净 |
| 2 | playbook B（Bun CLI） | bun install 成功 |
| 3 | 跑 `bun run examples/hello.ts greet --name=Lab` | 输出预期字符串 |
| 4 | 跑 `bun run examples/hello.ts --help` | 自动生成的 help 文本 |
| 5 | 测 `--config ~/.barclirc.toml` 加载 | 读到样例配置 |
| 6 | 卸载验证 | sandbox 干净 |

## 已知风险点

- 1.3.0-rc.4 是 release candidate，README 标注 "API may change before 1.3.0 final"
- bun 版本要求 ≥ 1.2.0；本机 1.1.34 → 需用 mise 临时切版本（不污染全局）
- 上一周 GlimmerFmt 暴露了 BarCLI 的依赖 collision（issue #88），需关注

## 卸载命令（OSS Lab 硬规则）

```bash
# 1. 删 sandbox 副本
rm -rf ~/lab-sandbox/barcli

# 2. 关 mise shim
mise unuse bun@1.2.7 --cd ~/lab-sandbox/barcli  # 已删目录，仅记录
mise list bun                                    # 验证全局未变

# 3. 验证残留
which bun                                        # 应回到全局 1.1.34
ls ~/.barclirc.toml                              # 应不存在（如果 step 5 用了，setup-log 必须删）
```

**回滚验证**：`mise list bun` 输出与安装前一致；全局 `bun --version` 不变。

## Out of scope

- BarCLI 与其它工具（GlimmerFmt）的集成 → 单工具 PASS 后再议
- 性能 / 启动时间压测 → 进 active 后另立项

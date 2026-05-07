# Plan：FooSearch v0.14.2

> Coordinator 出品。Executor 据此执行，不重写。

## 验收目标
- 在 sandbox 跑通"插入文档 → 混合搜索 → 返回 top-5"完整闭环
- 拿到 8 维评分所需事实：实际安装时间、内存峰值、首次索引耗时、错误样本、卸载后是否清空

## Pipeline 步骤

| # | 步骤 | 期望结果 |
|---|---|---|
| 1 | clone repo @ commit `7af3c19` | 工作树干净 |
| 2 | 选 playbook | playbook D（Docker Compose）首选；如官方未提供 compose，回退 playbook E |
| 3 | 启动服务 | `:10081` 健康检查 200 |
| 4 | 灌入 50 条样本文档 | 索引完成日志可见 |
| 5 | 跑 5 条混合查询 | top-5 相关性主观可接受 |
| 6 | 记内存 / CPU 峰值 | 通过 `docker stats` 截图入 setup-log |
| 7 | 执行卸载 | 见下段 |

## 已知风险点（Coordinator 标）

- 上游 README 声称无 Docker，需在 setup-log 里说明用了哪种 compose 文件（可能是 community 维护的）
- ONNX Apple Silicon issue（failures.md F2）：要求 Executor 第一步先验证 platform string 是 `linux/arm64`
- 端口 10081 已分给 GlimmerFmt 的 dev 服务，本次用 10082

## 数据样本

`samples/foosearch/docs.jsonl`（50 条）使用合成数据集（合成的产品描述 + 评论）。**不要**用真实业务数据。

## 验证 checklist（Executor 自检）

- [ ] 容器以 `127.0.0.1:10082` 监听（不是 0.0.0.0）
- [ ] `docker compose ps` 全 healthy
- [ ] 5 条查询都拿到 ≥ 3 条结果
- [ ] 索引目录大小 < 200 MB（合理性）
- [ ] 关停后 volume 删除前后磁盘差对得上

## 卸载命令（OSS Lab 硬规则）

```bash
# 1. 停服务并删 volume
cd ~/lab-sandbox/foosearch
docker compose down -v

# 2. 删工作目录
rm -rf ~/lab-sandbox/foosearch

# 3. 验证残留
docker images | grep foosearch        # 应无输出
docker volume ls | grep foosearch     # 应无输出
lsof -i :10082                        # 应无输出

# 4. 释放端口注册
# 编辑 .harness/runs/foosearch_r1.md，把端口 10082 标 released
```

**回滚验证**：上述 4 步后 sandbox 总磁盘占用应回到 baseline ±5 MB。

## Out of scope

- 性能压测（latency P99 之类）→ 进 active 后另立项
- 接生产数据 → 需安全审查
- 与 GlimmerFmt 集成 → 看完单工具再说

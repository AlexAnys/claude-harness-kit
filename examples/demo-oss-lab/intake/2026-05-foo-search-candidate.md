# 候选：FooSearch

**来源**：HN 2026-05-04 头条 "Show HN: FooSearch — hybrid BM25+vector search you self-host in 2 minutes"
**Repo**：github.com/foo-labs/foosearch（合成）
**Star**：4.2k（48h 内 +1.1k）
**最近 commit**：`7af3c19`（2026-05-03）
**License**：Apache-2.0

## 一句话定位
自托管混合搜索引擎：把文档塞进去，BM25 + 向量两条召回路径合并 rerank。声称 5 分钟跑起来。

## 我们为什么看它
- Lab 内部知识库正在评估搜索方案，PineLog 已 active 但只解决日志一类
- 对"混合搜索"这个 pattern 想拿到 first-hand 安装成本数据
- README 看起来很认真，benchmark 表格做得像那么回事

## 候选风险
- 4.2k star 但首版只有 7 周历史，trending 红利快速衰减期
- 依赖 ONNX runtime，Mac M 系列经常踩坑（见 failures.md F2）
- 无 Docker 镜像（ironic：声称 5 分钟跑起来）

## 建议 plan owner
Coordinator → 走 playbook D（Docker Compose）或 E（build-from-scratch）二选一

## 期待产出
- 安装是否 ≤ 30 分钟
- 内存占用（声称 600 MB，实测多少）
- 卸载是否真的可逆（向量索引文件是否清干净）

# Setup log：FooSearch

> Executor 出品。Plan 见 `plan.md`。**所有命令在 sandbox 里复现过，时间戳真实。**（合成数据，演示用。）

**用了哪个 playbook**：playbook D（Docker Compose），但 fallback 到 playbook E 一次（见 step 2）。

## 环境

- Host：macOS 15.3 / M3 Pro
- Docker：28.0.1
- 工作目录：`~/lab-sandbox/foosearch/`
- 端口：10082（10081 已占用，见 plan.md）

## 时间线

### 21:14 — clone
```
git clone https://github.com/foo-labs/foosearch.git
git checkout 7af3c19
```
工作树干净，11.4 MB。

### 21:16 — 检查 playbook D 前提
```
ls docker-compose.yml
# ls: docker-compose.yml: No such file or directory
```
确认 plan.md 提到的"上游不提供 compose"。Fallback playbook E（build-from-scratch）。

### 21:18 — playbook E 第 1 步：读 Dockerfile
官方 `Dockerfile` 默认 `--platform linux/amd64`，按 failures.md F2 提示，必须改成 `linux/arm64` 才能避开 ONNX 兼容崩。改 build 命令。

### 21:21 — 构建镜像
```
docker buildx build --platform linux/arm64 -t foosearch:7af3c19 .
```
首次构建 6 分 38 秒。镜像大小 1.42 GB（README 声称 600 MB，**事实上是运行时内存，镜像本身大**——记录给 patterns.md 候选）。

### 21:28 — 第一次启动失败
```
docker run --rm -p 127.0.0.1:10082:8080 foosearch:7af3c19
# Error: failed to load model 'msmarco-distilbert-tas-b':
#   onnxruntime.capi.onnxruntime_pybind11_state.NoSuchFile:
#   /app/models/msmarco-distilbert-tas-b/model.onnx not found
```
原因：模型不在镜像里，需启动时下载。需要 `-v $PWD/models:/app/models` 挂载持久卷。修。

### 21:31 — 第二次启动
```
docker run --rm \
  -p 127.0.0.1:10082:8080 \
  -v $PWD/models:/app/models \
  -v $PWD/data:/app/data \
  foosearch:7af3c19
```
首次启动下载模型 4 分 02 秒（~480 MB）。Healthcheck 200 出现在 21:35:42。

### 21:36 — 灌入样本
```
curl -X POST http://127.0.0.1:10082/v1/index \
  -H 'Content-Type: application/json' \
  --data-binary @samples/docs.jsonl
# {"indexed":50,"took_ms":71840}
```
50 条文档索引耗时 1 分 11 秒。**比预期慢**，验证 plan.md "首次索引可能慢" 假设。

### 21:38 — 跑 5 条查询
```
for q in "wireless earbuds" "battery life" "warranty refund" "shipping international" "apple m chip"; do
  curl -s -G --data-urlencode "q=$q" http://127.0.0.1:10082/v1/search
done
```
全部返回 ≥ 3 条结果。relevance 主观打 7/10（"warranty refund" 把无关的 SLA 文档排第一）。

### 21:43 — 资源占用
```
docker stats --no-stream
# CONTAINER       CPU %   MEM USAGE / LIMIT
# foosearch       2.3%    742MiB / 7.66GiB
```
内存 742 MB，比 README 声称的 600 MB 高 24%。索引目录 113 MB，合理。

### 21:45 — 执行卸载
按 plan.md 卸载段操作。`docker volume ls | grep foosearch` 出现 1 条遗留：`foosearch_modelcache`。**plan.md 漏了**。手动 `docker volume rm foosearch_modelcache`，记到 failures.md。

### 21:47 — 卸载验证
sandbox 磁盘 baseline 22.1 GB → 卸载后 22.1 GB，匹配。

## 总用时
33 分钟（含 fallback 与一次 retry）。比 plan 期望的 30 分钟略超。

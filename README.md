# crossopt-backend-trading

> CrossOpt 低延迟交易内核（Go）
> 对标 PDF 章节：4.1 #2、4.2.1 #1、4.3 #1、5.1
> 上游文档：[CrossOpt/docs/10-核心子系统技术方案.md](https://github.com/mli2025/CrossOpt/blob/main/docs/10-%E6%A0%B8%E5%BF%83%E5%AD%90%E7%B3%BB%E7%BB%9F%E6%8A%80%E6%9C%AF%E6%96%B9%E6%A1%88.md) 第二章

---

## 一、本仓库定位

Go 语言开发的低延迟交易内核，负责：

| 服务 | 职责 |
|---|---|
| matchengine | 内部订单簿、虚拟撮合（仅用于风控前置与状态管理，真撮合在交易所） |
| ordermanager | 订单生命周期、状态机、幂等 |
| marketgateway | 对接交易所/券商行情源、TCP 长连接、行情解析 + 推送 |
| tradegateway | 对接券商交易通道、TCP 报盘 |
| riskgateway | 下单前置内存风控校验 |

设计模式：**Disruptor 风格无锁队列 + 单生产者多消费者**。详见 [ADR-006](https://github.com/mli2025/CrossOpt/blob/main/docs/adr/ADR-006-%E6%92%AE%E5%90%88%E5%86%85%E6%A0%B8%E8%87%AA%E7%A0%94Go-Disruptor%E6%A8%A1%E5%BC%8F.md)。

---

## 二、目录结构

```
crossopt-backend-trading/
├── cmd/
│   ├── matchengine/main.go
│   ├── ordermanager/main.go
│   ├── marketgateway/main.go
│   ├── tradegateway/main.go
│   └── riskgateway/main.go
├── internal/
│   ├── orderbook/
│   ├── matcher/
│   ├── position/
│   ├── market/
│   ├── broker/         # 券商通道适配（按券商一个子包）
│   ├── disruptor/      # 无锁队列
│   ├── domain/
│   ├── repository/     # Redis / MySQL / TDengine
│   ├── observability/  # metrics, tracing, logging
│   └── config/
├── pkg/                # 可对外的工具包
├── deployments/
│   ├── Dockerfile.matchengine
│   ├── Dockerfile.ordermanager
│   ├── Dockerfile.marketgateway
│   ├── Dockerfile.tradegateway
│   └── k8s/            # K8s manifest / Helm Chart
├── docs/
│   └── 对标说明.md
├── go.mod
├── go.sum
├── Makefile
├── .golangci.yml
├── .github/workflows/
└── README.md
```

---

## 三、技术栈

- Go 1.22.x
- gRPC-Go + Protobuf（与 service-trade 通信）
- zap（日志）
- viper（配置）
- prometheus client_golang
- go-redis v9.5
- go-sql-driver/mysql
- rocketmq-client-go v2.1
- 内部 contracts：`github.com/mli2025/crossopt-contracts/go`

详细版本见上游 [04-技术栈锁定清单](https://github.com/mli2025/CrossOpt/blob/main/docs/04-%E6%8A%80%E6%9C%AF%E6%A0%88%E9%94%81%E5%AE%9A%E6%B8%85%E5%8D%95.md)。

---

## 四、性能目标（对标 PDF 7.2）

| 指标 | 目标 |
|---|---|
| 订单处理延迟 | P99 < 50ms（端到端） |
| 内部单 Pipeline 吞吐 | ≥ 100k TPS |
| 行情推送延迟 | P99 < 50ms |
| 主备切换 | < 1s |

---

## 五、运行方式（开发）

```
make build
make test
./bin/matchengine -config configs/dev.yaml
```

Docker：

```
docker build -f deployments/Dockerfile.matchengine -t crossopt-matchengine:dev .
docker run --rm -p 5051:5051 crossopt-matchengine:dev
```

---

## 六、CI / CD

- `.github/workflows/ci.yml`：lint (golangci-lint) + 单元测试 + 构建
- `.github/workflows/release.yml`：tag 后构建镜像推 Harbor
- `.github/workflows/security.yml`：Trivy CVE 扫描

---

## 七、与上游文档的对应

- 设计：[10-核心子系统技术方案](https://github.com/mli2025/CrossOpt/blob/main/docs/10-%E6%A0%B8%E5%BF%83%E5%AD%90%E7%B3%BB%E7%BB%9F%E6%8A%80%E6%9C%AF%E6%96%B9%E6%A1%88.md) 第二章
- 微服务边界：[09-微服务详细设计](https://github.com/mli2025/CrossOpt/blob/main/docs/09-%E5%BE%AE%E6%9C%8D%E5%8A%A1%E8%AF%A6%E7%BB%86%E8%AE%BE%E8%AE%A1.md)
- 协议：[08-API与协议规范](https://github.com/mli2025/CrossOpt/blob/main/docs/08-API%E4%B8%8E%E5%8D%8F%E8%AE%AE%E8%A7%84%E8%8C%83.md) 第六/七节
- ADR：[ADR-006](https://github.com/mli2025/CrossOpt/blob/main/docs/adr/ADR-006-%E6%92%AE%E5%90%88%E5%86%85%E6%A0%B8%E8%87%AA%E7%A0%94Go-Disruptor%E6%A8%A1%E5%BC%8F.md)

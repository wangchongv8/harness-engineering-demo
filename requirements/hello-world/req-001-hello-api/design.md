# 设计文档：Hello API

## 需求追溯

| 需求条目 | 设计决策 | 状态 |
|---------|---------|------|
| REQ-HELLO-001 | hello-service 使用 net/http，端口 8080 | 待实现 |
| REQ-GREET-001 | greet-service 调用 hello-service，端口 8081 | 待实现 |
| REQ-LOG-001 | 使用 encoding/json 输出结构化日志 | 待实现 |

## 方案描述

### 架构

```
client → hello-service (:8080) /hello
client → greet-service (:8081) /greet → hello-service (:8080) /hello
```

### 接口设计

**hello-service：**

```
GET /hello
Response 200:
{
  "message": "Hello, Harness Engineering!"
}
```

**greet-service：**

```
GET /greet
Response 200:
{
  "greeting": "Greetings from Harness: Hello, Harness Engineering!"
}
```

### 数据模型

无持久化数据。请求/响应均为内存中的 JSON 结构体。

## 风险与对策

| 风险 | 影响 | 对策 |
|------|------|------|
| greet-service 调用 hello-service 网络故障 | greet 端点不可用 | 返回明确错误信息，不静默失败 |

## 灰度策略

不适用（演示项目）

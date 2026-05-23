# 日志规范

## 级别

| 级别 | 场景 |
|------|------|
| DEBUG | 开发调试 |
| INFO | 关键节点（请求入口/出口、状态变更） |
| WARN | 可恢复异常 |
| ERROR | 需人工介入 |

## 格式

```json
{"level":"INFO","ts":"2024-01-01T00:00:00Z","msg":"request handled","trace_id":"xxx","service":"hello-service"}
```

## 要求

- 所有服务输出 JSON 格式日志
- 必须包含 `trace_id` 用于跨服务追踪
- 禁止在日志中输出敏感信息（密码、token、PII）

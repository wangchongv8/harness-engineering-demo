# 需求文档：Hello API

## 背景

作为 Harness Engineering 的最小化示例，需要实现一个 Hello World HTTP 服务来演示完整的五阶段工程流程。

## 目标

- [ ] 实现 `GET /hello` 端点，返回 `{"message": "Hello, Harness Engineering!"}`
- [ ] 实现 `GET /greet` 端点，调用 /hello 后包装返回 `{"greeting": "..."}`
- [ ] 遵循团队日志规范和错误码规范
- [ ] 所有门禁通过后方可交付

## 非目标

- 不涉及数据库
- 不涉及用户认证
- 不涉及部署配置（CI/CD 流水线不在本次范围）

## 验收标准

- [ ] `curl http://localhost:8080/hello` 返回 200 和 JSON `{"message":"Hello, Harness Engineering!"}`
- [ ] `curl http://localhost:8081/greet` 返回 200 和 JSON `{"greeting":"Greetings from Harness: Hello, Harness Engineering!"}`
- [ ] 日志为 JSON 格式，包含 trace_id
- [ ] 单元测试通过

## 影响面

| 服务 | 是否涉及 | 变更类型 |
|------|---------|---------|
| hello-service | 是 | 新增 |
| greet-service | 是 | 新增 |

## 参考

- TAPD 单号：T00001（示例）

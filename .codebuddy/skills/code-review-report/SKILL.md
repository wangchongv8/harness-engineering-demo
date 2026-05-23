# Skill: code-review-report

多维度代码审查的报告生成和聚合。

## 触发时机

- 用户执行 `/agentic:code-review` 时
- 阶段 4.4 编码循环中的审查环节

## 审查维度（8 个并行 Agent）

| Agent | 关注点 |
|-------|--------|
| design-checker | 设计一致性 |
| complexity-checker | 复杂度 |
| concurrency-checker | 并发安全 |
| error-checker | 错误处理 |
| security-checker | 安全漏洞 |
| api-contract-consistency-validator | 契约一致性 |
| traceability-consistency-checker | 追溯性 |
| auxiliary-checker | 辅助检查 |

## 流程

1. `code-review-preparer` Agent 收集 diff + 上下文
2. 8 个审查 Agent 并行执行
3. 本 Skill 聚合结论，写入 `reviews/{requirement-id}-review.md`

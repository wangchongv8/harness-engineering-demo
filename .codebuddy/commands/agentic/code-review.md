# /agentic:code-review

触发多维度并行代码审查。

## 用法

```
/agentic:code-review
```

## 行为

1. 调用 `code-review-preparer` Agent 收集 diff 和上下文
2. 8 个审查 Agent 并行执行
3. `code-review-report` Skill 聚合结论
4. 报告写入 `requirements/{project-name}/{requirement-id}/reviews/`

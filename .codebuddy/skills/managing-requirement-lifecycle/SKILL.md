# Skill: managing-requirement-lifecycle

框架的中央调度器。负责推进需求工作流，保证阶段、门禁和上下文口径一致。

## 触发时机

- 用户执行 `/requirement:new`、`/requirement:continue`、`/requirement:next` 时
- Agent 需要检查当前阶段和门禁状态时

## 职责

1. **意图识别**：判断用户当前处于哪个阶段
2. **阶段检查**：确认前置阶段已完成
3. **门禁验证**：读取门禁文件记录，判断是否通过
4. **债务检查**：未通过的门禁会记录为"债务"
5. **计划更新**：推进到下一阶段时更新状态

## 阶段流转

```
阶段 1 (初始化) → 2 (需求定义) → 3 (设计) → 4 (开发) → 5 (交付)
```

流转条件：当前阶段完成 + 门禁通过。

## 产物

- `requirements/{project-name}/{requirement-id}/state.json` — 当前阶段和门禁状态
- `requirements/{project-name}/{requirement-id}/gates/` — 各门禁评审记录

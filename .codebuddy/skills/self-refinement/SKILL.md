# Skill: self-refinement

让 AI 从错误中沉淀经验，实现跨会话的知识复用。

## 触发时机

- 用户纠正 AI 的某个错误时
- 用户反馈 AI 产出不符合预期时
- 阶段 5 交付后的经验沉淀

## 闭环流程

```
① 用户纠正 AI 某个错误
       │
       ▼
② AI 识别：是"模式性教训"还是"一次性 diff"？
       │ 模式性
       ▼
③ AI 主动提议沉淀层级：
   ├─ 团队级      → context/team/
   ├─ 框架工程级   → context/harness-framework/
   └─ 服务级      → context/project/{project}/{module}/experience/
       │ 用户确认
       ▼
④ 生成 experience 文档 / 更新 Skill / 修订规范
       │
       ▼
⑤ 下次同类场景，AI 主动引用
   → 新会话 / 新模型 / 新人也受益
```

## 判断标准

模式性教训的特征：
- 同一个错误可能在不同上下文中重现
- 涉及团队规范、业务约束、历史决策
- 不是一次性的拼写或命名错误

## 产物格式

`context/project/{project-name}/{module-name}/experience/{YYYYMMDD}-{简短描述}.md`

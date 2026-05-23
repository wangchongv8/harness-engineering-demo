# /requirement:continue

恢复当前需求上下文。

## 用法

```
/requirement:continue
```

## 行为

1. 读取 `requirements/{project-name}/{requirement-id}/state.json` 获取当前阶段
2. 加载对应阶段的规范文档
3. 加载服务矩阵和项目知识
4. 恢复上下文，提示用户当前进度和下一步操作

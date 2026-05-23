# /requirement:new

创建新需求，进入阶段 1（初始化）。

## 用法

```
/requirement:new {project-name} {tapd-id}
```

## 行为

1. 创建需求目录骨架：`requirements/{project-name}/{tapd-id}/`
2. 生成初始 `state.json`（阶段 = 1）
3. 创建子目录：`gates/`、`tasks/`
4. 输出下一步指引：执行 `/requirement:next` 进入阶段 2

# Git 规范

## 分支命名

```
feature/{devops-name}/{tapd-id}
```

示例：`feature/zhangsan/T12345`

## 三仓联动

每个需求在三个仓库使用完全相同的分支名：
- Harness 仓（脑）
- 业务代码仓（手脚）
- IDL 契约仓（神经）

分支名不一致时，阶段 4.3 服务仓库检查门禁将阻塞。

## Commit Message

```
{type}({scope}): {简短描述}

{详细说明（可选）}
```

类型：feat / fix / refactor / docs / chore

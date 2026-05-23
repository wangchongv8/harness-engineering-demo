# hello-world 项目 — INDEX

## 服务列表

| 服务 | 模块 | 描述 | IDL |
|------|------|------|-----|
| [hello-service](hello-service/INDEX.md) | hello | Hello World 核心服务 | 是 |
| [greet-service](greet-service/INDEX.md) | hello | Greet 辅助服务 | 否 |

## 依赖关系

```
greet-service ──calls──▶ hello-service
```

见 `.service-matrix/dependencies.yaml` 的 `dependencies` 块获取详情。

# /agentic:load-service

加载服务上下文，生成技术总结。

## 用法

```
/agentic:load-service {service-name}
```

## 行为

1. 读取 `.service-matrix/dependencies.yaml` 获取服务路径和依赖
2. 读取 `context/project/{project-name}/{service-name}/` 下的知识文档
3. 列出服务目录结构和关键文件
4. 生成技术总结

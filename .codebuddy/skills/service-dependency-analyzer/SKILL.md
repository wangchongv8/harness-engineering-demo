# Skill: service-dependency-analyzer

从 `.service-matrix/dependencies.yaml` 读取服务依赖，识别影响面。

## 触发时机

- 阶段 3.1 技术预研
- 需求涉及服务变更时

## 功能

1. 读取 `dependencies` 块，构建服务拓扑图
2. 给定目标服务，输出：
   - 上游调用方（谁依赖我）
   - 下游依赖（我依赖谁）
   - 是否需要 IDL 变更
3. 输出影响面分析报告

## 输入

- 目标服务名

## 输出

```markdown
## 影响面分析：{service-name}

### 直接变更
- {service-name}

### 上游影响
- 调用方列表

### 下游影响
- 被调用方列表

### IDL 变更
- 需要/不需要
```

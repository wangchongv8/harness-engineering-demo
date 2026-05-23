# AGENTS.md — Harness Engineering 全局协作基线

所有 AI 运行时（Claude Code、Gemini CLI、Codex CLI 等）的共同行为入口。

## 核心公式

```
代码产出 = AI 能力 × 上下文质量
```

上下文质量趋近于零时，模型再强，产出也是零。

## 五大认知模式

1. **规范优先**：执行任何操作前，先读取 `context/team/`、`context/harness-framework/`、`context/project/{project}/` 中的相关规范。

2. **真相源唯一**：流程语义以 `context/harness-framework/main-process-numbering.md` 为准；服务拓扑以 `.service-matrix/dependencies.yaml` 为准；占位符以 `context/harness-framework/placeholder-dictionary.md` 为准。

3. **门禁不可跳过**：五阶段流程中的四道门禁必须通过并写入文件记录，不允许"口头通过"。

4. **Knowledge as Code**：所有规范、知识、需求状态都是版本化文件，可 diff、可 review、可 rollback。

5. **Self-Refinement**：当遇到新模式或教训时，主动提议更新到 `context/` 对应层级。

## 占位符词典（唯一真相源）

全仓只允许使用下列占位符：

| 占位符 | 语义 | 示例 |
|--------|------|------|
| `{business-repo}` | 业务代码仓根的绝对路径 | `/data/workspace/hello-world` |
| `{business-repo-name}` | 业务代码仓根的目录名 | `hello-world` |
| `{idl-repo}` | IDL 契约仓的绝对路径 | `/data/workspace/hello-idl` |
| `{idl-repo-name}` | IDL 契约仓的目录名 | `hello-idl` |
| `{project-name}` | 逻辑项目名 | `hello-world` |
| `{requirement-id}` | 需求 ID | `req-001-hello-api` |
| `{module-name}` | 业务模块名 | `hello` |
| `{service-name}` | 服务名 | `hello-service` |

## 快速导航

- 流程与门禁 → `context/harness-framework/main-process-numbering.md`
- 团队规范 → `context/team/INDEX.md`
- 项目知识 → `context/project/{project-name}/INDEX.md`
- 服务矩阵 → `.service-matrix/dependencies.yaml`

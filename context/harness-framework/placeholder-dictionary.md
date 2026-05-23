# 占位符词典（唯一真相源）

全仓只允许使用下列占位符，写路径 vs 写归属两个语境绝不混用。

| 占位符 | 语义 | 语境 | 示例 |
|--------|------|------|------|
| `{business-repo}` | 业务代码仓根的磁盘路径（绝对） | 写路径 | `/data/workspace/hello-world` |
| `{business-repo-name}` | 业务代码仓根的目录名 | 写归属 | `hello-world` |
| `{idl-repo}` | IDL 契约仓根的磁盘路径（绝对） | 写路径 | `/data/workspace/hello-idl` |
| `{idl-repo-name}` | IDL 契约仓根的目录名 | 写归属 | `hello-idl` |
| `{project-name}` | 逻辑项目名，用于知识库/需求目录归属 | 写归属 | `hello-world` |
| `{requirement-id}` | 需求 ID | 写归属 | `req-001-hello-api` |
| `{module-name}` | 业务模块名 | 写归属 | `hello` |
| `{service-name}` | 服务名 | 写归属 | `hello-service` |

## 解析规则

1. 所有占位符由 `.service-matrix/dependencies.yaml` 提供解析来源
2. `{business-repo}` 写入时为绝对路径，读取时由 `scripts/ install.sh` 渲染
3. 禁止使用已废弃的 `{project-root}` 别名
4. 路径中出现 `{business-repo}/subpath` 时，先解析再拼接

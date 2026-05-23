# greet-service — INDEX

## 基本信息

- 模块：hello
- IDL 要求：否
- 路径：`{business-repo}/greet-service`

## 架构

HTTP GET `/greet` 端点，调用 hello-service `/hello` 后包装返回。

## 调用方

无（终端服务）

## 下游依赖

- hello-service（HTTP 调用）

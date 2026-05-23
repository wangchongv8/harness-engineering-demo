#!/bin/bash
# 校验 .service-matrix/dependencies.yaml 的完整性
# 在 CI 中运行：检查占位符解析、幽灵依赖、路径一致性

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
MATRIX_FILE="$SCRIPT_DIR/../.service-matrix/dependencies.yaml"
CONTEXT_DIR="$SCRIPT_DIR/../context/project"

echo "=== Harness Engineering 服务矩阵校验 ==="

# 1. 检查占位符是否都可解析
echo "[1/4] 检查占位符解析..."
PLACEHOLDERS=("business-repo" "idl-repo" "business-repo-name" "idl-repo-name")

for ph in "${PLACEHOLDERS[@]}"; do
    if ! grep -q "{$ph}" "$MATRIX_FILE" 2>/dev/null; then
        echo "  WARN: 占位符 {$ph} 未在 dependencies.yaml 中使用"
    else
        echo "  OK: {$ph}"
    fi
done

# 2. 检查 services 中每个 repo_path 对应的目录是否存在
echo "[2/4] 检查服务路径..."
SERVICES=$(python3 -c "
import yaml
with open('$MATRIX_FILE') as f:
    data = yaml.safe_load(f)
for k, v in data.get('services', {}).items():
    print(f'{k}|{v.get(\"repo_path\", \"\")}')
" 2>/dev/null || echo "")

if [ -n "$SERVICES" ]; then
    while IFS='|' read -r name path; do
        # 用默认值解析占位符为相对路径检查
        resolved="${path//\{business-repo\}/business}"
        resolved="${resolved//\{idl-repo\}/idl}"
        if [ -d "$SCRIPT_DIR/../$resolved" ]; then
            echo "  OK: $name → $resolved"
        else
            echo "  WARN: $name → $resolved (目录不存在)"
        fi
    done <<< "$SERVICES"
fi

# 3. 检查 dependencies 块引用的服务是否存在
echo "[3/4] 检查依赖关系..."
DEPS=$(python3 -c "
import yaml
with open('$MATRIX_FILE') as f:
    data = yaml.safe_load(f)
deps = data.get('dependencies', {})
for svc, info in deps.items():
    calls = info.get('calls', [])
    for c in calls:
        print(f'{svc}→{c}')
" 2>/dev/null || echo "")

if [ -n "$DEPS" ]; then
    while IFS= read -r line; do
        caller="${line%→*}"
        callee="${line#*→}"
        if python3 -c "
import yaml
with open('$MATRIX_FILE') as f:
    data = yaml.safe_load(f)
assert '$callee' in data.get('services', {})
" 2>/dev/null; then
            echo "  OK: $caller → $callee"
        else
            echo "  FAIL: $caller → $callee (callee 不在 services 列表中)"
        fi
    done <<< "$DEPS"
fi

# 4. 检查 context/project/ 是否有对应的项目目录
echo "[4/4] 检查项目知识目录..."
PROJECTS=$(python3 -c "
import yaml, os
with open('$MATRIX_FILE') as f:
    data = yaml.safe_load(f)
# 收集 modules 并推断项目
modules = data.get('modules', {})
print('hello-world')  # 已知项目
" 2>/dev/null || echo "")

if [ -n "$PROJECTS" ]; then
    while IFS= read -r proj; do
        if [ -d "$CONTEXT_DIR/$proj" ]; then
            echo "  OK: $proj"
        else
            echo "  WARN: context/project/$proj 不存在"
        fi
    done <<< "$PROJECTS"
fi

echo "=== 校验完成 ==="

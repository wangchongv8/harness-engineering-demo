#!/bin/bash
# ============================================================================
# Harness Engineering — 项目引导脚本
#
# 把 harness/ 框架复用到新项目。
#   新 workspace:  ./scripts/bootstrap.sh --project my-proj --team my-team --module core
#   已有 workspace: ./scripts/bootstrap.sh --project my-proj --module users
# ============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
MATRIX_FILE="$PROJECT_ROOT/.service-matrix/dependencies.yaml"
CONTEXT_PROJ="$PROJECT_ROOT/context/project"
REQUIREMENTS="$PROJECT_ROOT/requirements"

# ---- 默认值 ----
PROJECT_NAME=""
TEAM_NAME=""
MODULE_NAME=""
BUSINESS_REPO_OVERRIDE=""
IDL_REPO_OVERRIDE=""

# ---- 参数解析 ----
while [[ $# -gt 0 ]]; do
    case "$1" in
        --project)   PROJECT_NAME="$2"; shift 2 ;;
        --team)      TEAM_NAME="$2"; shift 2 ;;
        --module)    MODULE_NAME="$2"; shift 2 ;;
        --business-repo) BUSINESS_REPO_OVERRIDE="$2"; shift 2 ;;
        --idl-repo)  IDL_REPO_OVERRIDE="$2"; shift 2 ;;
        --help|-h)
            echo "用法: $0 --project <name> [--team <name>] [--module <name>]"
            echo ""
            echo "选项:"
            echo "  --project <name>      项目名（必填）"
            echo "  --team <name>         团队名（默认 {project}-team）"
            echo "  --module <name>       初始模块名"
            echo "  --business-repo <path> 业务仓绝对路径"
            echo "  --idl-repo <path>      IDL 仓绝对路径"
            exit 0
            ;;
        *) echo "未知参数: $1"; exit 1 ;;
    esac
done

if [ -z "$PROJECT_NAME" ]; then
    echo "错误: --project 是必填参数。"
    exit 1
fi

TEAM_NAME="${TEAM_NAME:-$PROJECT_NAME-team}"

# ---- 工具函数 ----
ok()   { echo "  ✓ $1"; }
info() { echo "  → $1"; }
snippet() { echo "     $1"; }

echo "=== 引导项目: $PROJECT_NAME ==="
echo ""

# ---- 1. 创建 project 知识目录 ----
PROJ_DIR="$CONTEXT_PROJ/$PROJECT_NAME"

if [ -d "$PROJ_DIR" ]; then
    info "context/project/$PROJECT_NAME/ 已存在，跳过"
else
    mkdir -p "$PROJ_DIR"
    cat > "$PROJ_DIR/INDEX.md" <<INDEX_EOF
# $PROJECT_NAME — INDEX

## 服务列表

| 服务 | 模块 | 描述 | IDL |
|------|------|------|-----|

## 依赖关系

见 \`.service-matrix/dependencies.yaml\` 的 \`dependencies\` 块。
INDEX_EOF
    ok "context/project/$PROJECT_NAME/INDEX.md"
fi

# ---- 2. 创建模块目录 ----
if [ -n "$MODULE_NAME" ]; then
    MOD_DIR="$PROJ_DIR/$MODULE_NAME"
    if [ -d "$MOD_DIR" ]; then
        info "模块 $PROJECT_NAME/$MODULE_NAME 已存在"
    else
        mkdir -p "$MOD_DIR/experience"
        cat > "$MOD_DIR/INDEX.md" <<MOD_EOF
# $MODULE_NAME — INDEX

- 模块：$MODULE_NAME
- 项目：$PROJECT_NAME

## 服务

（在此列出本模块下的服务）

## 经验

见 [experience/](experience/)
MOD_EOF
        cat > "$MOD_DIR/experience/INDEX.md" <<EXP_EOF
# $MODULE_NAME 经验 — INDEX

暂无。Self-Refinement 闭环自动维护。
EXP_EOF
        ok "context/project/$PROJECT_NAME/$MODULE_NAME/ (含 experience/)"
    fi
else
    mkdir -p "$PROJ_DIR/experience"
    cat > "$PROJ_DIR/experience/INDEX.md" <<EXP_EOF
# $PROJECT_NAME 经验 — INDEX

暂无。Self-Refinement 闭环自动维护。
EXP_EOF
    ok "context/project/$PROJECT_NAME/experience/"
fi

# ---- 3. 创建 requirements 目录 ----
REQ_DIR="$REQUIREMENTS/$PROJECT_NAME"
if [ ! -d "$REQ_DIR" ]; then
    mkdir -p "$REQ_DIR"
    ok "requirements/$PROJECT_NAME/"
else
    info "requirements/$PROJECT_NAME/ 已存在"
fi

# ---- 4. 更新 local.yaml ----
LOCAL_FILE="$PROJECT_ROOT/.harness/local.yaml"
LOCAL_CHANGED=false
if [ -n "$BUSINESS_REPO_OVERRIDE" ]; then
    if grep -q "business_repo_override" "$LOCAL_FILE" 2>/dev/null; then
        sed -i '' "s|# business_repo_override:.*|business_repo_override: \"$BUSINESS_REPO_OVERRIDE\"|" "$LOCAL_FILE"
    else
        echo "business_repo_override: \"$BUSINESS_REPO_OVERRIDE\"" >> "$LOCAL_FILE"
    fi
    LOCAL_CHANGED=true
    ok ".harness/local.yaml: business_repo_override = $BUSINESS_REPO_OVERRIDE"
fi
if [ -n "$IDL_REPO_OVERRIDE" ]; then
    if grep -q "idl_repo_override" "$LOCAL_FILE" 2>/dev/null; then
        sed -i '' "s|# idl_repo_override:.*|idl_repo_override: \"$IDL_REPO_OVERRIDE\"|" "$LOCAL_FILE"
    else
        echo "idl_repo_override: \"$IDL_REPO_OVERRIDE\"" >> "$LOCAL_FILE"
    fi
    LOCAL_CHANGED=true
    ok ".harness/local.yaml: idl_repo_override = $IDL_REPO_OVERRIDE"
fi

# ---- 5. 输出需要手动添加到 dependencies.yaml 的片段 ----
echo ""
echo "=== 需要手动编辑的文件 ==="
echo ""
echo ".service-matrix/dependencies.yaml — 把以下内容加入对应位置:"
echo ""

if [ -n "$TEAM_NAME" ]; then
    HAS_TEAM=$(grep -c "  ${TEAM_NAME}:" "$MATRIX_FILE" 2>/dev/null || true)
    if [ "$HAS_TEAM" -eq 0 ]; then
        echo "  # 在 teams: 块中添加:"
        snippet "  ${TEAM_NAME}:"
        snippet "    business_repo: \"business\""
        snippet "    idl_repo: \"idl\""
    else
        info "teams.$TEAM_NAME 已存在"
    fi
fi

if [ -n "$MODULE_NAME" ]; then
    HAS_MOD=$(grep -c "  ${MODULE_NAME}:" "$MATRIX_FILE" 2>/dev/null || true)
    if [ "$HAS_MOD" -eq 0 ]; then
        echo ""
        echo "  # 在 modules: 块中添加:"
        snippet "  ${MODULE_NAME}:"
        snippet "    team: ${TEAM_NAME}"
        snippet "    name: \"${MODULE_NAME} 模块\""
    else
        info "modules.$MODULE_NAME 已存在"
    fi
fi

echo ""
echo "  # 在 services: 块中添加你的服务（示例）:"
echo "  # myservice:"
echo "  #   module: ${MODULE_NAME:-$PROJECT_NAME}"
echo '  #   repo_path: "{business-repo}/myservice"'
echo '  #   idl_required: false'
echo '  #   description: "服务描述"'

# ---- 完成 ----
echo ""
echo "=== 引导完成 ==="
echo ""
echo "  项目:     $PROJECT_NAME"
echo "  团队:     $TEAM_NAME"
echo "  知识目录: context/project/$PROJECT_NAME/"
echo "  需求目录: requirements/$PROJECT_NAME/"
echo ""
echo "  接下来:"
echo "    1. 按上面的片段编辑 .service-matrix/dependencies.yaml"
echo "    2. 为每个服务建 context/project/$PROJECT_NAME/{service}/ 目录"
echo "    3. ./scripts/install.sh"
echo "    4. /requirement:new $PROJECT_NAME {tapd-id}"

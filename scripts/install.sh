#!/bin/bash
# ============================================================================
# Harness Engineering — 多运行时渲染脚本
#
# 把 .codebuddy/ 中的规范（唯一真相源）渲染到各 CLI 的本地目录。
# 规范只改 .codebuddy/，不同 CLI 自动受益。
#
# 用法:
#   ./scripts/install.sh              # 渲染所有可用的 CLI 目标
#   ./scripts/install.sh --claude     # 只渲染 Claude Code
#   ./scripts/install.sh --dry-run    # 预览，不实际写入
# ============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
CANONICAL="$PROJECT_ROOT/.codebuddy"

# 颜色输出
BOLD='\033[1m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# ---- CLI 目标定义 ----
# 格式: "target_dir|显示名|入口文件名"
CLI_TARGETS=(
    ".claude|Claude Code|CLAUDE.md"
    ".gemini|Gemini CLI|GEMINI.md"
    ".codex|Codex CLI|CODEX.md"
    ".continue|Continue|"  # Continue 直接读取项目根 AGENTS.md（真相源），无需额外生成
)

DRY_RUN=false
TARGET_FILTER=""

# ---- 参数解析 ----
for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=true ;;
        --claude)  TARGET_FILTER=".claude" ;;
        --gemini)  TARGET_FILTER=".gemini" ;;
        --codex)   TARGET_FILTER=".codex" ;;
        --continue) TARGET_FILTER=".continue" ;;
        --help|-h)
            echo "用法: $0 [--claude|--gemini|--codex|--continue] [--dry-run]"
            exit 0
            ;;
    esac
done

# ---- 工具函数 ----
section()  { echo -e "\n${BOLD}${CYAN}═══ $1 ═══${NC}"; }
ok()       { echo -e "  ${GREEN}✓${NC} $1"; }
warn()     { echo -e "  ${YELLOW}⚠${NC} $1"; }
info()     { echo -e "  ${CYAN}→${NC} $1"; }

mirror_dir() {
    # $1 = 源目录, $2 = 目标目录, $3 = 子路径 (skills|agents|commands)
    local src="$CANONICAL/$3"
    local dst="$PROJECT_ROOT/$2/$3"

    if [ ! -d "$src" ]; then return; fi

    if $DRY_RUN; then
        info "[dry-run] 将镜像 $3 到 $2/$3/"
        find "$src" -type f | while read -r f; do
            local rel="${f#$src/}"
            info "  → $2/$3/$rel"
        done
        return
    fi

    mkdir -p "$dst"
    # 清空目标子目录以保持同步（保留 .gitignore）
    find "$dst" -mindepth 1 -not -name '.gitignore' -exec rm -rf {} + 2>/dev/null || true
    cp -r "$src"/* "$dst/" 2>/dev/null || true
    local count=$(find "$dst" -type f | wc -l | tr -d ' ')
    ok "$3/ → $2/$3/ ($count 个文件)"
}

render_entry_file() {
    # $1 = CLI 目录, $2 = 入口文件名
    # 入口文件放在项目根目录（CLI 启动时扫描项目根目录的 CLAUDE.md / GEMINI.md / CODEX.md）
    local dst="$PROJECT_ROOT/$2"

    if $DRY_RUN; then
        info "[dry-run] 将渲染入口文件 → $2（项目根目录）"
        return
    fi

    # 入口标题根据文件名动态生成
    local title="${2%.*}"  # 去掉 .md 后缀

    # AGENTS.md 是真相源；入口文件引用它（避免两份拷贝漂移）
    cat > "$dst" <<'ENTRY_EOF'
<!--
  ⚠ 此文件由 scripts/install.sh 自动生成。
  规范修改请改 .codebuddy/ 和 context/，然后重新运行 install.sh。
-->
ENTRY_EOF

    echo "# $title — Harness Engineering 项目入口" >> "$dst"
    cat >> "$dst" <<'ENTRY_EOF'

本文件是 AGENTS.md 的 CLI 适配入口，由 install.sh 自动生成。
所有 AI 运行时的共同行为基线定义在 AGENTS.md 中。
当对应 CLI 启动时，本文件会被自动加载到 AI 的上下文窗口。

## 核心规则（摘自 AGENTS.md）

1. **规范优先**：执行任何操作前，先读取 `context/team/`、`context/harness-framework/`、`context/project/` 中的规范。
2. **真相源唯一**：流程以 `context/harness-framework/main-process-numbering.md` 为准。
3. **门禁不可跳过**：五阶段流程中的四道门禁必须通过并写入文件记录。
4. **Knowledge as Code**：所有规范、知识、需求状态都是版本化文件，可 diff、可 review、可 rollback。
5. **Self-Refinement**：遇到模式性教训时，主动提议更新到 `context/` 对应层级。

## 首次启动时必读

当开始任何需求研发任务时，你必须按以下顺序加载上下文：

1. `context/harness-framework/main-process-numbering.md` — 确认当前处于哪个阶段
2. `context/harness-framework/gate-rules.md` — 确认门禁通过标准
3. `.service-matrix/dependencies.yaml` — 确认服务拓扑和依赖关系
4. `context/team/INDEX.md` — 加载团队级规范
5. `context/project/{project-name}/INDEX.md` — 加载项目级知识

## 占位符词典

全仓只允许使用下列占位符：
| `{business-repo}` | `{business-repo-name}` | `{idl-repo}` | `{idl-repo-name}` |
| `{project-name}` | `{requirement-id}` | `{module-name}` | `{service-name}` |

完整定义见 `context/harness-framework/placeholder-dictionary.md`。
ENTRY_EOF

    ok "入口文件 → $2（项目根目录）"
}

# ---- 主流程 ----
echo -e "${BOLD}Harness Engineering — 多运行时渲染${NC}"
echo "  真相源: $CANONICAL"
echo "  项目根: $PROJECT_ROOT"
echo ""

# 检查 .codebuddy/ 是否存在
if [ ! -d "$CANONICAL" ]; then
    echo "错误: 未找到 .codebuddy/ 目录，请确认当前目录是 Harness Engineering 仓根目录。"
    exit 1
fi

RENDERED=0
SKIPPED=0

for target_def in "${CLI_TARGETS[@]}"; do
    IFS='|' read -r dir name entry_file <<< "$target_def"

    # 过滤
    if [ -n "$TARGET_FILTER" ] && [ "$dir" != "$TARGET_FILTER" ]; then
        continue
    fi

    section "$name ($dir/)"

    # 渲染 Skills
    mirror_dir "$CANONICAL" "$dir" "skills"

    # 渲染 Commands
    mirror_dir "$CANONICAL" "$dir" "commands"

    # 渲染 Agents
    mirror_dir "$CANONICAL" "$dir" "agents"

    # 渲染入口文件（AGENTS.md 是真相源，仅当 entry_file 非空且不是 AGENTS.md 时才生成）
    if [ -n "$entry_file" ] && [ "$entry_file" != "AGENTS.md" ]; then
        render_entry_file "$dir" "$entry_file"
    elif [ "$entry_file" = "AGENTS.md" ]; then
        ok "入口文件 → AGENTS.md 即项目真相源，无需额外生成"
    fi

    RENDERED=$((RENDERED + 1))
done

# ---- 生成 local.yaml（如果不存在） ----
LOCAL_YAML="$PROJECT_ROOT/.harness/local.yaml"
if [ ! -f "$LOCAL_YAML" ]; then
    if $DRY_RUN; then
        info "[dry-run] 将生成 .harness/local.yaml"
    else
        mkdir -p "$PROJECT_ROOT/.harness"
        cat > "$LOCAL_YAML" <<'LOCAL_EOF'
# .harness/local.yaml — 本地环境覆盖配置
# 由 install.sh 自动生成，首次安装后可手动修改。
# 此文件不提交到版本控制。

# Active Team: 当前使用的团队名（对应 dependencies.yaml 中的 teams 键）
# 多团队共用同一 Harness 仓时，切换此值即可切换上下文。
active_team: "hello-team"

# 本地路径覆盖（可选，留空则使用 dependencies.yaml 中的默认值）
# business_repo_override: "/absolute/path/to/business"
# idl_repo_override: "/absolute/path/to/idl"
LOCAL_EOF
        ok "生成 .harness/local.yaml（本地环境配置）"
    fi
fi

# ---- 完成 ----
echo ""
echo -e "${BOLD}═══════════════════════════════════════════${NC}"
if $DRY_RUN; then
    echo -e "  ${YELLOW}dry-run 完成。去掉 --dry-run 以实际渲染。${NC}"
else
    echo -e "  ${GREEN}渲染完成。${NC}"
    echo ""
    echo -e "  已渲染目标: ${BOLD}$RENDERED${NC} 个 CLI"
    echo ""
    echo -e "  ${CYAN}接下来:${NC}"
    echo "    1. 确认 .gitignore 已忽略 .claude/ .gemini/ .codex/ .continue/"
    echo "    2. 确认入口文件 ${BOLD}CLAUDE.md${NC} / ${BOLD}GEMINI.md${NC} / ${BOLD}CODEX.md${NC} 已生成"
    echo "    3. 用任意支持的 CLI 打开项目，AI 将自动加载入口文件"
fi

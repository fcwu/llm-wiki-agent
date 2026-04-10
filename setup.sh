#!/usr/bin/env bash
# ============================================================
# LLM Wiki Agent — 一鍵安裝腳本
#
# 用途：為新使用者建立完整的 LLM Wiki Agent 環境
# 用法：./setup.sh [目標目錄]
#       未指定目標目錄時，在當前目錄下建立 ./wiki-agent/
#
# 範例：
#   ./setup.sh               # 建立 ./wiki-agent/
#   ./setup.sh ~/my-wiki     # 建立 ~/my-wiki/
# ============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-$(pwd)/wiki-agent}"
TODAY="$(date +%Y-%m-%d)"

# ── 顏色輸出 ──────────────────────────────────────────────
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

info()    { echo -e "${CYAN}[INFO]${NC} $*"; }
success() { echo -e "${GREEN}[OK]${NC}   $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }

# ── 前置檢查 ──────────────────────────────────────────────
check_requirements() {
    info "檢查前置需求..."
    local missing=0

    if ! command -v git &>/dev/null; then
        warn "git 未安裝。請先安裝 git。"
        missing=1
    else
        success "git $(git --version | awk '{print $3}')"
    fi

    if command -v claude &>/dev/null; then
        success "claude CLI 已安裝"
    else
        warn "claude CLI 未偵測到（可從 https://claude.ai/code 下載，非必要但建議安裝）"
    fi

    if [ "$missing" -eq 1 ]; then
        echo ""
        echo "請先安裝缺少的工具再執行此腳本。"
        exit 1
    fi
}

# ── 建立目錄結構 ──────────────────────────────────────────
create_dirs() {
    info "建立目錄結構於：$TARGET"

    mkdir -p "$TARGET"

    # 原始資料
    mkdir -p "$TARGET/raw/Clippings"
    mkdir -p "$TARGET/raw/finance"
    mkdir -p "$TARGET/raw/ops"
    mkdir -p "$TARGET/raw/People"
    mkdir -p "$TARGET/raw/Project"
    mkdir -p "$TARGET/raw/tech"
    mkdir -p "$TARGET/raw/archive"
    mkdir -p "$TARGET/raw/i"

    # Wiki（LLM 產生）
    mkdir -p "$TARGET/wiki/entities"
    mkdir -p "$TARGET/wiki/concepts"
    mkdir -p "$TARGET/wiki/sources"
    mkdir -p "$TARGET/wiki/synthesis"
    mkdir -p "$TARGET/wiki/log"

    # 其他
    mkdir -p "$TARGET/drop"
    mkdir -p "$TARGET/private"   # 本地專用，永不上傳 Git
    mkdir -p "$TARGET/docs"
    mkdir -p "$TARGET/code"

    success "目錄結構建立完成"
}

# ── 複製核心設定檔 ─────────────────────────────────────────
copy_config() {
    info "複製設定檔..."

    # CLAUDE.md（核心 Schema）
    if [ -f "$SCRIPT_DIR/CLAUDE.md" ]; then
        cp "$SCRIPT_DIR/CLAUDE.md" "$TARGET/CLAUDE.md"
        success "CLAUDE.md"
    fi

    # .gitignore
    if [ -f "$SCRIPT_DIR/.gitignore" ]; then
        cp "$SCRIPT_DIR/.gitignore" "$TARGET/.gitignore"
        success ".gitignore"
    else
        # fallback：建立最小版
        cat > "$TARGET/.gitignore" << 'GITIGNORE'
private/
.DS_Store
.smtcmp_vector_db.tar.gz
.smtcmp_json_db/
.obsidian/workspace
.obsidian/workspace.json
*.tmp
*.bak
GITIGNORE
        success ".gitignore（最小版）"
    fi

    # .gitattributes
    if [ -f "$SCRIPT_DIR/.gitattributes" ]; then
        cp "$SCRIPT_DIR/.gitattributes" "$TARGET/.gitattributes"
        success ".gitattributes"
    fi
}

# ── 建立初始狀態檔案 ───────────────────────────────────────
create_initial_files() {
    info "建立初始狀態檔案..."

    # index.md
    if [ ! -f "$TARGET/index.md" ]; then
        cat > "$TARGET/index.md" << INDEXMD
# Wiki 索引

> 最後更新：$TODAY

## Entities（實體）
<!-- 產品、系統、公司、工具 -->

## Concepts（概念）
<!-- 技術概念、方法論、理念 -->

## Sources（原始摘要）
<!-- 每個 ingest 的原始資料摘要 -->

## Synthesis（綜合分析）
<!-- 跨文件分析、比較、洞見 -->
INDEXMD
        success "index.md"
    else
        warn "index.md 已存在，跳過"
    fi

    # log.md
    if [ ! -f "$TARGET/log.md" ]; then
        cat > "$TARGET/log.md" << LOGMD
# 操作日誌

> append-only：只能新增，不得修改舊紀錄。
> 格式：\`## [YYYY-MM-DD] 操作 | 標題\`

---

## [$TODAY] note | 初始化

**操作**：note
**摘要**：透過 setup.sh 初始化 LLM Wiki Agent 環境
**影響頁面**：無
LOGMD
        success "log.md"
    else
        warn "log.md 已存在，跳過"
    fi

    # TODO.md
    if [ ! -f "$TARGET/TODO.md" ]; then
        cat > "$TARGET/TODO.md" << TODOMD
# 待閱讀清單

## 待閱讀

## 已完成
TODOMD
        success "TODO.md"
    else
        warn "TODO.md 已存在，跳過"
    fi

    # docs/getting-started.md（如果存在就複製）
    if [ -f "$SCRIPT_DIR/docs/getting-started.md" ] && [ "$TARGET" != "$SCRIPT_DIR" ]; then
        cp "$SCRIPT_DIR/docs/getting-started.md" "$TARGET/docs/getting-started.md"
        success "docs/getting-started.md"
    fi
}

# ── 初始化 Git ─────────────────────────────────────────────
init_git() {
    if [ -d "$TARGET/.git" ]; then
        warn "Git repo 已存在，跳過初始化"
        return
    fi

    info "初始化 Git repo..."
    git -C "$TARGET" init -b main
    success "Git repo 初始化（branch: main）"
}

# ── 完成訊息 ──────────────────────────────────────────────
print_summary() {
    echo ""
    echo -e "${GREEN}╔══════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║     LLM Wiki Agent 安裝完成！            ║${NC}"
    echo -e "${GREEN}╚══════════════════════════════════════════╝${NC}"
    echo ""
    echo "目標目錄：$TARGET"
    echo ""
    echo "目錄結構："
    echo "  raw/      — 放入你的筆記、文章、資料"
    echo "  drop/     — 暫存區，任何格式都可以丟進來"
    echo "  wiki/     — AI 生成的知識頁面（自動維護）"
    echo "  private/  — 私密暫存（永不上傳 Git）"
    echo ""
    echo "下一步："
    echo "  1. cd $TARGET"
    echo "  2. 將現有筆記放入 raw/ 下的適當子目錄"
    echo "  3. 在 CLAUDE.md 中將「Doro」改為你的名字（若需要）"
    echo "  4. 開啟 Claude Code：claude"
    echo "  5. 說「ingest」開始第一次知識萃取"
    echo ""
    echo "詳細說明：docs/getting-started.md"
    echo ""
}

# ── 主流程 ────────────────────────────────────────────────
main() {
    echo ""
    echo "LLM Wiki Agent — 安裝腳本"
    echo "=========================="
    echo ""

    check_requirements
    create_dirs
    copy_config
    create_initial_files
    init_git
    print_summary
}

main "$@"

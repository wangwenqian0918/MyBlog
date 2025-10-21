#!/bin/bash
# =====================================================
# Git 双远程同步脚本 (Gitee + GitHub)
# ✅ 支持 .syncignore 文件过滤（GitHub 排除推送）
# ✅ 支持单独推送 Gitee / GitHub / 全部
# =====================================================

GREEN="\033[32m"
RED="\033[31m"
YELLOW="\033[33m"
CYAN="\033[36m"
RESET="\033[0m"

log() { echo -e "${CYAN}[$(date '+%Y-%m-%d %H:%M:%S')]${RESET} $1"; }
success() { echo -e "${GREEN}✅ $1${RESET}"; }
error() { echo -e "${RED}❌ $1${RESET}"; }
warn() { echo -e "${YELLOW}⚠️  $1${RESET}"; }

# ===== 检查远程仓库 =====
check_remote() {
  if ! git remote | grep -q "$1"; then
    warn "未检测到远程仓库 $1，请先执行："
    echo "  git remote add $1 <url>"
    exit 1
  fi
}

check_remote gitee
check_remote github

# ===== 当前分支 =====
BRANCH=$(git symbolic-ref --short HEAD 2>/dev/null)
if [ -z "$BRANCH" ]; then
  error "无法检测当前分支，请确认你在一个有效的 Git 分支上。"
  exit 1
fi
log "当前分支: ${BRANCH}"

# ===== 读取 .syncignore =====
IGNORE_LIST=()
if [ -f ".syncignore" ]; then
  log "检测到 .syncignore 文件，以下文件将不会推送到 GitHub："
  while IFS= read -r line; do
    [[ -z "$line" || "$line" =~ ^# ]] && continue
    IGNORE_LIST+=("$line")
    echo "  - $line"
  done < .syncignore
fi

# ===== 推送函数 =====
push_to_remote() {
  local remote=$1
  local desc=$2
  log "推送到 $desc..."

  if [[ "$remote" == "github" && ${#IGNORE_LIST[@]} -gt 0 ]]; then
    log "GitHub 推送前临时隐藏 .syncignore 中列出的内容..."
    for item in "${IGNORE_LIST[@]}"; do
      git stash push "$item" -m "temp-syncignore-$item" >/dev/null 2>&1
    done
    HIDE_SYNCIGNORE=1
  fi

  git push "$remote" "$BRANCH" && success "$desc 推送成功" || error "$desc 推送失败"

  if [[ "$HIDE_SYNCIGNORE" == "1" ]]; then
    log "恢复本地被隐藏的文件..."
    while git stash list | grep -q "temp-syncignore"; do
      git stash pop >/dev/null 2>&1
    done
    HIDE_SYNCIGNORE=0
  fi
}

# ===== 解析参数 =====
TARGET=${1:-all}

case "$TARGET" in
  gitee)
    push_to_remote "gitee" "Gitee"
    ;;
  github)
    push_to_remote "github" "GitHub"
    ;;
  all)
    push_to_remote "gitee" "Gitee"
    push_to_remote "github" "GitHub"
    ;;
  *)
    warn "未知参数: $TARGET"
    echo "用法: ./git-sync.sh [gitee|github|all]"
    exit 1
    ;;
esac

log "🎉 同步完成"
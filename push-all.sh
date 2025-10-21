#!/bin/bash
# 同步推送当前分支到 Gitee + GitHub

# 获取当前分支名
BRANCH=$(git symbolic-ref --short HEAD)

echo "🔍 当前分支: $BRANCH"

# 推送到 Gitee
echo "🚀 推送到 Gitee..."
git push gitee $BRANCH || echo "❌ 推送到 Gitee 失败"

# 推送到 GitHub
echo "🚀 推送到 GitHub..."
git push github $BRANCH || echo "❌ 推送到 GitHub 失败"

echo "✅ 同步完成"
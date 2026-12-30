#!/usr/bin/env bash
# 同步前体检：看我们领先上游多少、改了哪些上游文件（足迹越大越容易冲突）。
set -euo pipefail
cd "$(dirname "$0")/.."
git fetch upstream --prune -q 2>/dev/null || true
echo "当前分支: $(git branch --show-current)"
echo "版本基线: $(node -e "const p=require('./package.json'); console.log(p.version || '?')" 2>/dev/null || echo '?')（Upstream HEAD: $(git rev-parse --short upstream/master 2>/dev/null)）"
echo "master 落后 upstream/master: $(git rev-list --count master..upstream/master 2>/dev/null) 个提交"
echo "custom 领先 upstream/master: $(git rev-list --count upstream/master..custom 2>/dev/null) 个提交"
echo
echo "== 我们改动过的上游文件（按文件）=="
git diff --name-only upstream/master...custom 2>/dev/null || echo "(尚无自有提交，足迹为 0)"
echo
echo "== 其中：修改已有文件 vs 新增文件 =="
git diff --name-status upstream/master...custom 2>/dev/null | awk '{print $1}' | sort | uniq -c
echo "提示：M（修改上游文件）越少越好；新增文件（A）几乎不会冲突。"

#!/usr/bin/env bash
# 在本仓库构建前端，并把产物复制到本地 DMP 后端仓库的嵌入目录。
#
# 用法：
#   ./custom/build-to-backend.sh                # 构建 standard 并复制到 ../dst-management-platform-api/embedFS/dist
#   ./custom/build-to-backend.sh lite           # 构建 lite 并复制到 ../dst-management-platform-api/lite/dist-lite
#   ./custom/build-to-backend.sh all            # 两者都做
#   ./custom/build-to-backend.sh standard /path/to/dst-management-platform-api
#
# 注意：复制后由你决定是否在后端仓库提交 embedFS/dist 或 lite/dist-lite，
# 脚本不会自动 git add / commit。
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$(pwd)"

TARGET="${1:-standard}"
BACKEND="${2:-../dst-management-platform-api}"

case "$TARGET" in
  standard|lite|all) ;;
  *) echo "用法: $0 [standard|lite|all] [backend-repo-path]" >&2; exit 2 ;;
esac

command -v pnpm >/dev/null || { echo "错误: 找不到 pnpm" >&2; exit 1; }
[ -d "$BACKEND" ] || { echo "错误: 后端仓库不在 $BACKEND" >&2; exit 1; }
[ -f "$BACKEND/cmd/dmp/run.go" ] || { echo "错误: $BACKEND 看起来不是 dst-management-platform-api 仓库" >&2; exit 1; }
[ -d node_modules ] || { echo "错误: 前端依赖未安装，请先在本目录执行 pnpm install" >&2; exit 1; }

copy_dir() { # copy_dir <src> <dst>
  local src="$1" dst="$2"
  [ -d "$src" ] || { echo "错误: 产物目录不存在: $src" >&2; exit 1; }
  [ -d "$dst" ] || { echo "错误: 后端目标目录不存在: $dst" >&2; exit 1; }
  find "$dst" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
  cp -r "$src"/. "$dst"/
}

if [ "$TARGET" = standard ] || [ "$TARGET" = all ]; then
  echo "==> 构建 standard 前端"
  pnpm run build
  echo "==> 复制 dist/ -> $BACKEND/embedFS/dist/"
  copy_dir "$ROOT/dist" "$BACKEND/embedFS/dist"
fi

if [ "$TARGET" = lite ] || [ "$TARGET" = all ]; then
  echo "==> 构建 lite 前端"
  pnpm run build:lite
  echo "==> 复制 dist-lite/ -> $BACKEND/lite/dist-lite/"
  copy_dir "$ROOT/dist-lite" "$BACKEND/lite/dist-lite"
fi

echo "完成。请到后端仓库检查 diff 后再提交（前端产物单独提交）。"

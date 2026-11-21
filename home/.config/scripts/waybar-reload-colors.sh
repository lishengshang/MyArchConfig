#!/usr/bin/env bash
# 合并配色与布局，供 Waybar 通过 -s 加载。首次启动使用 fallback.css。
set -Eeuo pipefail

BASE_DIR="$HOME/.config/waybar"
TEMPLATE="$BASE_DIR/style.css"
RUNTIME="$BASE_DIR/style.runtime.css"

[[ -f "$TEMPLATE" ]] || { echo "waybar style.css missing" >&2; exit 1; }

# Matugen 与快捷键可能同时调用。串行写入并保留 inode，以触发 Waybar 热重载。
LOCK_FILE="${XDG_RUNTIME_DIR:-/tmp}/waybar-reload-colors-${UID:-$(id -u)}.lock"
exec 9>"$LOCK_FILE"
flock 9

COLORS="$BASE_DIR/colors.css"
[[ -s "$COLORS" ]] || COLORS="$BASE_DIR/fallback.css"
[[ -r "$COLORS" ]] || { echo "无法读取 Waybar 配色 $COLORS" >&2; exit 1; }

{
    cat "$COLORS"
    sed '/^@import[[:space:]]\+"colors.css";[[:space:]]*$/d' "$TEMPLATE"
} > "$RUNTIME"

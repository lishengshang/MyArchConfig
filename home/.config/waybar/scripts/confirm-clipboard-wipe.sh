#!/usr/bin/env bash
# 清空全部历史前默认选中取消。关闭菜单也保留历史。
set -eu
choice=$(printf '%s\n' '取消' '清空历史' | fuzzel --dmenu --lines 2 --prompt '清空全部剪贴板历史？ ') || exit 0
[[ $choice == '清空历史' ]] || exit 0
exec "$HOME/.cargo/bin/niri-clip" wipe

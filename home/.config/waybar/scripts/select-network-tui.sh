#!/usr/bin/env bash
# NetworkManager 的网络面板。全局使用 iwd 且安装了 impala 时打开 impala。
set -euo pipefail

if command -v impala >/dev/null && NetworkManager --print-config 2>/dev/null | awk '
    /^\[/ { section = $0 }
    /^[[:space:]]*wifi[.]backend[[:space:]]*=/ {
        sub(/^[^=]*=[[:space:]]*/, "")
        sub(/[[:space:]]+$/, "")
        if (section == "[device]") backend = $0
        if (section ~ /^\[device-/ && $0 != "iwd") mixed = 1
    }
    END { exit !(backend == "iwd" && !mixed) }
'; then
    exec impala
fi

if command -v nmtui >/dev/null; then
    exec nmtui
fi
printf '无法打开网络面板，请安装 NetworkManager 的 nmtui。\n' >&2
exit 1

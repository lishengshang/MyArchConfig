#!/bin/sh
# 右键复制通知正文。Mako 通过环境变量 id 指定通知。
set -eu

notifications=$(makoctl list -j)
body=$(printf '%s' "$notifications" | jq -ce --arg id "${1:-${id:-}}" '
    (if $id == "" then .[0] else first(.[] | select((.id | tostring) == $id)) end)
    | .body | strings | select(length > 0)
') || exit 1

# 保留正文末尾的换行。只有找到内容后才写入剪贴板。
printf '%s' "$body" | jq -jr . | wl-copy

#!/usr/bin/env bash
# 使用真实的仓库入口验证用户单元。另行安装的两个用户程序在临时目录中占位。
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/../.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
test_home="$fixture/user"
unit_dir="$repo/home/.config/systemd/user"
mkdir -p "$test_home/.cargo/bin" "$test_home/Projects/aur-local" "$fixture/run"
chmod 700 "$fixture/run"
ln -s "$repo/home/.config" "$test_home/.config"
ln -s "$repo" "$test_home/dotfiles"
ln -s /usr/bin/true "$test_home/.cargo/bin/niri-clip"

analyze() {
    env -i PATH="$PATH" HOME="$test_home" XDG_RUNTIME_DIR="$fixture/run" \
        SYSTEMD_UNIT_PATH="$unit_dir:" systemd-analyze --user "$@"
}

check_script="$test_home/Projects/aur-local/check-all.sh"
condition=(--unit=aur-local-check.service condition)
if analyze "${condition[@]}"; then echo '缺少 aur-local 时应跳过服务' >&2; exit 1; fi
printf '#!/bin/sh\nexit 0\n' > "$check_script"
if analyze "${condition[@]}"; then echo 'aur-local 脚本不可执行时应跳过服务' >&2; exit 1; fi
chmod +x "$check_script"
analyze "${condition[@]}"

# setup 与 uninstall 使用的清单必须覆盖每个仓库单元。
units=("$unit_dir"/*.service "$unit_dir"/*.timer)
diff -u <(grep -Ev '^(#|$)' "$repo/systemd-user-units.txt" | LC_ALL=C sort) \
        <(printf '%s\n' "${units[@]##*/}" | LC_ALL=C sort)
analyze verify --man=no --recursive-errors=no "${units[@]}"
printf 'systemd 用户单元验证通过: %d\n' "${#units[@]}"

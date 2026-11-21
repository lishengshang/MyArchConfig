#!/usr/bin/env bash
# 在私有配置目录测试 Fish 的首次登录与 XDG 补全路径。
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/../.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
user_dir="$fixture/home"
bin="$fixture/bin"
mkdir -p "$user_dir/.config" "$bin" "$fixture/run"
cp -R "$repo/home/.config/fish" "$user_dir/.config/fish"
for tool in fish mkdir rm date uname cat; do ln -s "$(command -v "$tool")" "$bin/$tool"; done
run() {
    env -i HOME="$user_dir" TERM=dumb LC_ALL=C SHELL=/bin/fish \
        PATH="$bin" XDG_RUNTIME_DIR="$fixture/run" "$@"
}
for mode in -c -lc -ic; do
    run fish "$mode" 'contains -- "$HOME/.local/share/fish/generated-completions" $fish_complete_path; and not contains -- /fish/generated-completions $fish_complete_path'
    run XDG_DATA_HOME="$fixture/data" fish "$mode" 'contains -- "$XDG_DATA_HOME/fish/generated-completions" $fish_complete_path'
done
echo 'FISH_PASS: 登录、交互和非交互补全路径'

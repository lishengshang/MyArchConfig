#!/usr/bin/env bash
# 在私有配置目录测试 Fish 的首次登录与 XDG 补全路径。
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/../.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
user_dir="$fixture/home"
bin="$fixture/bin"
mkdir -p "$user_dir/.config/opencode" "$bin" "$fixture/run"
echo 'DOTFILES_PRIVATE_FIXTURE=legacy' > "$user_dir/.config/opencode/.env"
cp -R "$repo/home/.config/fish" "$user_dir/.config/fish"
for tool in fish mkdir rm date uname cat; do ln -s "$(command -v "$tool")" "$bin/$tool"; done
run() {
    env -i HOME="$user_dir" TERM=dumb LC_ALL=C SHELL=/bin/fish \
        PATH="$bin" XDG_RUNTIME_DIR="$fixture/run" "$@"
}
for mode in -c -lc -ic; do
    run fish "$mode" 'not set -q DOTFILES_PRIVATE_FIXTURE'
    run fish "$mode" 'contains -- "$HOME/.local/share/fish/generated-completions" $fish_complete_path; and not contains -- /fish/generated-completions $fish_complete_path'
    run XDG_DATA_HOME="$fixture/data" fish "$mode" 'contains -- "$XDG_DATA_HOME/fish/generated-completions" $fish_complete_path'
done
paths=("$user_dir/.local/bin" "$user_dir/.local/share/uv/bin" "$user_dir/.cargo/bin" "$user_dir/.bun/bin")
mkdir -p "${paths[@]}"
expected=$(printf '%s\n' "${paths[@]}" "$bin")
for inherited in "$bin" "$(IFS=:; echo "${paths[*]}:$bin")"; do
    actual=$(run PATH="$inherited" fish -c 'source "$HOME/.config/fish/conf.d/10-paths.fish"; printf "%s\n" $PATH')
    [[ $actual == "$expected" ]] || { echo 'Fish PATH 顺序或去重失败' >&2; exit 1; }
done
echo 'FISH_PASS: 登录、交互、补全路径和 PATH 去重'

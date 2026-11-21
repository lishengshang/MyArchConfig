#!/usr/bin/env bash
# 实际调用 Fish 函数，模拟输出到标准输出及工作目录的两类工具。
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/../.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
bin="$fixture/bin"
data="$fixture/data space"
result="$data/fish/generated-completions"
mkdir -p "$bin" "$data"
for tool in fish cat env mkdir mktemp mv rm rmdir sleep; do ln -s "$(command -v "$tool")" "$bin/$tool"; done
cat > "$bin/uv" <<'MOCK'
#!/bin/sh
case "$MODE" in
    bad) echo 'if'; exit 0 ;;
    empty) exit 0 ;;
esac
echo "complete -c uv -a $MODE"
case "$MODE" in
    failed) exit 1 ;;
    waiting)
        : > "$HOME/writing"
        while test -f "$HOME/hold"; do sleep 0.02; done ;;
esac
MOCK
cat > "$bin/procs" <<'MOCK'
#!/bin/sh
case "$PWD" in "$XDG_DATA_HOME"/fish/generated-completions/.build.*) ;; *) exit 2 ;; esac
echo 'complete -c procs -a private' > procs.fish
MOCK
chmod +x "$bin"/{uv,procs}
run() {
    env -i HOME="$fixture" XDG_DATA_HOME="$data" PATH="$bin" MODE="$1" \
        MODULE="$repo/home/.config/fish/functions/fish-update-completions.fish" \
        fish --no-config -c 'source "$MODULE"; fish-update-completions --force $argv' "${@:2}"
}
run first uv procs > "$fixture/log"
grep -Fxq 'complete -c procs -a private' "$result/procs.fish"
for mode in failed empty bad; do
    if run "$mode" uv >> "$fixture/log" 2>&1; then exit 1; fi
    grep -Fxq 'complete -c uv -a first' "$result/uv.fish"
done
touch "$fixture/hold"
run waiting uv >> "$fixture/log" &
writer=$!
for ((i=0; i<150; i++)); do
    [[ -f "$fixture/writing" ]] && break
    sleep 0.02
done
[[ -f "$fixture/writing" ]]
run second uv >> "$fixture/log"
grep -Fxq 'complete -c uv -a second' "$result/uv.fish"
rm "$fixture/hold"
wait "$writer"
grep -Fxq 'complete -c uv -a waiting' "$result/uv.fish"
[[ -z $(find "$result" -mindepth 1 -name '.build.*' -print -quit) ]]
echo 'FISH_GENERATE_PASS: 失败状态、旧文件保全、并发生成和 procs 工作目录'

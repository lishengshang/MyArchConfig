#!/usr/bin/env bash
# 用同一生成器验证两种 Shell 的首次启动、升级、故障和并发读取。
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/../.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
bin="$fixture/bin"
mkdir "$bin"
for tool in cat fish mkdir mktemp mv rm sleep zsh; do ln -s "$(command -v "$tool")" "$bin/$tool"; done
cat > "$bin/starship" <<'MOCK'
#!/bin/sh
mode=$(cat "$HOME/mode")
case "$mode" in
    empty) exit 0 ;;
    invalid) echo 'if'; exit 0 ;;
esac
case "$2" in
    zsh) echo "export INIT_RESULT=$mode" ;;
    fish) echo "set -gx INIT_RESULT $mode" ;;
esac
case "$mode" in
    failed) exit 1 ;;
    waiting)
        : > "$HOME/writing"
        while test -e "$HOME/hold"; do sleep 0.02; done ;;
esac
MOCK
chmod +x "$bin/starship"

run_init() {
    local args
    # shellcheck disable=SC2016 # 变量由被测 Shell 展开。
    if [[ $shell == zsh ]]; then
        args=(zsh -dfi -c 'setopt NO_CLOBBER; source "$MODULE"; print -r -- "${INIT_RESULT:-missing}"')
    else
        args=(fish --no-config -ic 'source "$MODULE"; if set -q INIT_RESULT; echo $INIT_RESULT; else; echo missing; end')
    fi
    env -i HOME="$test_home" XDG_CACHE_HOME="$cache_root" PATH="$bin" TERM=dumb \
        MODULE="$module" "${args[@]}"
}

for shell in zsh fish; do
    test_home="$fixture/$shell"
    cache_root="$test_home/custom cache"
    mkdir "$test_home"
    module="$test_home/init.$shell"
    if [[ $shell == fish ]]; then
        cp -- "$repo/home/.config/fish/conf.d/50-tools.fish" "$module"
    else
        cp -- "$repo/home/.config/zsh/integrations.zsh" "$module"
    fi
    cache="$cache_root/$shell/init/starship.$shell"

    echo first > "$test_home/mode"
    [[ $(run_init) == first ]]
    touch -d @1 "$module" "$cache"
    touch "$bin/starship"
    echo upgraded > "$test_home/mode"
    [[ $(run_init) == upgraded ]]
    touch -d @1 "$bin/starship" "$cache"
    touch "$module"
    echo reconfigured > "$test_home/mode"
    [[ $(run_init) == reconfigured ]]
    cp -- "$cache" "$test_home/good"
    for mode in failed empty invalid; do
        echo "$mode" > "$test_home/mode"
        touch -d @1 "$cache"
        [[ $(run_init 2>/dev/null) == reconfigured ]]
        cmp -- "$test_home/good" "$cache"
    done

    echo waiting > "$test_home/mode"
    touch "$test_home/hold"
    run_init > "$test_home/result" &
    writer=$!
    for ((i=0; i<150; i++)); do
        [[ -e "$test_home/writing" ]] && break
        sleep 0.02
    done
    [[ -e "$test_home/writing" ]]
    cmp -- "$test_home/good" "$cache"
    rm -- "$test_home/hold"
    wait "$writer"
    grep -Fxq waiting "$test_home/result"
done
echo 'CACHE_PASS: Zsh 和 Fish 升级、生成失败、语法错误及写入期间的旧缓存'

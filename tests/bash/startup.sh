#!/usr/bin/env bash
# 交互式子 Bash 应加载自己的别名，同一进程重复 source 应保留用户覆盖。
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/../.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
mkdir -p "$fixture/.config/opencode"
echo 'DOTFILES_PRIVATE_FIXTURE=legacy' > "$fixture/.config/opencode/.env"
ln -s "$repo/home/.bashrc" "$fixture/.bashrc"
ln -s "$repo/home/.config/bash" "$fixture/.config/bash"
cat > "$fixture/check" <<'CHECK'
[[ ! -v DOTFILES_PRIVATE_FIXTURE ]] || exit 1
alias ls >/dev/null || exit 1
alias ls='echo local-override'
source "$HOME/.bashrc"
[[ "$(alias ls)" == *local-override* ]] || exit 1
bash --noprofile --rcfile "$HOME/.bashrc" -ic '[[ "$(alias ls)" == *--color=auto* ]]'
CHECK
if ! env -i HOME="$fixture" PATH=/usr/bin:/bin TERM=dumb \
    bash --noprofile --rcfile "$fixture/.bashrc" -ic 'source "$HOME/check"' 2>"$fixture/errors"; then
    cat "$fixture/errors" >&2
    exit 1
fi
echo 'BASH_PASS: 交互式子进程、重复加载'

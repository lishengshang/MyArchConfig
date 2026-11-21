#!/usr/bin/env bash
# 在干净的 HOME 中启动真实交互 Shell。Git 替身模拟首次克隆失败。
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")/../.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
test_home="$fixture/user"
bin="$fixture/bin"
mkdir -p "$test_home/.config/opencode" "$bin"
echo 'DOTFILES_PRIVATE_FIXTURE=legacy' > "$test_home/.config/opencode/.env"
cp -R "$root/home/.config/zsh" "$test_home/.config/zsh"
cp "$root/home/.zshenv" "$test_home/.zshenv"
ln -s /usr/bin/false "$bin/git"
for tool in zsh mkdir rm mv ls sed cat chmod date dircolors tr cksum sort uname awk getent touch; do
    ln -s "$(command -v "$tool")" "$bin/$tool"
done
env -i HOME="$test_home" PATH="$bin" zsh -c '(( ! ${+DOTFILES_PRIVATE_FIXTURE} ))'
env -i HOME="$test_home" SHELL=/bin/sh PATH="$bin" LC_ALL=C TERM=dumb \
    "$(command -v script)" -qec "zsh -di -c '(( ! \${+DOTFILES_PRIVATE_FIXTURE} )) && whence -w dot'" /dev/null > "$fixture/output"
grep -Fq 'Zinit 安装失败' "$fixture/output"
grep -Fq 'dot: function' "$fixture/output"
if grep -E 'command not found|no such file or directory|parse error' "$fixture/output"; then exit 1; fi
echo 'ZSH_PASS: 首次离线启动时基础 Shell 可用'

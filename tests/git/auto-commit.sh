#!/usr/bin/env bash
# 使用临时仓库。远程操作由本地替身记录。
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")/../.." && pwd)
if git config --file "$root/home/.gitconfig" --get-all safe.directory | grep -Fxq '*'; then
    echo '仓库配置包含全局 safe.directory 通配符' >&2
    exit 1
fi
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
test_home="$fixture/user"
repo="$test_home/dotfiles"
mkdir -p "$repo/home" "$fixture/run" "$fixture/bin"
real_git=$(command -v git)
cat > "$fixture/bin/git" <<'MOCK'
#!/bin/sh
case "$1" in
    pull|push) echo "$*" >> "$HOME/sync"; exit 0 ;;
esac
exec "$REAL_GIT" "$@"
MOCK
chmod +x "$fixture/bin/git"
isolated() {
    env -i HOME="$test_home" XDG_RUNTIME_DIR="$fixture/run" PATH="$fixture/bin:/usr/bin:/bin" \
        REAL_GIT="$real_git" GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 \
        GIT_AUTHOR_NAME=Fixture GIT_AUTHOR_EMAIL=fixture@example.invalid \
        GIT_COMMITTER_NAME=Fixture GIT_COMMITTER_EMAIL=fixture@example.invalid "$@"
}
g() { isolated "$real_git" -C "$repo" "$@"; }
auto() { isolated "$root/auto-commit.sh" "$@"; }
g init -q --template=''
echo base > "$repo/home/sample"
echo initial > "$repo/remove-me.sh"
g add -- home/sample remove-me.sh
g commit -qm fixture
before=$(g rev-parse HEAD)
echo selected > "$repo/home/sample"
g add -- home/sample
echo later > "$repo/home/sample"
auto
[[ "$(g rev-parse HEAD)" == "$before" && "$(g show :home/sample)" == selected ]]
grep -Fxq later "$repo/home/sample"
g restore --staged -- home/sample

echo config > "$repo/home/space [x]"
echo manual > "$repo/home/README.md"
rm -- "$repo/remove-me.sh"
auto
[[ "$(g show HEAD:home/sample)" == later && "$(g show 'HEAD:home/space [x]')" == config ]]
if g cat-file -e HEAD:remove-me.sh 2>/dev/null || g cat-file -e HEAD:home/README.md 2>/dev/null; then exit 1; fi
[[ ! -e "$test_home/sync" ]]
before=$(g rev-parse HEAD)
auto
[[ "$(g rev-parse HEAD)" == "$before" ]]
rm -- "$repo/home/README.md"
auto --push
diff -u <(printf '%s\n' 'pull --rebase' 'push') "$test_home/sync"
echo 'AUTOCOMMIT_PASS: 暂存区、空格和特殊路径、删除、排除项、显式同步'

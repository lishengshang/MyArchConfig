#!/usr/bin/env bash
# 测试选择、清单验证和失败状态。包管理器与构建工具均为替身。
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/../.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
test_home="$fixture/user"
packages="$test_home/dotfiles/packages"
bin="$test_home/bin"
mkdir -p "$packages/aur" "$bin" "$fixture/builds"
cp "$repo/packages/core.txt" "$packages/core.txt"
cp "$repo/packages/snapshot.exclude" "$packages/snapshot.exclude"
printf 'git\nniri\n' > "$packages/niri.txt"
echo 'reviewed-aur' > "$packages/aur/niri.txt"
printf '# native\nsnapshot-native\nopencode\ngit\n' > "$packages/pkglist.generated.txt"
printf 'snapshot-foreign\nopencode\n' > "$packages/foreign-pkglist.generated.txt"
for tool in bash awk mktemp rm ln flock; do ln -s "$(command -v "$tool")" "$bin/$tool"; done
cat > "$bin/sudo" <<'MOCK'
#!/bin/sh
exec "$@"
MOCK
cat > "$bin/pacman" <<'MOCK'
#!/bin/sh
echo "pacman $*" >> "$HOME/calls"
test ! -f "$HOME/fail-native"
MOCK
cat > "$bin/git" <<'MOCK'
#!/bin/sh
echo "$*" >> "$HOME/builds"
case "$3" in "$TMPDIR"/*) test -d "$3" ;; *) exit 1 ;; esac
MOCK
cat > "$bin/makepkg" <<'MOCK'
#!/bin/sh
test ! -f "$HOME/fail-build" && ln -s "$HOME/mock-helper" "$HOME/bin/paru"
MOCK
cat > "$test_home/mock-helper" <<'MOCK'
#!/bin/sh
echo "helper $*" >> "$HOME/calls"
MOCK
chmod +x "$bin"/{sudo,pacman,git,makepkg} "$test_home/mock-helper"

run() {
    env -i HOME="$test_home" TMPDIR="$fixture/builds" PATH="$bin" "$repo/bootstrap.sh" "$@"
}
fail() { echo "BOOTSTRAP_FAIL: $*" >&2; exit 1; }

run --dry-run > "$fixture/plan"
grep -Fxq '[dry-run] pacman -S --needed git stow zsh fish fzf' "$fixture/plan"
[[ ! -e "$test_home/calls" ]] || fail '预演调用了包管理器'
run
grep -Fxq 'pacman -S --needed --noconfirm git stow zsh fish fzf' "$test_home/calls"
run --snapshot --dry-run > "$fixture/plan"
grep -Fxq '[dry-run] pacman -S --needed snapshot-native git' "$fixture/plan"
grep -Fq 'snapshot-foreign' "$fixture/plan"
if grep -Fqw opencode "$fixture/plan"; then fail '快照恢复包含已排除的软件包'; fi
run --snapshot --profile core --dry-run > "$fixture/plan"
grep -Fxq '[dry-run] pacman -S --needed snapshot-native git stow zsh fish fzf' "$fixture/plan"

mv -- "$packages/pkglist.generated.txt" "$test_home/dotfiles/pkglist.txt"
mv -- "$packages/foreign-pkglist.generated.txt" "$test_home/dotfiles/foreign-pkglist.txt"
run --snapshot --dry-run > "$fixture/plan"
grep -Fxq '[dry-run] pacman -S --needed snapshot-native git' "$fixture/plan"
if grep -Fqw opencode "$fixture/plan"; then fail '旧版快照恢复包含已排除的软件包'; fi
rm -- "$test_home/dotfiles/"{pkglist,foreign-pkglist}.txt "$test_home/calls"
run --profile=core,niri --dry-run > "$fixture/plan"
grep -Fxq '[dry-run] pacman -S --needed git stow zsh fish fzf niri' "$fixture/plan"
grep -Fq 'reviewed-aur' "$fixture/plan"
for spec in '--profile=' '--profile=core,' '--profile=unknown' '--snapshot' '--aur-helper=invalid'; do
    if run "$spec" > "$fixture/output" 2>&1; then fail "$spec 应失败"; fi
done
[[ ! -e "$test_home/calls" ]] || fail '无效参数触发了安装'
echo 'two names' > "$packages/invalid.txt"
if run --profile invalid > "$fixture/output" 2>&1; then fail '每行应只有一个包名'; fi
grep -Fq 'invalid.txt:1' "$fixture/output"
[[ ! -e "$test_home/calls" ]] || fail '无效清单触发了安装'

touch "$test_home/fail-native"
if run --profile niri > "$fixture/output" 2>&1; then fail '官方包安装失败应返回错误'; fi
[[ ! -e "$test_home/builds" ]] || fail '官方包失败后尝试了构建'
rm -- "$test_home/fail-native"
touch "$test_home/fail-build"
if run --profile niri > "$fixture/output" 2>&1; then fail '构建失败应返回错误'; fi
grep -Fq 'paru-bin.git' "$test_home/builds"
grep -Fq 'yay-bin.git' "$test_home/builds"
[[ -z "$(ls -A "$fixture/builds")" ]] || fail '构建失败后未清理临时目录'
rm -- "$test_home/fail-build"
run --profile niri > "$fixture/output" 2>&1
grep -Fxq 'helper -S --needed --noconfirm reviewed-aur' "$test_home/calls"
[[ -z "$(ls -A "$fixture/builds")" ]] || fail '构建成功后未清理临时目录'
echo 'BOOTSTRAP_PASS: core、独立 profile、快照、包去重和失败状态'

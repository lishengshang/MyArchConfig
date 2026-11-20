#!/usr/bin/env bash
# 查询失败时保留两份旧快照。没有外部包时生成仅含头注释的文件。
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/../.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
test_home="$fixture/user"
packages="$test_home/dotfiles/packages"
mkdir -p "$packages" "$fixture/bin"
cat > "$fixture/bin/pacman" <<'MOCK'
#!/bin/sh
case "$1" in
    -Qqe) cat "$HOME/installed" ;;
    -Slq) cat "$HOME/available" ;;
    *) exit 2 ;;
esac
MOCK
chmod +x "$fixture/bin/pacman"
cat > "$fixture/bin/mv" <<'MOCK'
#!/bin/sh
if test -e "$HOME/fail-publish"; then
    case "$3" in */foreign-pkglist.generated.txt) exit 1 ;; esac
fi
exec /usr/bin/mv "$@"
MOCK
chmod +x "$fixture/bin/mv"
refresh() {
    env -i HOME="$test_home" PATH="$fixture/bin:/usr/bin:/bin" "$repo/update-pkglist.sh"
}
native="$packages/pkglist.generated.txt"
foreign="$packages/foreign-pkglist.generated.txt"
echo previous-native > "$native"
echo previous-foreign > "$foreign"
printf 'git\nlocal-build\n' > "$test_home/installed"
if refresh > "$fixture/output" 2>&1; then exit 1; fi
grep -Fxq previous-native "$native"
grep -Fxq previous-foreign "$foreign"
echo git > "$test_home/available"
touch "$test_home/fail-publish"
if refresh > "$fixture/output" 2>&1; then exit 1; fi
grep -Fxq previous-native "$native"
grep -Fxq previous-foreign "$foreign"
rm -- "$test_home/fail-publish"
refresh > "$fixture/output"
grep -Fxq git "$native"
grep -Fxq local-build "$foreign"
[[ "$native" -ef "$test_home/dotfiles/pkglist.txt" && "$foreign" -ef "$test_home/dotfiles/foreign-pkglist.txt" ]]
echo git > "$test_home/installed"
refresh > "$fixture/output"
[[ "$(wc -l < "$foreign")" == 1 ]]
grep -Fq 'foreign-pkglist.generated.txt: 0 个包' "$fixture/output"
rm -- "$test_home/dotfiles/pkglist.txt"
echo personal > "$test_home/dotfiles/pkglist.txt"
if refresh > "$fixture/output" 2>&1; then exit 1; fi
grep -Fxq personal "$test_home/dotfiles/pkglist.txt"
echo 'PKGLIST_PASS: 快照保全、空外部清单、兼容链接'

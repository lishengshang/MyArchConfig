#!/usr/bin/env bash
# 用文件级和目录级 Stow 链接检查菜单打开、刷新及现有窗口聚焦。
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/../.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
test_home="$fixture/user's home"
source_dir="$fixture/source"
niri_dir="$test_home/.config/niri"
bin="$fixture/bin"
mkdir -p "$source_dir" "$niri_dir" "$bin"
for tool in awk bash cat jq realpath touch; do
    ln -s "$(command -v "$tool")" "$bin/$tool"
done
cat > "$bin/fzf" <<'MOCK'
#!/bin/sh
if [ -f "$HOME/refresh" ]; then
    for opt do
        case "$opt" in
            --bind=ctrl-r:reload\(*\))
                command=${opt#*reload(}
                exec /bin/sh -c "${command%)}" ;;
        esac
    done
    exit 2
fi
cat
MOCK
cat > "$bin/niri" <<'MOCK'
#!/bin/sh
case "$*" in
    'msg --json windows') cat "$HOME/windows" ;;
    'msg action focus-window --id 42') touch "$HOME/focused" ;;
    *) exit 1 ;;
esac
MOCK
chmod +x "$bin/fzf" "$bin/niri"
echo '[]' > "$test_home/windows"
script="$test_home/menu entry"
ln -s "$repo/home/.config/niri/scripts/niri-binds" "$script"
menu() { env -i HOME="$test_home" PATH="$bin" "$script"; }
write_binding() {
    printf 'binds {\n  Mod+A hotkey-overlay-title="%s" { close-window; }\n}\n' "$1" > "$source_dir/new"
    mv "$source_dir/new" "$source_dir/binds.kdl"
}
write_binding first
ln -s "$source_dir/binds.kdl" "$niri_dir/binds.kdl"
ln -s "$source_dir/missing.kdl" "$source_dir/optional.kdl"
[[ $(menu) == *first ]]
write_binding second
[[ $(menu) == *second ]]
touch "$test_home/refresh"
[[ $(menu) == *second ]]
rm "$test_home/refresh"
rm "$niri_dir/binds.kdl"
rmdir "$niri_dir"
ln -s "$source_dir" "$niri_dir"
[[ $(menu) == *second ]]
mkdir "$source_dir/extra"
printf 'binds {\n  Mod+B hotkey-overlay-title="extra" { close-window; }\n}\n' > "$source_dir/extra/more.kdl"
[[ $(menu) == *extra* ]]
rm "$source_dir/extra/more.kdl"
[[ $(menu) != *extra* ]]
cat > "$bin/kitty" <<'MOCK'
#!/usr/bin/env bash
[[ $1 == --class && $2 == niri-hotkey-menu && ${!#} == --menu ]] || exit 1
exec "${@: -2}"
MOCK
chmod +x "$bin/kitty"
[[ $(menu) == *second ]]
echo '[{"app_id":"niri-hotkey-menu","id":42}]' > "$test_home/windows"
[[ -z $(menu) && -f "$test_home/focused" ]]
echo 'HOTKEY_PASS: 文件和目录链接、刷新、增删绑定、现有窗口聚焦'

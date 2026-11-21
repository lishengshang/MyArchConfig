#!/usr/bin/env bash
# 用真实 Stow 检查用户入口。systemd 和主题生成在隔离目录内记录调用。
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/../.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
test_home="$fixture/user home"
checkout="$test_home/dotfiles"
bin="$fixture/bin"
mkdir -p "$checkout" "$bin"
git -C "$repo" ls-files -z --cached --others --exclude-standard -- home |
    while IFS= read -r -d '' path; do
        if [[ -f "$repo/$path" || -L "$repo/$path" ]]; then printf '%s\0' "$path"; fi
    done | tar -C "$repo" --null -T - -cf - | tar -C "$checkout" -xf -
cp -- "$repo"/{setup.sh,uninstall.sh,systemd-user-units.txt} "$checkout"
git init -q --template='' "$checkout"

real_stow=$(command -v stow)
cat > "$bin/stow" <<'STOW'
#!/usr/bin/env bash
if [[ -e "$HOME/fail-unstow" && " $* " == *' -D '* && " $* " != *' --simulate '* ]]; then
    echo 'test: unstow failed' >&2
    exit 1
fi
exec "$REAL_STOW" "$@"
STOW
cat > "$bin/systemctl" <<'SYSTEMCTL'
#!/usr/bin/env sh
echo "$*" >> "$HOME/unit-calls"
if test -e "$HOME/fail-systemctl"; then echo 'test: systemctl failed' >&2; exit 1; fi
SYSTEMCTL
ln -s /usr/bin/true "$bin/matugen"
printf '%s\n' '#!/bin/sh' 'echo theme >> "$HOME/theme-calls"' > "$checkout/home/.config/scripts/matugen-update.sh"
chmod +x "$bin/stow" "$bin/systemctl"

run() {
    env -i HOME="$test_home" PATH="$bin:/usr/bin:/bin" REAL_STOW="$real_stow" \
        LC_ALL=C GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 "$@"
}
fail() { echo "STOW_FAIL: $*" >&2; exit 1; }
expect_failure() {
    local pattern="$1"
    shift
    if run "$@" > "$fixture/output" 2>&1; then fail "应当失败: $*"; fi
    grep -Fq -- "$pattern" "$fixture/output" || { cat "$fixture/output" >&2; fail "$pattern"; }
}
absent() { [[ ! -e "$1" && ! -L "$1" ]] || fail "意外出现 $1"; }

setup="$checkout/setup.sh"
uninstall="$checkout/uninstall.sh"
package="$checkout/home"
printf 'personal bashrc\n' > "$test_home/.bashrc"
expect_failure '.bashrc' "$setup" --dry-run
expect_failure '.bashrc' "$setup"
expect_failure '单元名称' "$setup" --enable-units=
expect_failure '找不到单元' "$setup" --enable-units=unknown.service
expect_failure '静态单元' "$setup" --enable-units=dotfiles-autocommit.service
absent "$test_home/.zshenv"
absent "$test_home/unit-calls"
grep -Fxq 'personal bashrc' "$test_home/.bashrc"
mv -- "$test_home/.bashrc" "$fixture/original"

mkdir -p "$package/.config/niri/scripts/__pycache__"
touch "$package/.config/niri/scripts/__pycache__/sample.pyc" "$package/.config/niri/colors.kdl"
run "$setup" --dry-run --enable-units > "$fixture/preview" 2>&1
grep -Fq 'enable --now dotfiles-autocommit.timer' "$fixture/preview"
if grep -Fq 'enable --now dotfiles-autocommit.service' "$fixture/preview"; then fail '预演包含静态服务'; fi
absent "$test_home/.config"
absent "$test_home/unit-calls"

retired=.config/zsh/completions/_opencode
foreign_link=.config/fish/completions/opencode.fish
old_watcher=.config/niri/scripts/auto-update-cache.sh
mkdir -p "$test_home/${retired%/*}" "$test_home/${foreign_link%/*}" "$test_home/${old_watcher%/*}"
ln -sr "$package/$retired" "$test_home/$retired"
ln -s "$fixture/personal-missing" "$test_home/$foreign_link"
echo personal > "$test_home/$old_watcher"
run "$setup" --dry-run > "$fixture/preview" 2>&1
grep -Fq "$test_home/$retired" "$fixture/preview"
[[ -L "$test_home/$retired" ]]
run "$setup"
absent "$test_home/$retired"
[[ $(readlink "$test_home/$foreign_link") == "$fixture/personal-missing" ]]
grep -Fxq personal "$test_home/$old_watcher"
for path in .zshenv .bashrc .bash_profile .bash_logout .config/niri/config.kdl \
    .config/waybar/config.jsonc .config/waybar/fallback.css .config/Code/User/settings.base.json \
    .config/systemd/user/dotfiles-autocommit.timer; do
    [[ -L "$test_home/$path" && "$test_home/$path" -ef "$package/$path" ]] || fail "$path"
done
[[ ! -L "$test_home/.config" ]] || fail '折叠了 .config'
absent "$test_home/.config/waypaper/config.ini"
absent "$test_home/.config/niri/colors.kdl"
absent "$test_home/.config/niri/scripts/__pycache__"
absent "$test_home/unit-calls"
settings="$test_home/.config/Code/User/settings.json"
for palette in fuzzel/colors.ini mako/colors.conf; do
    [[ -f "$test_home/.config/$palette" && ! -L "$test_home/.config/$palette" ]] || fail "缺少本地配色 $palette"
    absent "$package/.config/$palette"
done
printf '[colors]\n' > "$test_home/.config/fuzzel/colors.ini"
absent "$package/.config/Code/User/settings.json"
[[ ! -L "$settings" ]] && cmp "$settings" "$package/.config/Code/User/settings.base.json" || fail 'VS Code 本地副本'
mime="$test_home/.config/mimeapps.list"
[[ ! -L "$mime" ]] && cmp "$mime" "$package/.config/mimeapps.list" || fail 'MIME 初始副本'
echo 'personal association' > "$mime"

# 现有普通文件、有效外部链接和外部断链属于用户。旧版自己的断链可恢复。
echo 'personal editor settings' > "$settings"
run "$setup"
grep -Fxq 'personal editor settings' "$settings"
grep -Fxq 'personal association' "$mime"
grep -Fxq '[colors]' "$test_home/.config/fuzzel/colors.ini"
mv "$mime" "$fixture/mimeapps.list"
ln -s "$fixture/mimeapps.list" "$mime"
run "$setup"
[[ -L "$mime" && "$mime" -ef "$fixture/mimeapps.list" ]] || fail 'MIME 外部链接'
ln -sfn "$package/.config/mimeapps.list" "$mime"
run "$setup"
[[ ! -L "$mime" ]] && cmp "$mime" "$package/.config/mimeapps.list" || fail 'MIME 旧仓库链接'
cp -- "$fixture/mimeapps.list" "$mime"
mv "$settings" "$fixture/settings.json"
ln -s "$fixture/settings.json" "$settings"
run "$setup"
[[ -L "$settings" && "$settings" -ef "$fixture/settings.json" ]] || fail '有效外部链接'
mv "$fixture/settings.json" "$fixture/editor-backup"
run "$setup"
[[ -L "$settings" && "$(readlink "$settings")" == "$fixture/settings.json" ]] || fail '外部断链'
ln -sfn "$package/.config/Code/User/settings.json" "$settings"
run "$setup" --enable-units=dotfiles-autocommit.timer
[[ ! -L "$settings" ]] && cmp "$settings" "$package/.config/Code/User/settings.base.json" || fail '旧版断链'
grep -Fxq -- '--user enable --now dotfiles-autocommit.timer' "$test_home/unit-calls"
touch "$test_home/fail-systemctl"
expect_failure 'systemctl failed' "$setup" --enable-units=dotfiles-autocommit.timer
rm -- "$test_home/fail-systemctl"

run "$uninstall" --dry-run --remove-repo > "$fixture/preview" 2>&1
[[ -L "$test_home/.bashrc" && -d "$checkout" ]] || fail '卸载预演有写入'
touch "$test_home/fail-unstow"
expect_failure 'unstow failed' "$uninstall" --remove-repo --force
[[ -L "$test_home/.bashrc" && -d "$checkout" ]] || fail '撤链失败后丢失数据'
rm -- "$test_home/fail-unstow"
run "$uninstall" --force > "$fixture/output" 2>&1
absent "$test_home/.bashrc"
absent "$test_home/.config/niri/config.kdl"
[[ -f "$settings" && -d "$checkout/.git" ]] || fail '默认卸载应保留本地设置和仓库'

# 旧式折叠部署继续保留目录中的个人数据，setup 不向其中写入设置或配色。
legacy="$fixture/old home"
mkdir -p "$legacy"
cp -R -- "$checkout" "$legacy/dotfiles"
env -i HOME="$legacy" PATH=/usr/bin:/bin "$real_stow" -d "$legacy/dotfiles" -t "$legacy" home
[[ -L "$legacy/.config" ]] || fail '旧部署测试未创建目录软链'
echo personal > "$legacy/.config/Code/User/notes"
env -i HOME="$legacy" PATH="$bin:/usr/bin:/bin" REAL_STOW="$real_stow" \
    "$legacy/dotfiles/setup.sh" > "$fixture/output" 2>&1
grep -Fxq personal "$legacy/.config/Code/User/notes"
absent "$legacy/.config/Code/User/settings.json"
absent "$legacy/theme-calls"
absent "$legacy/dotfiles/home/.config/fuzzel/colors.ini"
absent "$legacy/dotfiles/home/.config/mako/colors.conf"

# 旧安装可能仍有指向当前忽略项的链接。
ln -s "$package/.config/niri/colors.kdl" "$test_home/.config/niri/colors.kdl"
expect_failure '仍有链接' "$uninstall" --remove-repo --force
rm -- "$test_home/.config/niri/colors.kdl"
run "$uninstall" --force --remove-repo > "$fixture/output" 2>&1
absent "$checkout"
[[ -f "$settings" ]] || fail '删除仓库时应保留本地设置'
grep -Fxq 'personal association' "$mime"
echo 'STOW_PASS: 预演、冲突、重复部署、单元选择、断链和卸载'

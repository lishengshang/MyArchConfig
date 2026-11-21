#!/usr/bin/env bash
# 使用本地 Git 替身覆盖首次离线、恢复后重试和已有插件管理器。
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/../.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
mkdir -p "$fixture/.config" "$fixture/bin"
cp -R "$repo/home/.config/nvim" "$fixture/.config/nvim"
cat > "$fixture/bin/git" <<'GIT'
#!/usr/bin/env bash
echo clone >> "$HOME/calls"
[[ -f "$HOME/online" ]] || { echo 'offline fixture' >&2; exit 1; }
dir="${!#}/lua/lazy"
mkdir -p "$dir"
echo 'return { setup = function(opts) vim.g.test_plugins = opts.spec[1][1] end }' > "$dir/init.lua"
GIT
chmod +x "$fixture/bin/git"
run() {
    env -i HOME="$fixture" PATH="$fixture/bin:/usr/bin:/bin" LANG=C.UTF-8 TERM=xterm \
        timeout 7 "$@"
}
status=0
run nvim --headless -n -i NONE +qa > "$fixture/log" 2>&1 || status=$?
[[ $status == 1 ]] && grep -Fq 'offline fixture' "$fixture/log" || exit 1
# 真实 TUI 在伪终端中完成启动并保存文件。
run script -qec 'nvim -n -i NONE -c "call writefile([string(has(\"nvim\"))], expand(\"~/edited\"))" -c "qa!"' /dev/null >/dev/null
grep -Fxq 1 "$fixture/edited"
touch "$fixture/online"
for _ in 1 2; do
    run nvim --headless -n -i NONE '+lua if vim.g.test_plugins ~= "LazyVim/LazyVim" then vim.cmd("cquit 2") end' +qa
done
[[ $(wc -l < "$fixture/calls") == 3 ]]
echo 'NVIM_PASS: 离线退出、交互编辑、首次安装重试和复用管理器'

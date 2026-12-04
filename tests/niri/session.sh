#!/usr/bin/env bash
# 隔离会话脚本的窗口查询、进程信号和通知。所有快照均位于临时目录。
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/../.." && pwd)
scripts="$repo/home/.config/niri/scripts"
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
test_home="$fixture/user"
data="$test_home/.local/share/nirinit"
bin="$fixture/bin"
mkdir -p "$data" "$bin" "$fixture/run" "$test_home/.cargo/bin"

cat > "$bin/pgrep" <<'MOCK'
#!/usr/bin/env bash
# 每个场景都有一个其他用户的同名进程，只有当前用户的进程才接受信号。
if [[ " $* " != *" -u $UID "* || " $* " != *" -x nirinit "* ]]; then
    echo "$0 $*" >> "$HOME/unscoped"
    exit 0
fi
if [[ ${0##*/} == pkill ]]; then
    echo "$*" >> "$HOME/signals"
    rm -f "$HOME/running"
else
    test -f "$HOME/running"
fi
MOCK
ln -s pgrep "$bin/pkill"
printf '#!/bin/sh\necho "[]"\n' > "$bin/niri"
ln -s /usr/bin/true "$bin/notify-send"
ln -s /usr/bin/false "$bin/fuzzel"
ln -s /usr/bin/true "$bin/dbus-update-activation-environment"
cat > "$bin/systemctl" <<'MOCK'
#!/bin/sh
case "$1 $2" in
    "--user import-environment") exit 0 ;;
    "--user start")
        echo "$3" >> "$HOME/units"
        test "$3" != "${FAIL_UNIT:-}" ;;
    *) exit 2 ;;
esac
MOCK
cat > "$test_home/.cargo/bin/nirinit" <<'MOCK'
#!/usr/bin/env bash
echo "$*" >> "$HOME/started"
for ((i=0; i<300; i++)); do
    [[ -f "$HOME/hold" ]] || break
    sleep 0.05
done
exit 0
MOCK
chmod +x "$bin/pgrep" "$bin/niri" "$bin/systemctl" "$test_home/.cargo/bin/nirinit"

run() {
    env -i HOME="$test_home" XDG_RUNTIME_DIR="$fixture/run" PATH="$bin:/usr/bin:/bin" "$@"
}

start() {
    run env NIRI_SOCKET="$fixture/run/$1.sock" "$scripts/nirinit-start.sh"
}
snapshot() { printf '[{"app_id":"%s"}]\n' "$1" > "$data/session.json"; }
expect_window() { jq -e --arg app "$2" 'map(.app_id) == [$app]' "$1" >/dev/null; }

expected_units=(swayidle.service niri-waybar.service awww-overview-daemon.service wallpaper-theme.service
                gtk-theme-by-time.service gtk-theme-by-time.timer random-api-wallpaper.timer)
printf '%s\n' "${expected_units[@]}" > "$fixture/expected-units"
run "$scripts/niri-session-services.sh"
cmp "$fixture/expected-units" "$test_home/units"
for failed in swayidle.service niri-waybar.service awww-overview-daemon.service \
              wallpaper-theme.service gtk-theme-by-time.service gtk-theme-by-time.timer; do
    : > "$test_home/units"
    if run env FAIL_UNIT="$failed" "$scripts/niri-session-services.sh"; then exit 1; fi
    cmp "$fixture/expected-units" "$test_home/units"
done

snapshot previous
if run "$scripts/nirinit-start.sh" > "$fixture/log" 2>&1; then exit 1; fi
expect_window "$data/session.json" previous
touch "$fixture/run/nirinit-frozen-$UID"  # 旧版本使用空标记
start first
expect_window "$data/session.prev.json" previous
[[ ! -e "$data/session.json" ]]
snapshot interrupted
start first
expect_window "$data/session.prev.json" previous
expect_window "$data/session.interrupted.json" interrupted
snapshot next-login
start second
expect_window "$data/session.prev.json" next-login
echo '[]' > "$data/session.json"
start third
expect_window "$data/session.prev.json" next-login
echo 'broken' > "$data/session.json"
start fourth >> "$fixture/log" 2>&1
expect_window "$data/session.prev.json" next-login
grep -Fxq broken "$data"/session.invalid.*.json
snapshot login-fallback
run env XDG_SESSION_ID=5 "$scripts/nirinit-start.sh"
expect_window "$data/session.prev.json" login-fallback

# 保存进程存活时，再次调用入口不得启动第二个实例或移动快照。
touch "$test_home/hold"
launches=$(wc -l < "$test_home/started")
start fifth >> "$fixture/log" 2>&1 &
first=$!
for ((i=0; i<100; i++)); do
    if (( $(wc -l < "$test_home/started") > launches )); then break; fi
    sleep 0.02
done
if flock -n "$fixture/run/nirinit-start-$UID.lock" true; then exit 1; fi
snapshot in-use
start fifth
expect_window "$data/session.json" in-use
rm -- "$test_home/hold"
wait "$first"

run "$scripts/nirinit-flush.sh" > "$fixture/log"
[[ ! -e "$test_home/signals" && ! -e "$test_home/unscoped" ]]
touch "$test_home/running"
run "$scripts/nirinit-flush.sh" >> "$fixture/log"
[[ ! -e "$test_home/running" && -s "$test_home/signals" && ! -e "$test_home/unscoped" ]]

touch "$test_home/hold"
printf '[{"app_id":"example"}]\n' > "$data/session.prev.json"
run "$scripts/nirinit-restore.sh" >> "$fixture/log" 2>&1
jq -e 'map(.app_id) == ["example"]' "$data/session.json" >/dev/null
[[ -s "$test_home/started" && ! -e "$test_home/unscoped" ]]
if flock -n "$fixture/run/nirinit-start-$UID.lock" true; then exit 1; fi
start sixth
expect_window "$data/session.json" example
echo 'NIRI_PASS: 登录服务故障隔离、跨会话冻结、重复启动、中断与损坏恢复、进程用户范围'

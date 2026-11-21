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
cat > "$test_home/.cargo/bin/nirinit" <<'MOCK'
#!/usr/bin/env bash
echo "$*" >> "$HOME/started"
if [[ -f "$HOME/hold" ]]; then exec sleep 3; fi
exit 0
MOCK
chmod +x "$bin/pgrep" "$bin/niri" "$test_home/.cargo/bin/nirinit"

run() {
    env -i HOME="$test_home" XDG_RUNTIME_DIR="$fixture/run" PATH="$bin:/usr/bin:/bin" "$@"
}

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
echo 'NIRI_PASS: 退出和恢复只向当前用户的进程发送信号'

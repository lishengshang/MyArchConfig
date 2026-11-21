#!/usr/bin/env bash
# Niri 启动时保存上一会话的快照。Mod+Shift+G 从 session.prev.json 恢复窗口。
set -euo pipefail

NIRINIT_BIN="$HOME/.cargo/bin/nirinit"
SAVE_INTERVAL=1800
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/nirinit"
RUNTIME_DIR="${XDG_RUNTIME_DIR:-$DATA_DIR}"
SESSION_FILE="$DATA_DIR/session.json"
PREV_FILE="$DATA_DIR/session.prev.json"
MARKER="$RUNTIME_DIR/nirinit-frozen-$UID"

for cmd in jq flock pgrep; do
    command -v "$cmd" >/dev/null || { echo "会话快照需要 $cmd" >&2; exit 1; }
done
[[ -x "$NIRINIT_BIN" ]] || { echo "无法执行 $NIRINIT_BIN" >&2; exit 1; }

if [[ -n ${NIRI_SOCKET:-} ]]; then
    session="socket:$NIRI_SOCKET"
elif [[ -n ${XDG_SESSION_ID:-} ]]; then
    session="login:$XDG_SESSION_ID"
else
    echo '无法识别当前 Niri 会话' >&2
    exit 1
fi

mkdir -p "$DATA_DIR"
# fd 8 与手动恢复互斥。fd 9 由保存进程持有，直到进程退出。
exec 8>"$RUNTIME_DIR/nirinit-restore-$UID.lock"
flock -n 8 || exit 0
exec 9>"$RUNTIME_DIR/nirinit-start-$UID.lock"
flock -n 9 || exit 0
# 升级前启动的保存进程尚未持有 fd 9。
if pgrep -u "$UID" -x nirinit >/dev/null; then exit 0; fi

previous=''
if [[ -f "$MARKER" ]]; then previous=$(<"$MARKER"); fi
if [[ -f "$SESSION_FILE" ]]; then
    if ! windows=$(jq -se 'select(length == 1) | .[0] | arrays | length' "$SESSION_FILE"); then
        damaged=$(mktemp "$DATA_DIR/session.invalid.XXXXXXXX.json")
        mv -- "$SESSION_FILE" "$damaged"
        echo "无法解析的会话快照已保存在 $damaged" >&2
    elif (( windows > 0 )); then
        destination="$PREV_FILE"
        if [[ "$session" == "$previous" && -s "$PREV_FILE" ]]; then
            # 保存进程在本次会话中意外退出。保留已冻结的上一会话和中断前的窗口。
            destination="$DATA_DIR/session.interrupted.json"
        fi
        mv -f -- "$SESSION_FILE" "$destination"
    fi
fi
printf '%s\n' "$session" > "$MARKER"

exec "$NIRINIT_BIN" --save-interval "$SAVE_INTERVAL" 8>&-

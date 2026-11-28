#!/usr/bin/env bash
# Resident wallpaper/theme worker. Requests are written atomically by
# wallpaper-post-command.sh; this process coalesces bursts and handles only
# the newest request.
set -Eeuo pipefail

MATUGEN_UPDATE="$HOME/.config/scripts/matugen-update.sh"
BLUR_UPDATE="$HOME/.config/scripts/niri-set-overview-blur-dark-bg.sh"
RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
REQUEST_DIR="$RUNTIME_DIR/wallpaper-theme"
REQUEST_FILE="$REQUEST_DIR/request"
APPEARANCE_FILE="$REQUEST_DIR/appearance"
REQUEST_CHECK_SECONDS=2
RETRY_DELAY_SECONDS=4
MAX_ATTEMPTS=3

# Guard direct invocations and sessions with an older, still enabled unit.
if [[ ${XDG_CURRENT_DESKTOP:-} != niri ]] || ! pgrep -u "$UID" -x niri >/dev/null 2>&1; then
    exit 0
fi

mkdir -p "$REQUEST_DIR"

apply_colors() {
    local operation wallpaper
    local -a options=()
    {
        IFS= read -r operation || true
        IFS= read -r wallpaper || true
    } <<< "$1"
    case "$operation" in
        force) options+=(-f) ;;
        appearance) options+=(--appearance) ;;
    esac
    [[ -z "$wallpaper" ]] || options+=("$wallpaper")
    "$MATUGEN_UPDATE" "${options[@]}"
}

watch_pid=""
stop_watcher() {
    if [[ -n "$watch_pid" ]]; then
        exec {watch_fd}<&-
        kill "$watch_pid" 2>/dev/null || true
        wait "$watch_pid" 2>/dev/null || true
        watch_pid=""
    fi
}

wait_for_request() {
    if [[ -n "$watch_pid" ]]; then
        local status
        IFS= read -r -t "$REQUEST_CHECK_SECONDS" -u "$watch_fd" _ && return 0
        status=$?
        # A timeout also checks for a request written before the watch was ready.
        (( status > 128 )) && return 0
        stop_watcher
        printf '壁纸请求监听已退出，改用轮询。\n' >&2
    fi
    sleep "$REQUEST_CHECK_SECONDS"
}

trap stop_watcher EXIT
trap 'exit 0' TERM INT
exec {watch_fd}< <(exec inotifywait -m -q -e close_write,moved_to --include '(^|/)(request|appearance)$' "$REQUEST_DIR")
watch_pid=$!

last_request=""
last_appearance=""
appearance_pending=false
pending_request=""
attempt=0
retry_at=-1
while :; do
    current_request=""
    if [[ -r "$REQUEST_FILE" ]]; then
        current_request=$(< "$REQUEST_FILE") 2>/dev/null || true
    fi
    if [[ -n "$current_request" && "$current_request" != "$last_request" ]]; then
        last_request="$current_request"
        pending_request="$current_request"
        attempt=0
        retry_at=$SECONDS
    fi

    if [[ -r "$APPEARANCE_FILE" ]]; then
        appearance=$(< "$APPEARANCE_FILE") 2>/dev/null || appearance=""
        if [[ -n "$appearance" && "$appearance" != "$last_appearance" ]]; then
            last_appearance="$appearance"
            appearance_pending=true
            # A successful wallpaper render also resolves the latest appearance.
            if (( retry_at < 0 )); then
                pending_request=appearance
                attempt=0
                retry_at=$SECONDS
            fi
        fi
    fi

    if (( retry_at >= 0 && SECONDS >= retry_at )); then
        (( attempt += 1 ))
        if apply_colors "$pending_request"; then
            appearance_pending=false
            retry_at=-1
        else
            status=$?
            if (( attempt < MAX_ATTEMPTS )); then
                delay=$((RETRY_DELAY_SECONDS * attempt))
                retry_at=$((SECONDS + delay))
                printf 'Matugen 失败（退出码 %s，第 %s 次），%s 秒后重试。\n' "$status" "$attempt" "$delay" >&2
            elif [[ "$appearance_pending" == true && "$pending_request" != appearance ]]; then
                printf '壁纸主题更新失败（退出码 %s），改为同步当前壁纸的明暗。\n' "$status" >&2
                pending_request=appearance
                attempt=0
                retry_at=$SECONDS
            else
                retry_at=-1
                printf 'Matugen 失败（退出码 %s），%s 次尝试用尽，等待新请求。\n' "$status" "$attempt" >&2
            fi
        fi

        # 概览模糊按当前壁纸单独更新，与 Matugen 是否重试无关。
        if (( attempt == 1 )) && [[ "$pending_request" != appearance ]]; then
            "$BLUR_UPDATE" || printf 'Niri 概览模糊更新失败（退出码 %s）。\n' "$?" >&2
        fi
        continue
    fi
    wait_for_request
done

#!/bin/bash
# Waybar 常驻模块。按小时、包数据库变更或 SIGUSR1 刷新。
set -euo pipefail

CACHE_DIR="$HOME/.cache/shorin-check-arch-updates"
CACHE_FILE="$CACHE_DIR/updates.json"
LOCK_FILE="${XDG_RUNTIME_DIR:-$CACHE_DIR}/waybar-updates.lock"
MAX_LINES=50
CHECK_INTERVAL=3600
SLEEP_INTERVAL=60
PACMAN_DB="/var/lib/pacman/local"
LOCAL_REPO_DB="${LOCAL_REPO_DB:-$HOME/Projects/aur-local/repo/aur-local.db.tar.zst}"
mkdir -p "$CACHE_DIR"

AUR_HELPER=""
for helper in paru yay; do
    if command -v "$helper" >/dev/null; then AUR_HELPER=$helper; break; fi
done

FORCE_UPDATE=0
trap 'FORCE_UPDATE=1' USR1

cache_fresh() {
    [[ -s "$CACHE_FILE" && ! "$PACMAN_DB" -nt "$CACHE_FILE" && ! "$LOCAL_REPO_DB" -nt "$CACHE_FILE" ]] || return 1
    local modified
    modified=$(stat -c %Y "$CACHE_FILE") || return 1
    (( $(date +%s) - modified < CHECK_INTERVAL - 10 ))
}

cache_version() { stat -c '%i:%y' "$CACHE_FILE" 2>/dev/null || true; }

emit_cache() {
    [[ -s "$CACHE_FILE" ]] && jq -esc --argjson stale "$1" '
        select(length == 1) | .[0] | objects | select([.text, .alt, .tooltip] | all(type == "string"))
        | if $stale then .class = "stale" | .tooltip = "Update check failed. Last result:\n" + .tooltip
          else . end
    ' "$CACHE_FILE" 2>/dev/null
}

perform_update_check() (
    local stage status=0 name
    stage=$(mktemp -d "$CACHE_DIR/.updates.XXXXXXXX") || return 1
    trap 'rm -rf -- "$stage"' EXIT

    checkupdates > "$stage/updates-repo.txt" || status=$?
    case $status in
        0) ;;
        2) : > "$stage/updates-repo.txt" ;;  # checkupdates 明确报告无更新
        *) return 1 ;;
    esac
    : > "$stage/updates-aur.txt" || return 1
    if [[ -n "$AUR_HELPER" ]]; then
        status=0
        "$AUR_HELPER" -Qua > "$stage/updates-aur.txt" 2> "$stage/aur.err" || status=$?
        if (( status )); then
            # paru 查询无更新时会以 1 静默退出。带诊断或部分结果的失败应保留缓存。
            [[ $status == 1 && ! -s "$stage/aur.err" && ! -s "$stage/updates-aur.txt" ]] || return 1
        fi
    fi

    jq -Rnc --argjson limit "$MAX_LINES" '
        [inputs | select(test("\\S"))] as $rows | ($rows | length) as $n
        | if $n == 0 then {text:"", alt:"updated", tooltip:"System is up to date"}
          else {text:($n|tostring), alt:"has-updates", tooltip:
            (($rows[:$limit] | map(@html) | join("\n")) +
             (if $n > $limit then "\n----------------\n<b>⚠️ ... and \($n - $limit) more updates</b>"
              else "" end))} end
    ' "$stage/updates-repo.txt" "$stage/updates-aur.txt" > "$stage/updates.json" || return 1

    # Waybar 在锁外读取 JSON，最后一次 rename 才发布查询结果。
    for name in updates-repo.txt updates-aur.txt updates.json; do
        mv -fT -- "$stage/$name" "$CACHE_DIR/$name" || return 1
    done
)

run_check() {
    if (( ! FORCE_UPDATE )) && cache_fresh && emit_cache false; then return; fi

    local before stale=false
    trap '' USR1
    FORCE_UPDATE=0
    before=$(cache_version)
    if ! (
        flock -x -w 120 9 || exit 1
        # 等待时其他实例可能已发布了新结果。
        if [[ -s "$CACHE_FILE" && "$(cache_version)" != "$before" ]]; then exit 0; fi
        perform_update_check
    ) 9>"$LOCK_FILE"; then
        stale=true
        FORCE_UPDATE=1
    fi
    trap 'FORCE_UPDATE=1' USR1

    if ! emit_cache "$stale"; then
        FORCE_UPDATE=1
        printf '%s\n' '{"text":"?", "alt":"error", "tooltip":"Update check failed"}'
    fi
}

while true; do
    run_check
    sleep "$SLEEP_INTERVAL" &
    sleeper=$!
    wait "$sleeper" || { kill "$sleeper" 2>/dev/null || true; wait "$sleeper" 2>/dev/null || true; }
done

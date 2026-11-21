#!/usr/bin/env bash
# 每块屏先显示十格静态条。取得锁的实例负责频谱，其余实例等待接管。
set -uo pipefail
bars=10
levels=(▁ ▂ ▃ ▄ ▅ ▆ ▇ █)
runtime=${XDG_RUNTIME_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/waybar}
mkdir -p -- "$runtime" || exit 1
config="$runtime/waybar_cava_config"
printf -v idle '%*s' "$bars" ''
idle=${idle// /${levels[0]}}
printf '%s\n' "$idle"

cava_pid=''
subscriber=''
lock_waiter=''
stop_child() {
    [[ -n "$1" ]] || return 0
    kill "$1" 2>/dev/null || :
    wait "$1" 2>/dev/null || :
}
stop_cava() {
    [[ -n "$cava_pid" ]] || return 0
    # 断流的 Pulse 客户端可能卡在 futex，收到 TERM 后仍不退出。
    if kill "$cava_pid" 2>/dev/null; then
        for _ in {1..10}; do
            kill -0 "$cava_pid" 2>/dev/null || break
            sleep 0.1
        done
        if grep -Eq "^PPid:[[:space:]]*${BASHPID}$" "/proc/$cava_pid/status" 2>/dev/null; then
            kill -KILL "$cava_pid" 2>/dev/null || :
        fi
    fi
    wait "$cava_pid" 2>/dev/null || :
    cava_pid=''
}
cleanup() {
    stop_child "$lock_waiter"
    stop_cava
    stop_child "$subscriber"
}
trap cleanup EXIT
trap 'exit 0' HUP INT TERM

# flock 在同一个打开的文件上加锁。wait 可被信号打断，拔掉待机屏即可取消排队。
exec 9>"$runtime/cava.sh.lock"
setpriv --pdeathsig TERM flock -x 9 &
lock_waiter=$!
wait "$lock_waiter" || exit 1
lock_waiter=''

refresh_spectrum() {
    if ! LC_ALL=C pactl -f json list sink-inputs | jq -e 'any(.[]; .corked == false)' >/dev/null; then
        if [[ -n "$cava_pid" ]]; then
            stop_cava
            printf '%s\n' "$idle"
        fi
        return
    fi

    if [[ -n "$cava_pid" ]] && kill -0 "$cava_pid" 2>/dev/null; then
        # 唤醒后进程有时仍在，录音流却已消失。新流注册需要短暂的宽限期。
        if (( SECONDS < check_stream_after )) ||
            LC_ALL=C pactl -f json list source-outputs |
                jq -e --arg pid "$cava_pid" 'any(.[]; (.properties["application.process.id"] | tostring) == $pid)' >/dev/null; then
            return
        fi
    fi
    stop_cava
    setpriv --pdeathsig KILL cava -p "$config" > >(exec sed -u "$translate") &
    cava_pid=$!
    check_stream_after=$((SECONDS + 3))
}

visualize() {
    local translate='s/;//g;' i event result fd check_stream_after=0
    local -a read_timeout
    for i in "${!levels[@]}"; do
        translate+="s/$i/${levels[i]}/g;"
    done

    cat > "$config" <<EOF || return 1
[general]
bars = $bars
[input]
method = pulse
source = auto
[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = $((${#levels[@]} - 1))
EOF

    while :; do
        coproc EVENTS { LC_ALL=C exec setpriv --pdeathsig TERM pactl subscribe; }
        subscriber=$EVENTS_PID
        exec {fd}<&"${EVENTS[0]}"
        refresh_spectrum
        # 订阅建立与首次查询可能交错，启动后补查一次。此后静音时阻塞等事件。
        read_timeout=(-t 1)
        while :; do
            if IFS= read -r -u "$fd" "${read_timeout[@]}" event; then
                [[ $event == *' on sink-input #'* || $event == *' on server #'* ]] || continue
            else
                result=$?
                (( result > 128 )) || break
            fi
            refresh_spectrum
            read_timeout=()
            [[ -z "$cava_pid" ]] || read_timeout=(-t 2)
        done
        exec {fd}<&-
        stop_child "$subscriber"
        subscriber=''
        stop_cava
        printf '%s\n' "$idle"
        sleep 2  # Pulse 服务离线时退避后重连
    done
}

# Bash 在函数返回前保留锁，关闭传给所有外部程序的 FD。即便 Cava 被重新托管也无法占锁。
visualize 9>&-

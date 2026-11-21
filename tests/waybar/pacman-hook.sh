#!/usr/bin/env bash
# 在隔离的 PID 空间与 pacman 数据库里验证包事务后的通知。
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/../.." && pwd)
hook=/etc/pacman.d/hooks/waybar-updates-refresh.hook
source_hook="$repo/home/.config/waybar/scripts/waybar-updates-refresh.hook"

exec bwrap --unshare-all --uid 0 --gid 0 --cap-add CAP_SYS_CHROOT --die-with-parent \
    --clearenv --setenv PATH /usr/bin --setenv HOME /tmp --setenv LC_ALL C \
    --ro-bind /usr /usr --symlink usr/bin /bin --symlink usr/lib /lib --symlink usr/lib /lib64 \
    --proc /proc --dev /dev --tmpfs /tmp --tmpfs /etc --tmpfs /usr/share/libalpm/hooks \
    --dir /etc/pacman.d/hooks --ro-bind "$source_hook" "$hook" \
    --dir /var/lib/pacman/local --dir /var/cache/pacman/pkg --dir /var/log --dir /opt \
    --chdir /tmp /bin/bash -s <<'FIXTURE'
set -euo pipefail
printf 'root:x:0:0:root:/tmp:/bin/sh\n' > /etc/passwd
printf 'root:x:0:\n' > /etc/group
printf '[options]\nArchitecture = auto\nLocalFileSigLevel = Never\n' > /etc/pacman.conf

make_package() {
    local version=$1
    mkdir -p build/opt
    printf 'pkgname = waybar-hook-fixture\npkgver = %s-1\npkgdesc = Test fixture\narch = any\n' \
        "$version" > build/.PKGINFO
    printf '%s\n' "$version" > build/opt/waybar-hook-fixture
    bsdtar -cf "/tmp/fixture-$version.pkg.tar" -C build .PKGINFO opt/waybar-hook-fixture
}
transaction() {
    local log
    if ! log=$(pacman --noconfirm "$@" 2>&1) || [[ $log == *'error:'* ]]; then
        printf '%s\n' "$log" >&2
        return 1
    fi
}
make_package 1
make_package 2

# Waybar 直接启动更新脚本。另开一个只读取同一文件的子进程，应能跨事务存活。
printf 'waybar' > /proc/self/comm
worker='/tmp/home with spaces/.config/waybar/scripts/check-updates.sh'
mkdir -p -- "$(dirname -- "$worker")"
cat > "$worker" <<'WORKER'
#!/bin/bash
trap 'echo refreshed' USR1
echo ready
while :; do IFS= read -r _ || :; done
WORKER
chmod +x "$worker"
coproc CHECKER { exec "$worker"; }
checker_pid=$!
exec {output}<&"${CHECKER[0]}"
tail -f "$worker" >/dev/null &
reader=$!
read_event() {
    local event
    if ! IFS= read -r -t 3 -u "$output" event || [[ $event != "$1" ]]; then
        printf '等待更新进程输出 %s，实际收到 %s\n' "$1" "${event:-（无）}" >&2
        return 1
    fi
    kill -0 "$reader"
}
read_event ready
transaction -U /tmp/fixture-1.pkg.tar
read_event refreshed
transaction -U /tmp/fixture-2.pkg.tar
read_event refreshed
transaction -R waybar-hook-fixture
read_event refreshed

printf 'hook-test' > /proc/self/comm
transaction -U /tmp/fixture-1.pkg.tar
if IFS= read -r -t 0.2 -u "$output" _; then
    echo '无 Waybar 时意外通知了独立的更新进程' >&2
    exit 1
fi
kill "$checker_pid" "$reader"
wait "$checker_pid" "$reader" || true
echo 'HOOK_PASS: 安装、升级与卸载均即时通知，其他子进程及独立实例不受影响'
FIXTURE

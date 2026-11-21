#!/usr/bin/env bash
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/../.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
mkdir "$fixture/bin"
cat > "$fixture/bin/makoctl" <<'MOCK'
#!/bin/sh
test ! -f "$HOME/offline" && cat "$HOME/notifications"
MOCK
cat > "$fixture/bin/wl-copy" <<'MOCK'
#!/bin/sh
cat > "$HOME/clipboard"
MOCK
chmod +x "$fixture/bin/"*
copy="$repo/home/.config/mako/copy-notification.sh"
run() { env -i HOME="$fixture" PATH="$fixture/bin:/usr/bin:/bin" "$@"; }
echo '[{"id":1,"body":"first"},{"id":2,"body":"line 1\nline 2\n"},{"id":3,"body":null}]' > "$fixture/notifications"
run "$copy"
[[ $(<"$fixture/clipboard") == first ]]
run id=2 "$copy"
printf 'line 1\nline 2\n' > "$fixture/expected"
cmp "$fixture/expected" "$fixture/clipboard"
for missing in 3 77 ""; do
    if [[ -z $missing ]]; then echo '[]' > "$fixture/notifications"; fi
    if run "$copy" "$missing"; then exit 1; fi
    cmp "$fixture/expected" "$fixture/clipboard"
done
touch "$fixture/offline"
if run "$copy"; then exit 1; fi
cmp "$fixture/expected" "$fixture/clipboard"
echo 'MAKO_PASS: 通知选择、多行正文和失败时的剪贴板保全'

#!/usr/bin/env bash
# Test the normal Niri appearance entry points with a fake clock and GSettings.
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/../.." && pwd)
scripts="$repo/home/.config/scripts"
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
test_home="$fixture/home"
bin="$fixture/bin"
runtime="$fixture/run"
mkdir -p "$bin" "$runtime" "$test_home/.config/niri" "$test_home/.cache/matugen-strategy"
cp -- "$repo/home/.config/niri/dconf-profile" "$test_home/.config/niri/dconf-profile"

cat > "$bin/date" <<'MOCK'
#!/bin/sh
test "$1" = +%H && printf '%s\n' "$TEST_HOUR"
MOCK
cat > "$bin/pgrep" <<'MOCK'
#!/bin/sh
test "$*" = "-u $(id -u) -x niri" && test "${NIRI_RUNNING:-}" != no
MOCK
cat > "$bin/gsettings" <<'MOCK'
#!/bin/sh
set -eu
test "$DCONF_PROFILE" = "$HOME/.config/niri/dconf-profile"
test "$2" = org.gnome.desktop.interface
case "$3" in color-scheme|gtk-theme) ;; *) exit 1 ;; esac
test "$1" = set
printf "'%s'\n" "$4" > "$HOME/$3"
printf '%s %s\n' "$3" "$4" >> "$HOME/writes"
MOCK
cat > "$bin/fuzzel" <<'MOCK'
#!/bin/sh
awk -v label="$MENU_CHOICE" 'index($0, label) { print; found = 1 } END { exit !found }'
MOCK
chmod +x "$bin/"*

run() {
    local desktop=$1 hour=$2
    shift 2
    env -i HOME="$test_home" PATH="$bin:$PATH" LANG=C XDG_RUNTIME_DIR="$runtime" \
        XDG_CURRENT_DESKTOP="$desktop" TEST_HOUR="$hour" "$@"
}

apply="$scripts/gtk-theme-by-time.sh"
menu="$scripts/matugen-select-type.sh"
state="$test_home/.local/state/niri/appearance-mode"
request="$runtime/wallpaper-theme/request"
appearance="$runtime/wallpaper-theme/appearance"

# Niri may still be visible during a desktop handoff. KDE must not save or apply a policy.
run KDE 12 "$apply" light
run niri 12 env NIRI_RUNNING=no "$apply"
[[ ! -e "$state" && ! -e "$appearance" && ! -e "$test_home/writes" ]]

# Appearance requests leave pending wallpaper changes untouched.
run niri 06 "$scripts/wallpaper-post-command.sh" --force
saved_request=$(< "$request")
run niri 06 "$apply"
[[ $(< "$test_home/color-scheme") == "'prefer-dark'" ]]
last_appearance=$(< "$appearance")
run niri 06 "$apply"
[[ $(< "$test_home/color-scheme") == "'prefer-dark'" ]]
[[ $(< "$appearance") != "$last_appearance" && $(< "$request") == "$saved_request" ]]

run niri 07 "$apply"
[[ $(< "$test_home/color-scheme") == "'prefer-light'" ]]
run niri 17 "$apply"
[[ $(< "$test_home/color-scheme") == "'prefer-light'" ]]
run niri 18 "$apply"
[[ $(< "$test_home/color-scheme") == "'prefer-dark'" ]]

printf 'light\n' > "$test_home/.cache/matugen-strategy/mode"
run niri 21 "$apply"
[[ $(< "$test_home/color-scheme") == "'prefer-light'" ]]
run niri 21 env MENU_CHOICE='>> Automatic' "$menu"
[[ $(< "$state") == auto && $(< "$test_home/color-scheme") == "'prefer-dark'" ]]
run niri 09 env MENU_CHOICE='>> Always dark' "$menu"
run niri 12 "$apply"
[[ $(< "$state") == dark && $(< "$test_home/color-scheme") == "'prefer-dark'" ]]
run niri 21 env MENU_CHOICE='>> Always light' "$menu"
[[ $(< "$state") == light && $(< "$test_home/color-scheme") == "'prefer-light'" ]]

mv -- "$test_home/.config/niri/dconf-profile" "$fixture/dconf-profile"
if run niri 09 "$apply" 2> "$fixture/expected-error"; then exit 1; fi
grep -q 'Missing Niri dconf profile' "$fixture/expected-error"
printf '%s\n' 'NIRI_APPEARANCE_PASS: time boundaries, menu, legacy policy, idempotence, Plasma isolation, wallpaper request'

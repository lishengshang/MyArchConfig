#!/usr/bin/env bash
#
# fcitx5-session-theme.sh — 按会话类型选择 Fcitx5 ClassicUI 主题。
#
# 功能: 原子更新运行时 classicui.conf，并让正在运行的 ClassicUI 重读主题。
# 用法: $0 niri [light|dark] [--refresh] | kde
# Niri 启动读取 Matugen 的明暗状态。换壁纸时 --refresh 强制重读已更新的主题。
#
# Select the Fcitx5 ClassicUI theme for the current desktop session.
set -Eeuo pipefail

session="${1:-}"
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/fcitx5/conf"
mode="${2:-}"
refresh="${3:-}"
case "$session" in
    niri)
        if [[ -z "$mode" ]]; then
            mode_file="$HOME/.cache/matugen-strategy/mode"
            mode=dark
            if [[ -r "$mode_file" ]] && grep -Eq '^[[:space:]]*light[[:space:]]*$' "$mode_file"; then
                mode=light
            fi
        fi
        if [[ "$mode" != light && "$mode" != dark ]] ||
            [[ -n "$refresh" && "$refresh" != --refresh ]] || (( $# > 3 )); then
            printf '用法: %s niri [light|dark] [--refresh]\n' "$0" >&2
            exit 2
        fi
        ;;
    kde)
        if (( $# != 1 )); then
            printf '用法: %s kde\n' "$0" >&2
            exit 2
        fi
        ;;
    *) printf '用法: %s niri [light|dark] [--refresh] | kde\n' "$0" >&2; exit 2 ;;
esac

target="$config_dir/classicui.conf"
profile="$config_dir/classicui-$session.conf"
mkdir -p -- "$config_dir"
exec {profile_lock}>"$config_dir/.classicui.lock"
flock -x "$profile_lock"
tmp=$(mktemp "$config_dir/.classicui.conf.XXXXXX")
trap 'rm -f -- "$tmp"' EXIT

# Returning from KDE uses the Niri defaults. An existing Niri profile keeps
# the user's settings outside the theme keys.
if [[ "$session" == niri && -f "$target" ]] &&
    ! grep -Eq '^[[:space:]]*Theme[[:space:]]*=[[:space:]]*plasma[[:space:]]*$' "$target"; then
    profile="$target"
fi
if [[ ! -r "$profile" ]]; then
    printf 'Fcitx5 profile not readable: %s\n' "$profile" >&2
    exit 1
fi

if [[ "$session" == niri ]]; then
    theme="Matugen-${mode^}"
    # Share the explicit selection with GTK's client-side panel, which reads Theme.
    awk -v theme="$theme" '
        /^[[:space:]]*Theme[[:space:]]*=/ { print "Theme=" theme; found_theme = 1; next }
        /^[[:space:]]*DarkTheme[[:space:]]*=/ { print "DarkTheme=Matugen-Dark"; found_dark_theme = 1; next }
        /^[[:space:]]*UseDarkTheme[[:space:]]*=/ { print "UseDarkTheme=False"; found_selector = 1; next }
        { print }
        END {
            if (!found_theme) print "Theme=" theme
            if (!found_dark_theme) print "DarkTheme=Matugen-Dark"
            if (!found_selector) print "UseDarkTheme=False"
        }
    ' "$profile" >"$tmp"
else
    theme=plasma
    cp -- "$profile" "$tmp"
fi

if ! cmp -s "$tmp" "$target"; then
    mv -Tf -- "$tmp" "$target"
elif [[ "$refresh" != --refresh ]]; then
    exit 0
fi

# Query the bus daemon so an absent Fcitx5 stays absent.
if ! owner=$(busctl --user --timeout=2s call org.freedesktop.DBus /org/freedesktop/DBus \
    org.freedesktop.DBus NameHasOwner s org.fcitx.Fcitx5); then
    printf 'Fcitx5 ClassicUI: cannot check session D-Bus ownership\n' >&2
    exit 1
fi
if [[ "$owner" == 'b false' ]]; then
    printf 'Fcitx5 ClassicUI theme saved for next launch: %s\n' "$theme"
    exit 0
fi
if ! busctl --user --timeout=2s --auto-start=no call org.fcitx.Fcitx5 /controller \
    org.fcitx.Fcitx.Controller1 ReloadAddonConfig s classicui; then
    printf 'Fcitx5 ClassicUI: could not reload theme %s\n' "$theme" >&2
    exit 1
fi

printf 'Fcitx5 ClassicUI theme reloaded: %s\n' "$theme"

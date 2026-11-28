#!/usr/bin/env bash
# Submit a wallpaper/theme update to the resident user service.  Waypaper's
# post_command must return immediately; the service performs all heavy work.
set -Eeuo pipefail

WAYPAPER_CONFIG="$HOME/.config/waypaper/config.ini"
RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
REQUEST_DIR="$RUNTIME_DIR/wallpaper-theme"
REQUEST_FILE="$REQUEST_DIR/request"
FORCE=false

mkdir -p "$REQUEST_DIR"
if [[ "${1:-}" == --appearance ]]; then
    # Keep appearance requests separate so they cannot replace a pending wallpaper.
    tmp_file=$(mktemp -- "$REQUEST_DIR/appearance.tmp.XXXXXXXXXX")
    trap 'rm -f -- "$tmp_file"' EXIT
    printf '%s\n' "${tmp_file##*.}" > "$tmp_file"
    mv -fT -- "$tmp_file" "$REQUEST_DIR/appearance"
    exit 0
fi

if [[ "${1:-}" == "--force" ]]; then
    FORCE=true
fi

wallpaper=""
if [[ -f "$WAYPAPER_CONFIG" ]]; then
    wallpaper=$(sed -n 's/^wallpaper[[:space:]]*=[[:space:]]*//p' "$WAYPAPER_CONFIG" | head -n1)
    wallpaper="${wallpaper/#\~/$HOME}"
    [[ -f "$wallpaper" ]] || wallpaper=""
fi

tmp_file=$(mktemp -- "$REQUEST_FILE.tmp.XXXXXXXXXX")
trap 'rm -f -- "$tmp_file"' EXIT
{
    if [[ "$FORCE" == true ]]; then
        printf 'force\n'
    else
        printf 'normal\n'
    fi
    printf '%s\n' "$wallpaper"
    # Each submission must be visible even if the wallpaper and options match.
    printf '%s\n' "${tmp_file##*.}"
} > "$tmp_file"
mv -fT -- "$tmp_file" "$REQUEST_FILE"
trap - EXIT

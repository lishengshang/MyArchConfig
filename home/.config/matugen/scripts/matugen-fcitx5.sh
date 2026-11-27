#!/usr/bin/env bash
# Generate independent light/dark Fcitx5 themes from the current wallpaper.
# This deliberately uses a minimal Matugen config so Waybar and other targets
# are not regenerated a second time just to switch Fcitx5's appearance.
set -Eeuo pipefail

WALLPAPER="${1:-$HOME/.cache/.current_wallpaper}"
SOURCE_INDEX="${2:-0}"
STRATEGY="${3:-scheme-tonal-spot}"
PALETTE_FILE="${4:-}"
ACTIVE_MODE="${5:-dark}"
[[ "$ACTIVE_MODE" == light || "$ACTIVE_MODE" == dark ]] || ACTIVE_MODE=dark
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
TEMPLATE="$CONFIG_HOME/matugen/templates/fcitx5-theme.conf"
OUTPUT_ROOT="${XDG_DATA_HOME:-$HOME/.local/share}/fcitx5/themes"

[[ -f "$WALLPAPER" ]] || { echo "Fcitx5 theme: wallpaper not found: $WALLPAPER" >&2; exit 1; }
[[ -f "$TEMPLATE" ]] || { echo "Fcitx5 theme template not found: $TEMPLATE" >&2; exit 1; }
[[ "$SOURCE_INDEX" =~ ^[0-4]$ ]] || SOURCE_INDEX=0

mkdir -p -- "$OUTPUT_ROOT"
exec {theme_lock}>"$OUTPUT_ROOT/.matugen.lock"
flock -x "$theme_lock"
TMP_DIR=$(mktemp -d "$OUTPUT_ROOT/.matugen-stage.XXXXXX")
trap 'rm -rf -- "$TMP_DIR"' EXIT

for mode in light dark; do
    theme="Matugen-${mode^}"
    config="$TMP_DIR/$mode.toml"

    # The template uses `.default.hex`, which always resolves to the dark
    # variant regardless of --mode.  Bind each field to the explicit mode
    # variant so Matugen-Light and Matugen-Dark actually differ.
    mode_template="$TMP_DIR/fcitx5-$mode.conf"
    mode_output="$TMP_DIR/$theme.conf"
    sed "s/\.default\.hex/.$mode.hex/g" "$TEMPLATE" > "$mode_template"
    input_path=$(jq -n --arg path "$mode_template" '$path')
    output_path=$(jq -n --arg path "$mode_output" '$path')

    cat >"$config" <<EOF
[config]
reload_apps = false

[templates.fcitx5]
input_path = $input_path
output_path = $output_path
EOF

    if [[ -n "$PALETTE_FILE" && -f "$PALETTE_FILE" ]]; then
        matugen json "$PALETTE_FILE" \
            --config "$config" \
            --type "$STRATEGY" \
            --mode "$mode" \
            --quiet
    else
        matugen image "$WALLPAPER" \
            --config "$config" \
            --type "$STRATEGY" \
            --mode "$mode" \
            --source-color-index "$SOURCE_INDEX" \
            --quiet
    fi
    sed -i "s/^Name=Matugen$/Name=$theme/" "$mode_output"
    if ! grep -Fxq "Name=$theme" "$mode_output"; then
        printf 'Fcitx5 theme: invalid output for %s\n' "$theme" >&2
        exit 1
    fi
done

# Validate both destinations before publishing either staged theme.
for theme in Matugen-Light Matugen-Dark; do
    mkdir -p -- "$OUTPUT_ROOT/$theme"
    if [[ ! -w "$OUTPUT_ROOT/$theme" || -d "$OUTPUT_ROOT/$theme/theme.conf" ]]; then
        printf 'Fcitx5 theme: cannot publish %s\n' "$OUTPUT_ROOT/$theme/theme.conf" >&2
        exit 1
    fi
done
for theme in Matugen-Light Matugen-Dark; do
    mv -Tf -- "$TMP_DIR/$theme.conf" "$OUTPUT_ROOT/$theme/theme.conf"
done

desktop="${XDG_CURRENT_DESKTOP:-}"
if [[ ":${desktop,,}:" == *:niri:* || ( -z "$desktop" && -n "${NIRI_SOCKET:-}" ) ]]; then
    "$CONFIG_HOME/scripts/fcitx5-session-theme.sh" niri "$ACTIVE_MODE" --refresh
fi

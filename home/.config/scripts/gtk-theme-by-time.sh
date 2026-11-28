#!/usr/bin/env bash
# Apply Niri's appearance and queue a recolor of the current wallpaper.
# With auto/light/dark, also save that policy for future logins and timer runs.
set -Eeuo pipefail

if (( $# > 1 )) || [[ ${1:-apply} != @(apply|auto|light|dark) ]]; then
    printf 'Usage: %s [auto|light|dark]\n' "$0" >&2
    exit 2
fi
if [[ ${XDG_CURRENT_DESKTOP:-} != niri ]] || ! pgrep -u "$UID" -x niri >/dev/null; then
    printf '%s\n' 'Niri appearance only applies in the Niri session.'
    exit 0
fi

scripts_dir=${BASH_SOURCE[0]%/*}
# shellcheck source=home/.config/scripts/niri-appearance-mode.sh
source "$scripts_dir/niri-appearance-mode.sh"

export DCONF_PROFILE="$HOME/.config/niri/dconf-profile"
if [[ ! -r "$DCONF_PROFILE" ]]; then
    printf 'Missing Niri dconf profile: %s\n' "$DCONF_PROFILE" >&2
    exit 1
fi

runtime_dir=${XDG_RUNTIME_DIR:-/run/user/$UID}
exec {lock_fd}>"$runtime_dir/niri-appearance.lock"
flock "$lock_fd"

policy=${1:-apply}
if [[ "$policy" != apply ]]; then
    policy_file=$(niri_appearance_policy_file)
    mkdir -p -- "${policy_file%/*}"
    pending=$(mktemp -- "$policy_file.XXXXXXXX")
    trap 'rm -f -- "$pending"' EXIT
    printf '%s\n' "$policy" > "$pending"
    mv -Tf -- "$pending" "$policy_file"
    trap - EXIT
fi

mode=$(niri_appearance_mode)
gtk_theme=''
if [[ -d /usr/share/themes/adw-gtk3 && -d /usr/share/themes/adw-gtk3-dark ]]; then
    gtk_theme=adw-gtk3
    [[ "$mode" != dark ]] || gtk_theme=adw-gtk3-dark
elif [[ -d /usr/share/themes/Breeze && -d /usr/share/themes/Breeze-Dark ]]; then
    gtk_theme=Breeze
    [[ "$mode" != dark ]] || gtk_theme=Breeze-Dark
fi

# Save explicit Niri values even when the inherited Plasma value already matches.
schema=org.gnome.desktop.interface
gsettings set "$schema" color-scheme "prefer-$mode"
if [[ -n "$gtk_theme" ]]; then
    gsettings set "$schema" gtk-theme "$gtk_theme"
fi
"$scripts_dir/wallpaper-post-command.sh" --appearance
printf 'Niri appearance: policy=%s, mode=%s\n' "$(niri_appearance_policy)" "$mode"

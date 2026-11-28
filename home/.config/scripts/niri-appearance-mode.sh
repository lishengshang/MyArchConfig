#!/usr/bin/env bash
# Shared policy and local-clock resolver for Niri's appearance writers.

niri_appearance_policy_file() {
    printf '%s\n' "${XDG_STATE_HOME:-$HOME/.local/state}/niri/appearance-mode"
}

niri_appearance_policy() {
    local file policy=''
    file=$(niri_appearance_policy_file)
    if [[ ! -r "$file" ]]; then
        # Keep explicit light/dark choices made with the old Matugen menu.
        file="$HOME/.cache/matugen-strategy/mode"
    fi
    if [[ -r "$file" ]]; then
        read -r policy < "$file" || true
    fi
    case "$policy" in
        light|dark) printf '%s\n' "$policy" ;;
        *) printf '%s\n' auto ;;
    esac
}

niri_appearance_mode() {
    local policy hour
    policy=$(niri_appearance_policy)
    if [[ "$policy" != auto ]]; then
        printf '%s\n' "$policy"
        return
    fi

    hour=$(date +%H) || return
    if (( 10#$hour >= 18 || 10#$hour < 7 )); then
        printf '%s\n' dark
    else
        printf '%s\n' light
    fi
}

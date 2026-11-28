#!/bin/sh
# Scope the GNOME and fallback GTK Settings backends to the active Niri session.
if [ "${XDG_CURRENT_DESKTOP:-}" = niri ]; then
    export DCONF_PROFILE="$HOME/.config/niri/dconf-profile"
fi
exec "$@"

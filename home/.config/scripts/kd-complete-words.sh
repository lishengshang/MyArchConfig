#!/bin/sh

export LC_ALL=C
prefix=${1-}
case $prefix in
    ''|?|*[!a-z]*) exit 0 ;;
esac

database=${XDG_CACHE_HOME:-$HOME/.cache}/kdcache/kd_data.db
[ -r "$database" ] && command -v sqlite3 >/dev/null 2>&1 || exit 0

# GLOB on the query primary key bounds the search by the typed prefix.
exec sqlite3 -batch -readonly -init /dev/null "$database" "
    SELECT query FROM en
    WHERE query GLOB '$prefix*' AND query NOT GLOB '*[^a-zA-Z0-9-]*'
    ORDER BY query LIMIT 20;
" 2>/dev/null

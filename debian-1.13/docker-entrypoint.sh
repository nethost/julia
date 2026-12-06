#!/bin/sh
set -eu

if [ "$#" -eq 0 ] || [ "${1#-}" != "$1" ] || [ "${1%.jl}" != "$1" ]; then
    exec /usr/local/julia/bin/julia "$@"
fi

if ! command -v "$1" >/dev/null 2>&1 || { [ -f "$1" ] && [ ! -x "$1" ]; }; then
    set -- /usr/local/julia/bin/julia "$@"
fi

exec "$@"

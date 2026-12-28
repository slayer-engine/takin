#!/bin/sh
# Bind an existing creative workspace to this checkout, optionally to a build.
set -eu
TAKIN=$(pwd -P)
TAKIN_STACK=${1:-}
case $TAKIN_STACK in
'') ;;
road|dist)
    out=$TAKIN/out/$TAKIN_STACK
    if ! test -x "$out/bin/slayer" || ! test -s "$out/built.txt"; then
        echo "No recorded $TAKIN_STACK build. Read AGENTS.md or open without a stack." >&2
        exit 1
    fi
    grep '^slayer ' "$out/built.txt" || exit 1
    ;;
*) echo 'Use game run studio or game run studio -- road or dist.' >&2; exit 1 ;;
esac
[ "$#" -le 1 ] || exit 1
export TAKIN TAKIN_STACK
launcher=$HOME/.local/bin/crush-studio
if ! test -x "$launcher"; then
    echo 'No local crush-studio profile. See STUDIO.md.' >&2
    exit 1
fi
exec "$launcher"

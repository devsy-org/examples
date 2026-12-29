#!/bin/sh
set -eu

if ! mkdir .word-check; then
    printf '%s\n' 'Cannot create a fresh job directory.' >&2
    exit 1
fi

cat > .word-check/input
words=$(wc -w < .word-check/input)
if [ "$words" -eq 0 ]; then
    printf '%s\n' 'Send some text with --prompt-file.' >&2
    exit 2
fi
printf 'Words: %s\n' "$words"

#!/bin/sh
set -eu
archive=$1
data=$2
temporary=$(mktemp "$archive.XXXXXXXX")
trap 'rm -f "$temporary"' EXIT
trap 'exit 1' HUP INT TERM
tar czf "$temporary" -C "$(dirname "$data")" "$(basename "$data")"
mv -f "$temporary" "$archive"

#!/bin/sh
set -eu
archive=$1
data=$2
stage=$(mktemp -d "$data/.restore.XXXXXXXX")
mkdir "$stage/new" "$stage/old"
if ! tar xzf "$archive" -C "$stage/new" || [ ! -d "$stage/new/data" ] || [ -L "$stage/new/data" ]; then
    rm -rf "$stage"
    exit 1
fi
# Keep the previous files on the volume until the entire replacement succeeds.
# An interrupted move leaves recoverable files in the reported staging directory.
printf 'Restore staging directory: %s\n' "$stage" >&2
for item in "$data"/* "$data"/.[!.]* "$data"/..?*; do
    [ -e "$item" ] || [ -L "$item" ] || continue
    [ "$item" != "$stage" ] || continue
    mv "$item" "$stage/old/"
done
for item in "$stage/new/data"/* "$stage/new/data"/.[!.]* "$stage/new/data"/..?*; do
    [ -e "$item" ] || [ -L "$item" ] || continue
    mv "$item" "$data/"
done
rm -rf "$stage"

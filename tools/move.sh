#!/bin/sh
# move.sh: builds the newest release of every part, side by side. if they all
# build and slayer starts, they become the versions that build.sh dist takes.
# if not, build.sh says which part did not fit, and versions stays as it is.
# run it after a release, look at the diff, and commit it.
set -eu
here=$(cd "$(dirname "$0")/.." && pwd -P)
sh "$here/build.sh" dist newest
{
	grep '^#' "$here/versions"
	awk '{ print $1, $2 }' "$here/out/dist/built.txt"
} >"$here/versions.new"
mv "$here/versions.new" "$here/versions"
git -C "$here" --no-pager diff --stat -- versions

#!/bin/sh
# draw.sh: checks a scene, then draws it on the graphics processor with the
# slayer build.sh built. it needs a Mac with Apple silicon.
#
#   sh draw.sh dist scenes/warp.yaml "a kettle, to try warps"
#
# the first word is dist or road, whichever was built. then the scene, and a
# line about the picture. the picture goes in the renders folder, in
# frames/DATE-SCENE, with a copy of its scene beside it, so that everybody
# finds it. the renders folder is $SLAYER_RENDERS; or else the nearest folder
# above this one with renders/latest.html in it, the page of all new pictures;
# or else out/renders here.
set -u

here=$(cd "$(dirname "$0")" && pwd -P)
stop() {
	echo "takin: STOPPED. $1"
	echo "takin: do this: $2"
	exit 1
}
usage='run: sh draw.sh dist SCENE.yaml "a line about it"   or the same with road'
from=${1:-} scene=${2:-} note=${3:-}
case $from in
dist | road) ;;
*) stop "The first word must be dist or road." "$usage" ;;
esac
out=$here/out/$from
slayer=$out/bin/slayer
[ -x "$slayer" ] || stop "There is no slayer in $out/bin." "run: sh build.sh $from"
[ -n "$scene" ] || stop "No scene was named." "$usage"
[ -f "$scene" ] || stop "There is no file $scene." "check its name. The examples are in scenes/."

if [ -z "${SLAYER_RENDERS:-}" ]; then
	up=$here
	while [ "$up" != / ] && [ ! -f "$up/renders/latest.html" ]; do up=$(dirname "$up"); done
	if [ "$up" != / ]; then SLAYER_RENDERS=$up/renders; else SLAYER_RENDERS=$here/out/renders; fi
fi
mkdir -p "$SLAYER_RENDERS"
export SLAYER_RENDERS SLAYER_CACHE="$out/cache" SLAYER_ASSETS="$out/assets"
log=$out/logs/draw-$(basename "$scene" .yaml).log

# --refusals makes the scene and asks the graphics processor about every part
"$slayer" assess "$scene" --renderer gpu-native --refusals --out "$out/check.png" >"$log" 2>&1
if ! grep -q "would take every part" "$log"; then
	grep -v '^mesh trees\|^trees\|^ *$' "$log" | head -8 | cut -c1-400
	stop "$scene cannot be drawn as it is." "mend what is said above in $scene, then run the same command."
fi
grep '^advice:' "$log" | cut -c1-300
# a picture is never drawn over one that something else drew. one this copy of
# takin drew may be, so that a scene can be mended and drawn again.
drawn=$here/out/drawn.txt
touch "$drawn"
draw() { "$slayer" draw "$scene" --renderer gpu-native "$@" >"$log" 2>&1; }
draw || {
	old=$(sed -n 's/^.*: \(.*\.png\) was drawn from another job.*/\1/p' "$log" | head -1)
	if [ -n "$old" ]; then
		grep -qxF "$old" "$drawn" || stop "There is a picture of that name already, and it is not yours." "give $scene another name, with your own name in it."
		draw --replace
	else
		false
	fi
} || {
	grep 'slayer draw:' "$log" | head -3 | cut -c1-400
	stop "slayer could not draw $scene." "mend what is said above, or read $log"
}
picture=$(sed -n 's/^wrote //p' "$log" | grep '\.png$' | head -1)
grep -qxF "$picture" "$drawn" || echo "$picture" >>"$drawn"
if [ -n "$note" ] && [ -f "$SLAYER_RENDERS/latest.html" ]; then
	mkdir -p "$SLAYER_RENDERS/takin"
	folder=$(dirname "$picture")
	# a scene drawn again keeps one line, the newest
	notes=$SLAYER_RENDERS/takin/latest-notes.txt folder=${folder#"$SLAYER_RENDERS"/}
	touch "$notes"
	awk -F '\t' -v folder="$folder" '$1 != folder' "$notes" >"$out/notes" && cat "$out/notes" >"$notes"
	printf '%s\t%s\n' "$folder" "$note" >>"$notes"
fi
echo "takin: DONE. The picture is $picture"

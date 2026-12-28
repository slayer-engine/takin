#!/bin/sh
# kinds.sh: for every kind in manufactory's catalogue, finds the words a scene
# asks for it with, and whether the graphics processor can draw it. it draws
# nothing. for the dist it writes scenes/kinds.txt, which DRAWING.md sends a
# reader to, and for the road scenes/kinds-road.txt, which is not released.
#
#   sh tools/kinds.sh dist
set -u

here=$(cd "$(dirname "$0")/.." && pwd -P)
if [ "${2:-}" = "" ]; then
	from=${1:-dist}
	work=$here/out/$from/kinds
	list=$here/scenes/kinds.txt
	[ "$from" = dist ] || list=$here/scenes/kinds-$from.txt
	mkdir -p "$work"
	# what an earlier build made may be gone from this one
	find "$work" -name "*.line" -delete
	"$here/out/$from/bin/slayer" list kinds | grep -v '^ ' | sed 1d | grep . |
		GOMAXPROCS=1 xargs -P 2 -n 1 sh "$0" "$from"
	{
		echo "# every kind in manufactory's catalogue, as sh tools/kinds.sh $from found it, from"
		echo "# $(grep '^slayer ' "$here/out/$from/built.txt") and $(grep '^manufactory ' "$here/out/$from/built.txt")"
		echo "# gpu: the graphics processor draws it. no: it does not yet, and why."
		echo "# then what a scene writes: a kind on the thing itself, or a recipe the thing names,"
		echo "# as scenes/catalogue.yaml does with teak."
		cat "$work"/*.line | sort -k1,1 -k2
	} >"$list"
	echo "$(grep -c '^gpu' "$list") the graphics processor draws, $(grep -c '^no' "$list") it does not"
	exit
fi

out=$here/out/$1 kind=$2
work=$out/kinds
export SLAYER_CACHE="$out/cache"
log=$work/$kind.log
said="no  $kind  no recipe was found for it"
for recipe in thing "{kind: $kind}" "{vehicle: {kind: $kind}}" "{gadget-assembly: {name: $kind}}" \
	"{gadget-engine: {kind: $kind}}" "{engine: {name: $kind}}" "{jet-display: {kind: $kind}}"; do
	# most stand in a scene by kind alone; the rest need a recipe
	if [ "$recipe" = thing ]; then
		recipes= thing="kind: $kind" ask="kind: $kind"
	else
		recipes="recipes: {it: $recipe}" thing="recipe: it" ask="recipe $recipe"
	fi
	cat >"$work/$kind.yaml" <<SET
\$schema: https://github.com/janearc/slayer/schemas/ecosystem-v2.json
scene:
  name: $kind
  setting: space
  light: none
  film: {width: 16, height: 9, rays: 1, wide: 40, exposure: 1}
  cameras: {front: {location: {at: [0, -40, 5]}, orientation: {look_at: [0, 0, 0]}}}
  $recipes
  set: {things: {it: {$thing, seed: 1, complexity: quick, east: 0, north: 0}}}
  world:
    unit: 1
    suns: {noon: {toward: [1, -2, 3], colour: {srgb_linear: [2, 2, 2]}, source: eye}}
SET
	"$out/bin/slayer" assess "$work/$kind.yaml" --renderer gpu-native --refusals >"$log" 2>&1 &
	pid=$!
	n=0
	while kill -0 $pid 2>/dev/null; do
		sleep 0.2
		n=$((n + 1))
		[ $n -lt 450 ] || { kill $pid && echo slow >"$log"; }
	done
	if grep -q "would take every part" "$log"; then
		said="gpu $kind  $ask"
	elif grep -q "would refuse" "$log"; then
		said="no  $kind  $ask  $(grep -E '^ +[0-9]+ ' "$log" | head -1 | sed 's/^ *[0-9]* *//; s/ (for example.*//')"
	elif grep -qx slow "$log"; then
		said="no  $kind  $ask  over 90 seconds to make"
	else
		continue
	fi
	break
done
echo "$said" >"$work/$kind.line"

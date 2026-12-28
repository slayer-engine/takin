#!/bin/sh
# build.sh: fetches every part of slayer and builds them side by side, with git
# and go and nothing else. AGENTS.md says how to use it and what to do when it
# stops.
#
#   sh build.sh dist                    the released parts, from GitHub
#   sh build.sh road                    the unreleased parts, from GitHub
#   sh build.sh road FOLDER             the unreleased parts, from a folder
#                                       holding NAME-road.git for each
#   sh build.sh dist newest             the newest release of every part
#   sh build.sh dist slayer=v0.2.0      one part at a tag or branch you name
#
# of the dists it takes the versions in the file versions, which have been built
# together. the newest of each may not fit the others yet. of a road it takes the
# highest rc-vN.N.N branch, or main where there is none. everything goes
# in out/dist or out/road: the sources, the programs in bin/, a log for each step
# in logs/, and built.txt, which says what each part was built from. it writes
# nowhere else but go's own caches, and the dists never ask for a login.
set -u

here=$(cd "$(dirname "$0")" && pwd -P)

# stop says what went wrong and what to do, then ends.
stop() {
	echo "takin: STOPPED. $1"
	echo "takin: do this: $2"
	exit 1
}

usage="run: sh build.sh dist   or: sh build.sh road   or: sh build.sh road FOLDER"
from=${1:-}
case $from in
dist) end= newest='^v[0-9]+\.[0-9]+\.[0-9]+$' kind=tags ;;
road) end=-road newest='^rc-v[0-9]+\.[0-9]+\.[0-9]+$' kind=heads ;;
*) stop "The first word must be dist or road." "$usage" ;;
esac
shift

place=https://github.com/slayer-engine
pins=
[ $from = dist ] && known=$here/versions || known=/dev/null
for word in "$@"; do
	case $word in
	*=*) pins="$pins $word" ;;
	newest) known=/dev/null ;;
	*) place=${word%/} ;;
	esac
done
case $place in
*:*) ;;
*)
	[ -d "$place" ] || stop "There is no folder $place." "check the folder's name. $usage"
	place=$(cd "$place" && pwd -P)
	;;
esac

command -v git >/dev/null 2>&1 || stop "git is not installed." "install git, then run this again."
command -v go >/dev/null 2>&1 || stop "go is not installed, or not on PATH." "install Go from https://go.dev/dl, then run this again."
if [ "$(uname)" = Darwin ] && ! xcode-select -p >/dev/null 2>&1; then
	stop "Apple's command line tools are not installed." "run: xcode-select --install"
fi

parts=$(sed 's/#.*//' "$here/parts" | awk 'NF {print $1}')
for pin in $pins; do
	echo "$parts" | grep -qx "${pin%%=*}" || stop "There is no part named ${pin%%=*}." "use a name from the file parts."
done

out=$here/out/$from
mkdir -p "$out/bin" "$out/logs" "$out/cache"
: >"$out/built.txt"
export GIT_TERMINAL_PROMPT=0
# the dists are public. an empty helper keeps git from asking a keychain for a
# login, which on a mac can put a window on somebody's screen
[ $from = road ] || export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=credential.helper GIT_CONFIG_VALUE_0=

# --- 1. fetch
echo "takin: 1 of 3, fetching from $place"
for part in $parts; do
	url=$place/$part$end.git
	log=$out/logs/fetch-$part.log
	ref=
	for pin in $pins; do
		[ "${pin%%=*}" = "$part" ] && ref=${pin#*=}
	done
	[ -n "$ref" ] || ref=$(awk -v part="$part" '$1 == part { print $2 }' "$known")
	if [ -z "$ref" ]; then
		git ls-remote --$kind "$url" >"$log" 2>&1 ||
			stop "$url cannot be read." "read $log. A road on GitHub is private: it needs an account that can see it (gh auth login, then gh auth setup-git). The dists need none: sh build.sh dist"
		ref=$(awk '{print $2}' "$log" | sed "s|^refs/$kind/||" | grep -E "$newest" | sort -V | tail -1)
		# a road nobody has cut a release branch on yet has its main
		[ -n "$ref" ] || { [ $from = road ] && grep -q "refs/heads/main$" "$log" && ref=main; }
		[ -n "$ref" ] || stop "$part has no version at $url." "name one yourself: sh build.sh $from $part=REF"
	fi
	if [ ! -d "$out/$part/.git" ]; then
		git clone -q "$url" "$out/$part" >"$log" 2>&1 || stop "$part could not be cloned." "read $log"
	fi
	if [ -n "$(git -C "$out/$part" status --porcelain)" ]; then
		stop "$out/$part has changes that are not committed." "commit them or move them away. This script never throws work away."
	fi
	{
		git -C "$out/$part" remote set-url origin "$url" &&
			git -C "$out/$part" fetch -q --tags --force origin '+refs/heads/*:refs/remotes/origin/*' &&
			{ git -C "$out/$part" checkout -q --detach "origin/$ref" 2>/dev/null ||
				git -C "$out/$part" checkout -q --detach "$ref"; }
	} >"$log" 2>&1 || stop "$part has no tag or branch $ref." "read $log"
	echo "$part $ref $(git -C "$out/$part" rev-parse --short=12 HEAD)" | tee -a "$out/built.txt" | sed 's/^/  /'
done

# --- 2. build. one go.work holds every module, so each part is built against
# the others as they are here, and not against what its own go.mod names.
echo "takin: 2 of 3, building. the first time takes some minutes"
cd "$out" || exit 1
{
	echo "go $(cat */go.mod */*/go.mod | awk '$1 == "go" {print $2}' | sort -V | tail -1)"
	echo
	echo "use ("
	# ferruccio's app needs a patched library that its own script fetches
	for mod in */go.mod */*/go.mod; do
		[ "$mod" = ferruccio/native/go.mod ] || echo "	./${mod%/go.mod}"
	done
	echo ")"
} >go.work
export GOWORK="$out/go.work" GOFLAGS=
programs=$(sed 's/#.*//' "$here/parts" | awk '{for (n = 2; n <= NF; n++) print $1, $n}')
failed=
for mod in $(sed -n 's|^	\./||p' go.work); do
	log=$out/logs/build-$(echo "$mod" | tr / -).log
	(cd "$mod" && go build ./...) >"$log" 2>&1 || {
		failed="$failed $mod"
		echo "  FAILED $mod: $log"
	}
done
[ -z "$failed" ] || stop "These did not build:$failed" "report it as a bug, with built.txt and the first error in each log. Do not edit the sources."
echo "$programs" | while read -r part program; do
	[ -n "$part" ] || continue
	log=$out/logs/program-$(basename "$program").log
	(cd "$part/$(dirname "$(dirname "$program")")" && go build -o "$out/bin/" "./cmd/$(basename "$program")") >"$log" 2>&1 || exit 1
	echo "  bin/$(basename "$program")"
done || stop "A program did not build." "read the newest log in $out/logs"

# --- 3. try slayer: read a picture's job, and draw nothing
echo "takin: 3 of 3, trying slayer"
log=$out/logs/try.log
(cd slayer && SLAYER_CACHE="$out/cache" "$out/bin/slayer" draw doc/examples/jobs/first-picture.yaml --dry-run) >"$log" 2>&1 ||
	stop "slayer was built but could not read its first job." "report it as a bug, with built.txt and $log"
# a manufactory newer than slayer makes things slayer has no words for, and then
# the catalogue does not open. on the roads that is often so for a day
log=$out/logs/catalogue.log
(cd slayer && SLAYER_CACHE="$out/cache" SLAYER_ASSETS="$out/assets" "$out/bin/slayer" catalogue list) >"$log" 2>&1 ||
	[ $from = road ] ||
	stop "slayer was built but cannot say what it can make. The first line of $log says why." "run: sh build.sh dist, with nothing after it. That takes releases that fit."
echo "takin: DONE. The programs are in $out/bin and what they were built from is in $out/built.txt"

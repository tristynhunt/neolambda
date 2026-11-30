#!/bin/sh
# superfile as the file picker for any app that asks through the portal
# how to use it
#   opening     highlight a file and hit enter
#   saving      go to the folder and press Q, it saves there with the apps suggested name
#               and adds (1) if thats taken so it never overwrites anything
#               enter on a file replaces that file, or ctrl+n to make a new name first
#   a folder    go into it and press Q
#   q or esc cancels
# args from the portal are multiple directory save path out debug then the terminal command
multiple=$1 directory=$2 save=$3 path=$4 out=$5 debug=$6
shift 6
[ "$debug" = 1 ] && set -x
[ $# -gt 0 ] || set -- kitty --class tui-float

# start where the app suggests, or the folder its suggested file is in
if [ -d "$path" ]; then dir=$path; else dir=$(dirname "$path"); fi
[ -d "$dir" ] || dir=$HOME

# Q is superfiles quit here, it writes cd '<folder>' to this file (q and esc dont)
last=${XDG_STATE_HOME:-$HOME/.local/state}/superfile/lastdir
rm -f "$last"
quit_dir() {
	[ -s "$last" ] && sed -e "s/^cd '//" -e "s/'\$//" -e "s/'\\\\''/'/g" "$last"
}

# superfile writes whatever you open with enter to $out and exits
"$@" spf --chooser-file "$out" "$dir"
[ -s "$out" ] && exit 0

if [ "$directory" = 1 ]; then
	quit_dir >"$out"
elif [ "$save" = 1 ] && here=$(quit_dir); then
	name=$(basename "$path")
	[ -d "$path" ] && name=untitled
	target=$here/$name
	n=1
	while [ -e "$target" ]; do
		case $name in
		?*.*) target="$here/${name%.*} ($n).${name##*.}" ;;
		*) target="$here/$name ($n)" ;;
		esac
		n=$((n + 1))
	done
	printf '%s\n' "$target" >"$out"
fi

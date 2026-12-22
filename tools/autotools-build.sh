#!/bin/sh
set -eu

script_dir=$(CDPATH='' cd "$(dirname "$0")" && pwd)
repo_dir=$(CDPATH='' cd "$script_dir/.." && pwd)
build_root=$repo_dir/build
source_dir=$build_root/autotools-source
build_dir=$build_root/autotools
bootstrap_only=no

if [ "${1-}" = "--bootstrap-only" ]; then
	bootstrap_only=yes
	shift
fi

mkdir -p "$build_root"
tmp_dir=$(mktemp -d "$build_root/.autotools-source.XXXXXX")
trap 'rm -rf "$tmp_dir"' EXIT
trap 'exit 1' HUP INT TERM

git -C "$repo_dir" ls-files --cached --others --exclude-standard >"$tmp_dir/files"
while IFS= read -r path; do
	if [ -e "$repo_dir/$path" ] || [ -L "$repo_dir/$path" ]; then
		printf '%s\0' "$path"
	fi
done <"$tmp_dir/files" >"$tmp_dir/existing-files"
(
	cd "$repo_dir"
	tar --null -T "$tmp_dir/existing-files" -cf "$tmp_dir/source.tar"
)
mkdir "$tmp_dir/source"
tar -xf "$tmp_dir/source.tar" -C "$tmp_dir/source"
(
	cd "$tmp_dir/source"
	sh tools/autogen-in-tree.sh
)

# This source tree is managed by this script; generated Autotools files stay here.
rm -rf "$source_dir"
mv "$tmp_dir/source" "$source_dir"

if [ "$bootstrap_only" = yes ]; then
	exit 0
fi

mkdir -p "$build_dir"
(
	cd "$build_dir"
	"$source_dir/configure" --srcdir="$source_dir" "$@"
)

jobs=${JOBS:-$(getconf _NPROCESSORS_ONLN 2>/dev/null || printf '1')}
(
	cd "$build_dir"
	"${MAKE:-make}" -j"$jobs"
)

rm -f "$repo_dir/dainemo"
cp -p "$build_dir/dainemo" "$repo_dir/dainemo"

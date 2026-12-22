#!/bin/sh
set -eu

repo_dir=$(CDPATH='' cd "$(dirname "$0")/../.." && pwd)
cd "$repo_dir"

case "$BUILD" in
	static)
		sh tools/autotools-build.sh --enable-static
		;;
	all)
		sh .github/travis/build-all.sh
		;;
	musl)
		CC=musl-gcc sh .github/travis/build-all.sh
		;;
	musl-static)
		CC=musl-gcc sh .github/travis/build-all.sh --enable-static
		;;
	*)
		sh tools/autotools-build.sh
		;;
esac

#!/bin/sh
set -eu

ROOT=$(CDPATH='' cd "$(dirname "$0")/../.." && pwd)
BUILD=$ROOT/build
SOURCES=$BUILD/sources
mkdir -p "$SOURCES" "$BUILD"
cd "$SOURCES"

LIBEVENT=https://github.com/libevent/libevent/releases/download/release-2.1.11-stable/libevent-2.1.11-stable.tar.gz
NCURSES=https://ftp.gnu.org/gnu/ncurses/ncurses-6.2.tar.gz

wget -4q -O libevent-2.1.11-stable.tar.gz "$LIBEVENT"
tar -zxf libevent-2.1.11-stable.tar.gz
(cd libevent-2.1.11-stable/ &&
	 ./configure --prefix="$BUILD" \
		     --enable-shared \
		     --disable-libevent-regress \
		     --disable-samples &&
	 "${MAKE:-make}" && "${MAKE:-make}" install)

wget -4q -O ncurses-6.2.tar.gz "$NCURSES"
tar -zxf ncurses-6.2.tar.gz
(cd ncurses-6.2/ &&
	CPPFLAGS=-P ./configure --prefix="$BUILD" \
				--with-shared \
				--with-termlib \
				--without-ada \
				--without-cxx \
				--without-manpages \
				--without-progs \
				--without-tests \
				--without-tack \
				--disable-database \
				--enable-termcap \
				--enable-pc-files \
				--with-pkg-config-libdir="$BUILD/lib/pkgconfig" &&
	 "${MAKE:-make}" && "${MAKE:-make}" install)

if ! PKG_CONFIG_PATH="$BUILD/lib/pkgconfig" sh "$ROOT/tools/autotools-build.sh" --prefix="$BUILD" "$@"; then
	if [ -f "$BUILD/autotools/config.log" ]; then
		cat "$BUILD/autotools/config.log"
	fi
	exit 1
fi
(cd "$BUILD/autotools" && "${MAKE:-make}" install)

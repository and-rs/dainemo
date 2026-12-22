#!/bin/sh
set -eu

script_dir=$(CDPATH='' cd "$(dirname "$0")" && pwd)
exec sh "$script_dir/tools/autotools-build.sh" --bootstrap-only

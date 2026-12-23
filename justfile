make := if os() == "macos" { "gmake" } else { "make" }
build_root := justfile_directory() / "build"
build_source_dir := build_root / "autotools-source"
build_dir := build_root / "autotools"

default: run

run: build
  ./dainemo -L preview new -A -s preview

bootstrap: (_in-dev-shell "_bootstrap")

configure: (_in-dev-shell "_configure")

build: (_in-dev-shell "_build")

test: (_in-dev-shell "_test")

check: (_in-dev-shell "_check")

fmt: (_in-dev-shell "_fmt")

fmt-check: (_in-dev-shell "_fmt-check")

dist: (_in-dev-shell "_dist")

# Run Flash's snapshot suite against this Dainemo binary via a temporary `tmux` shim.
flash-test flash_dir="../flash.tmux": (_in-dev-shell "_flash-test" flash_dir)

# Bump VERSION and commit it locally (patch, minor, or major).
bump part="patch": (_in-dev-shell "_bump" part)

# Publish master and its VERSION tag together; the tag workflow creates the release.
release: (_in-dev-shell "_release")

[positional-arguments]
_in-dev-shell +args:
    #!/usr/bin/env sh
    set -eu
    if [ "${DAINEMO_DEV_SHELL:-}" = 1 ]; then
        exec just -- "$@"
    fi
    exec nix --extra-experimental-features 'nix-command flakes' develop --command just -- "$@"

_bootstrap:
    sh autogen.sh

_configure: _bootstrap
    mkdir -p "{{build_dir}}"
    cd "{{build_dir}}" && "{{build_source_dir}}/configure" --srcdir="{{build_source_dir}}" --enable-images --enable-utf8proc

_build:
    MAKE="{{make}}" sh tools/autotools-build.sh --enable-images --enable-utf8proc

_test: _build
    cd regress && {{make}} TEST_TMUX="$(pwd)/../dainemo" -j"$(getconf _NPROCESSORS_ONLN)"

_check: _fmt-check _test

_fmt:
    treefmt

_fmt-check:
    treefmt --ci

_dist: _build
    {{make}} -C "{{build_dir}}" dist

[positional-arguments]
_flash-test flash_dir: _build
    #!/usr/bin/env sh
    set -eu
    repo_dir=$(git rev-parse --show-toplevel)
    flash_dir=$(CDPATH= cd -- "$1" && pwd)
    shim_dir=$(mktemp -d)
    trap 'rm -rf "$shim_dir"' EXIT
    ln -s "$repo_dir/dainemo" "$shim_dir/tmux"
    cd "$flash_dir"
    PATH="$shim_dir:$PATH" just snapshot-test

[positional-arguments]
_bump part:
    #!/usr/bin/env sh
    set -eu
    if [ "$(git branch --show-current)" != master ]; then
        printf 'Bump VERSION from master only\n' >&2
        exit 1
    fi
    if [ -n "$(git status --porcelain -- VERSION)" ]; then
        printf 'Commit or set aside changes to VERSION before bumping\n' >&2
        exit 1
    fi
    current=$(cat VERSION)
    if ! printf '%s\n' "$current" | grep -Eq '^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$' || [ "$(printf '%s\n' "$current" | wc -l)" -ne 1 ]; then
        printf 'Expected VERSION to contain vMAJOR.MINOR.PATCH\n' >&2
        exit 1
    fi
    IFS=. read -r major minor patch <<EOF
    ${current#v}
    EOF
    case "$1" in
        patch) patch=$((patch + 1)) ;;
        minor) minor=$((minor + 1)); patch=0 ;;
        major) major=$((major + 1)); minor=0; patch=0 ;;
        *) printf 'Expected patch, minor, or major\n' >&2; exit 1 ;;
    esac
    next="v$major.$minor.$patch"
    printf '%s\n' "$next" > VERSION
    git commit --only -m "version: bump to $next" -- VERSION

_release:
    #!/usr/bin/env sh
    set -eu
    if [ "$(git branch --show-current)" != master ]; then
        printf 'Release from master only\n' >&2
        exit 1
    fi
    if [ -n "$(git status --porcelain)" ]; then
        printf 'Commit all release changes before publishing\n' >&2
        exit 1
    fi
    version=$(tr -d ' \t\r\n' < VERSION)
    if ! printf '%s\n' "$version" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z][0-9A-Za-z.-]*)?$'; then
        printf 'Invalid release version\n' >&2
        exit 1
    fi
    tag="refs/tags/$version"
    if git show-ref --verify --quiet "$tag"; then
        if [ "$(git rev-parse "$tag^{commit}")" != "$(git rev-parse HEAD)" ]; then
            printf 'Tag %s does not point to HEAD; resolve it explicitly before releasing\n' "$version" >&2
            exit 1
        fi
    else
        git tag -a "$version" -m "$version"
    fi
    git push --atomic origin HEAD:refs/heads/master "$tag"

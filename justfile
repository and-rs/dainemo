make := if os() == "macos" { "gmake" } else { "make" }
build_dir := justfile_directory() / "build"

default: test

bootstrap:
    sh autogen.sh

configure: bootstrap
    mkdir -p "{{build_dir}}"
    cd "{{build_dir}}" && ../configure --enable-images --enable-utf8proc

build: configure
    #!/usr/bin/env sh
    set -eu
    if [ ! -x "{{build_dir}}/dianemo" ] && [ -n "$(find . -path ./build -prune -o -type f -name '*.o' -print -quit)" ]; then
        {{make}} -B -C "{{build_dir}}" -j"$(getconf _NPROCESSORS_ONLN)"
    else
        {{make}} -C "{{build_dir}}" -j"$(getconf _NPROCESSORS_ONLN)"
    fi
    cp "{{build_dir}}/dianemo" dianemo

test: build
    cd regress && {{make}} TEST_TMUX="$(pwd)/../dianemo" -j"$(getconf _NPROCESSORS_ONLN)"

check: fmt-check test

fmt:
    nix fmt

fmt-check:
    treefmt --fail-on-change

dist: build
    {{make}} -C "{{build_dir}}" dist

# Run Flash's snapshot suite against this Dianemo binary via a temporary `tmux` shim.
flash-test flash_dir="../flash.tmux": build
    #!/usr/bin/env sh
    set -eu
    repo_dir=$(git rev-parse --show-toplevel)
    flash_dir=$(CDPATH= cd -- "{{flash_dir}}" && pwd)
    shim_dir=$(mktemp -d)
    trap 'rm -rf "$shim_dir"' EXIT
    ln -s "$repo_dir/dianemo" "$shim_dir/tmux"
    cd "$flash_dir"
    PATH="$shim_dir:$PATH" just snapshot-test

# Bump VERSION and commit it locally (patch, minor, or major).
[positional-arguments]
bump part="patch":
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

# Publish master and its VERSION tag together; the tag workflow creates the release.
release:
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

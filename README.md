# Dainemo

[![Release workflow](https://img.shields.io/github/actions/workflow/status/and-rs/dainemo/release.yml?label=release%20workflow&style=for-the-badge)](https://github.com/and-rs/dainemo/actions/workflows/release.yml)
[![Latest release](https://img.shields.io/github/v/release/and-rs/dainemo?label=release&style=for-the-badge)](https://github.com/and-rs/dainemo/releases)
[![Nix development shell](https://img.shields.io/badge/Nix-dev%20shell-5277C3?style=for-the-badge&logo=nixos&logoColor=white)](#quick-start-with-nix-and-just)
[![Languages: C and C3](https://img.shields.io/badge/languages-C%20%2B%20C3-blue?style=for-the-badge)](#build-and-install)
[![ISC license](https://img.shields.io/badge/license-ISC-blue?style=for-the-badge)](COPYING.md)

**An independent tmux fork for persistent terminal sessions.**

Split a terminal into panes, organize them in windows, and detach without
stopping the programs running inside. Reattach when you want to pick up where
you left off.

[Build and install](#build-and-install) · [Configuration](#configuration) ·
[Manual](docs/dainemo.1) · [Contributing](https://github.com/and-rs/dainemo/blob/master/.github/CONTRIBUTING.md)

## Build and install

### Quick start with Nix and Just

From a checkout, run:

```sh
just run
```

This builds Dainemo in the pinned Nix development shell and opens a separate
`preview` session. Press **Ctrl-b**, then **d**, to detach. Run `just run` again
to reattach.

### Build with Autotools

Install a C compiler, `c3c`, libevent 2.x, ncurses, make, pkg-config, and yacc
or bison. For a build from Git, also install autoconf, automake, libpng, zlib,
and utf8proc for the configuration below.

**From a [release tarball](https://github.com/and-rs/dainemo/releases):**

```sh
mkdir -p build && cd build
../configure && make
sudo make install
```

**From Git:**

```sh
git clone https://github.com/and-rs/dainemo.git
cd dainemo
sh tools/autotools-build.sh --enable-images --enable-utf8proc
sudo make -C build/autotools install
```

CI covers Linux and macOS. See [TODO.md](TODO.md) for outstanding build checks.

## Configuration

Start with the [sample config](examples/example_dainemo.conf). Dainemo looks for
`/etc/dainemo.conf`, `~/.dainemo.conf`, `$XDG_CONFIG_HOME/dainemo/dainemo.conf`,
and `~/.config/dainemo/dainemo.conf`. To reuse a tmux configuration, pass it
explicitly with `dainemo -f ~/.tmux.conf`.

**Running inside tmux?** Dainemo has its own default socket directory
(`/tmp/dainemo-UID`), but currently reads `$TMUX` when no socket is specified.
Use a named socket to keep the sessions separate:

```sh
dainemo -L preview new -A -s preview
```

Dainemo retains tmux's environment variables, terminal types (`screen`, `tmux`,
and `tmux-256color`), and terminal passthrough protocol for compatibility.

## Development

Run the formatter check, build, and regression suite together:

```sh
just check
```

To read the [manual](docs/dainemo.1) without installing:

```sh
nroff -mdoc docs/dainemo.1 | less
```

See [Contributing](https://github.com/and-rs/dainemo/blob/master/.github/CONTRIBUTING.md)
before filing an issue or submitting a change.

## License

Dainemo preserves tmux's Git history and copyright notices and is maintained
independently. See [COPYING.md](COPYING.md) for the ISC license; source files
retain their own notices.

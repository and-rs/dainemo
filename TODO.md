# TODO

## Release build coverage

The tag workflow builds and tests on Ubuntu and publishes an Autotools source tarball. Pull-request and scheduled jobs cover Linux and macOS separately. The following build checks still need a replacement; they previously verified builds, but did not publish binaries:

- [ ] FreeBSD builds.
- [ ] Linux builds with musl, including static musl builds.
- [ ] Static Linux builds with glibc.
- [ ] An explicit GCC/Clang matrix and builds against libevent and ncurses compiled from source.

## Dainemo socket selection

- [ ] Stop using an inherited `$TMUX` value to select a server. Use `DAINEMO_SOCKET` for commands launched from Dainemo panes and fall back to Dainemo's default socket elsewhere. Preserve explicit `-L` and `-S` overrides and continue exporting `$TMUX` for compatibility with existing tools.

## Other

- [ ] Validate if flash is configurable enough for other users
- [ ] Validate if we can mark the c3 fns, and the Dainemo additions in the code more clearly

## Development

With Nix and Just installed, recipes enter the locked Nix development shell automatically:

~~~sh
just build
just test
just check
just flash-test
~~~

The build requires the C3 compiler (`c3c`). The dev shell provides the pinned
version; for a native Autotools build, install `c3c` or set `C3C` to its path.

Use `nix develop` to enter the shell interactively, for example to run
`lefthook install` and enable the local pre-commit hook. The hook checks staged
files without rewriting your working tree. If it fails, run `just fmt` and
stage the intended formatting changes. `nix fmt` is also available on its own.
The formatters cover C, C3, Nix, Python, shell, and Zig sources.
The yacc grammar, standalone Perl and awk tools, and regression fixtures
without source extensions are outside treefmt's coverage.
Nix supplies `c3ls` on x86-64 and ARM64 Linux and ARM64 macOS. On other
systems, install `c3ls` separately to format C3 files.

`just flash-test` runs the Flash snapshot suite against the local Dainemo binary;
pass the Flash checkout path if it is not next to this repository.

`just bump [patch|minor|major]` commits a version change on `master`. `just release`
requires a clean `master`, then atomically pushes the branch and its
version tag. The tag workflow runs the build and regressions, creates the
Autotools source archive, and publishes the GitHub release.

## What should I do before opening an issue?

Before opening an issue, please ensure that:

- Your problem is a specific problem or question or suggestion, not a general
  complaint.

- `$TERM` inside Dainemo is screen, screen-256color, tmux or tmux-256color.
  Check by running `echo $TERM` inside Dainemo.

- You can reproduce the problem with the latest Dainemo release, or a build from
  Git master.

- Your question or issue is not covered [in the
  manual](https://github.com/and-rs/dainemo/blob/master/docs/dainemo.1) (run `man dainemo`).

- Your problem is not mentioned in [the CHANGES
  file](https://raw.githubusercontent.com/and-rs/dainemo/master/CHANGES).

- Nobody else has opened the same issue recently.

## What should I include in an issue?

Please include the output of:

~~~bash
uname -sp && dainemo -V && echo $TERM
~~~

Also include:

- Your platform (Linux, macOS, or whatever).

- A brief description of the problem with steps to reproduce.

- A minimal Dainemo config, if you can't reproduce without a config.

- Your terminal, and `$TERM` inside and outside of Dainemo.

- Logs from Dainemo (see below). Please attach logs to the issue directly rather
  than using a download site or pastebin. Put in a zip file if necessary.

- At most one or two screenshots, if helpful.

## How do I test without a Dainemo config?

Run a separate Dainemo server with `-f/dev/null` to skip loading config files:

~~~bash
dainemo -Ltest kill-server
dainemo -Ltest -f/dev/null new
~~~

## How do I get logs from Dainemo?

Add `-vv` to Dainemo to create three log files in the current directory. If you can
reproduce without a configuration file:

~~~bash
dainemo -Ltest kill-server
dainemo -vv -Ltest -f/dev/null new
~~~

Or if you need your configuration:

~~~bash
dainemo kill-server
dainemo -vv new
~~~

The log files are:

- `dainemo-server*.log`: server log file.

- `dainemo-client*.log`: client log file.

- `dainemo-out*.log`: output log file.

Please attach the log files to your issue.

## What does it mean if an issue is closed?

All it means is that work on the issue is not planned for the near future. See
the issue's comments to find out if contributions would be welcome.

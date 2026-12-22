## Development

Enter the locked Nix environment, then use Just to build and test:

~~~sh
nix develop
just build
just test
just check
just flash-test
~~~

`just flash-test` runs the Flash snapshot suite against the local Dianemo binary;
pass the Flash checkout path if it is not next to this repository.

`just bump [patch|minor|major]` commits a version change on `master`. `just release`
requires a clean `master`, then atomically pushes the branch and its
version tag. The tag workflow runs the build and regressions, creates the
Autotools source archive, and publishes the GitHub release.

## What should I do before opening an issue?

Before opening an issue, please ensure that:

- Your problem is a specific problem or question or suggestion, not a general
  complaint.

- `$TERM` inside Dianemo is screen, screen-256color, tmux or tmux-256color.
  Check by running `echo $TERM` inside Dianemo.

- You can reproduce the problem with the latest Dianemo release, or a build from
  Git master.

- Your question or issue is not covered [in the
  manual](https://github.com/and-rs/dainemo/blob/master/docs/dianemo.1) (run `man dianemo`).

- Your problem is not mentioned in [the CHANGES
  file](https://raw.githubusercontent.com/and-rs/dainemo/master/CHANGES).

- Nobody else has opened the same issue recently.

## What should I include in an issue?

Please include the output of:

~~~bash
uname -sp && dianemo -V && echo $TERM
~~~

Also include:

- Your platform (Linux, macOS, or whatever).

- A brief description of the problem with steps to reproduce.

- A minimal Dianemo config, if you can't reproduce without a config.

- Your terminal, and `$TERM` inside and outside of Dianemo.

- Logs from Dianemo (see below). Please attach logs to the issue directly rather
  than using a download site or pastebin. Put in a zip file if necessary.

- At most one or two screenshots, if helpful.

## How do I test without a Dianemo config?

Run a separate Dianemo server with `-f/dev/null` to skip loading config files:

~~~bash
dianemo -Ltest kill-server
dianemo -Ltest -f/dev/null new
~~~

## How do I get logs from Dianemo?

Add `-vv` to Dianemo to create three log files in the current directory. If you can
reproduce without a configuration file:

~~~bash
dianemo -Ltest kill-server
dianemo -vv -Ltest -f/dev/null new
~~~

Or if you need your configuration:

~~~bash
dianemo kill-server
dianemo -vv new
~~~

The log files are:

- `dianemo-server*.log`: server log file.

- `dianemo-client*.log`: client log file.

- `dianemo-out*.log`: output log file.

Please attach the log files to your issue.

## What does it mean if an issue is closed?

All it means is that work on the issue is not planned for the near future. See
the issue's comments to find out if contributions would be welcome.

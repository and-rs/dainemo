# Obvious program stuff.
bin_PROGRAMS = dainemo
CLEANFILES = dainemo.1.mdoc dainemo.1.man src/commands/cmd-parse.c pane_indicator.o flash.o

# Distribution tarball options.
EXTRA_DIST = \
	README.md COPYING.md TODO.md VERSION examples/example_dainemo.conf \
	$(srcdir)/src/platform/osdep-*.c tools/mdoc2man.awk docs/dainemo.1 \
	src/window/pane-indicator.c3 src/flash/flash.c3
dist_EXTRA_dainemo_SOURCES = $(srcdir)/src/compat/*.[ch]

# Preprocessor flags.
AM_CPPFLAGS += @XOPEN_DEFINES@ \
	-DTMUX_VERSION='"@VERSION@"' \
	-DTMUX_CONF='"$(sysconfdir)/dainemo.conf:~/.dainemo.conf:$$XDG_CONFIG_HOME/dainemo/dainemo.conf:~/.config/dainemo/dainemo.conf"' \
	-DTMUX_LOCK_CMD='"@DEFAULT_LOCK_CMD@"' \
	-DTMUX_TERM='"@DEFAULT_TERM@"' \
	-DTMUX_MOUSE=1
if HAVE_TMUX_SOCK
AM_CPPFLAGS += -DTMUX_SOCK='"@TMUX_SOCK@"'
endif

# Additional object files.
LDADD = $(LIBOBJS) pane_indicator.o flash.o

# Set flags for gcc.
if IS_GCC
AM_CFLAGS += -std=gnu99
if IS_OPTIMIZED
AM_CFLAGS += -O2
else
AM_CFLAGS += -O0
endif
if IS_LTO_AUTO
AM_CFLAGS += -flto=auto
else
if IS_LTO
AM_CFLAGS += -flto
endif
endif
if IS_DEBUG
AM_CFLAGS += -g3 -ggdb
AM_CFLAGS += -Wno-long-long -Wall -W -Wformat=2 -Wno-use-after-free
AM_CFLAGS += -Wmissing-prototypes -Wstrict-prototypes -Wmissing-declarations
AM_CFLAGS += -Wwrite-strings -Wshadow -Wpointer-arith -Wsign-compare
AM_CFLAGS += -Wundef -Wbad-function-cast -Winline -Wno-cast-align
AM_CFLAGS += -Wdeclaration-after-statement -Wno-pointer-sign -Wno-attributes
AM_CFLAGS += -Wno-unused-result -Wno-format-y2k -Wno-unknown-warning-option
AM_CFLAGS += -Wno-maybe-uninitialized
if IS_DARWIN
AM_CFLAGS += -Wno-deprecated-declarations -Wno-macro-redefined
endif
AM_CPPFLAGS += -DDEBUG
endif
AM_CPPFLAGS += -iquote$(srcdir) -iquote$(srcdir)/src \
	-iquote$(srcdir)/src/compat
if IS_ASAN
AM_CPPFLAGS += -DASAN
AM_CFLAGS += -fsanitize=address -fno-omit-frame-pointer
AM_LDFLAGS += -fsanitize=address
endif
endif

# Set flags for Solaris.
if IS_SUNOS
if IS_GCC
AM_CPPFLAGS += -D_XPG6
else
AM_CPPFLAGS += -D_XPG4_2
endif
endif

# Set flags for Sun CC.
if IS_SUNCC
AM_CFLAGS += -erroff=E_EMPTY_DECLARATION
endif

# Set _LINUX_SOURCE_COMPAT for AIX for malloc(0).
if IS_AIX
AM_CPPFLAGS += -D_LINUX_SOURCE_COMPAT=1
endif

# Set flags for NetBSD.
if IS_NETBSD
AM_CPPFLAGS += -D_OPENBSD_SOURCE
endif

# Set flags for Haiku.
if IS_HAIKU
AM_CPPFLAGS += -D_BSD_SOURCE
endif

# Set flags for Cygwin.
if IS_CYGWIN
AM_CPPFLAGS += -DTMUX_SOCK_PERM=0
endif

# List of sources.
dist_dainemo_SOURCES = \
	src/server/alerts.c \
	src/commands/arguments.c \
	src/terminal/attributes.c \
	src/cfg.c \
	src/server/client.c \
	src/commands/cmd-attach-session.c \
	src/commands/cmd-bind-key.c \
	src/commands/cmd-break-pane.c \
	src/commands/cmd-capture-pane.c \
	src/commands/cmd-choose-tree.c \
	src/commands/cmd-command-prompt.c \
	src/commands/cmd-confirm-before.c \
	src/commands/cmd-copy-mode.c \
	src/commands/cmd-detach-client.c \
	src/commands/cmd-display-menu.c \
	src/commands/cmd-display-message.c \
	src/commands/cmd-find-window.c \
	src/commands/cmd-flash.c \
	src/commands/cmd-find.c \
	src/commands/cmd-if-shell.c \
	src/commands/cmd-join-pane.c \
	src/commands/cmd-kill-pane.c \
	src/commands/cmd-kill-server.c \
	src/commands/cmd-kill-session.c \
	src/commands/cmd-kill-window.c \
	src/commands/cmd-list-buffers.c \
	src/commands/cmd-list-clients.c \
	src/commands/cmd-list-commands.c \
	src/commands/cmd-list-keys.c \
	src/commands/cmd-list-panes.c \
	src/commands/cmd-list-sessions.c \
	src/commands/cmd-list-windows.c \
	src/commands/cmd-load-buffer.c \
	src/commands/cmd-lock-server.c \
	src/commands/cmd-move-window.c \
	src/commands/cmd-new-session.c \
	src/commands/cmd-new-window.c \
	src/commands/cmd-parse.y \
	src/commands/cmd-paste-buffer.c \
	src/commands/cmd-pipe-pane.c \
	src/commands/cmd-queue.c \
	src/commands/cmd-refresh-client.c \
	src/commands/cmd-rename-session.c \
	src/commands/cmd-rename-window.c \
	src/commands/cmd-resize-pane.c \
	src/commands/cmd-resize-window.c \
	src/commands/cmd-respawn-pane.c \
	src/commands/cmd-respawn-window.c \
	src/commands/cmd-rotate-window.c \
	src/commands/cmd-run-shell.c \
	src/commands/cmd-save-buffer.c \
	src/commands/cmd-select-layout.c \
	src/commands/cmd-select-pane.c \
	src/commands/cmd-select-window.c \
	src/commands/cmd-send-keys.c \
	src/commands/cmd-server-access.c \
	src/commands/cmd-set-buffer.c \
	src/commands/cmd-set-environment.c \
	src/commands/cmd-set-option.c \
	src/commands/cmd-show-environment.c \
	src/commands/cmd-show-messages.c \
	src/commands/cmd-show-options.c \
	src/commands/cmd-show-prompt-history.c \
	src/commands/cmd-source-file.c \
	src/commands/cmd-split-window.c \
	src/commands/cmd-swap-pane.c \
	src/commands/cmd-swap-window.c \
	src/commands/cmd-switch-client.c \
	src/commands/cmd-unbind-key.c \
	src/commands/cmd-wait-for.c \
	src/commands/cmd.c \
	src/terminal/colour.c \
	src/compat/compat.h \
	src/server/control-notify.c \
	src/server/control.c \
	src/environ.c \
	src/server/events-payload.c \
	src/server/events.c \
	src/file.c \
	src/ui/format-draw.c \
	src/ui/format.c \
	src/ui/fuzzy.c \
	src/terminal/grid-reader.c \
	src/terminal/grid-view.c \
	src/terminal/grid.c \
	src/server/hooks.c \
	src/terminal/hyperlinks.c \
	src/terminal/input-keys.c \
	src/terminal/input.c \
	src/server/job.c \
	src/json.c \
	src/ui/key-bindings.c \
	src/ui/key-string.c \
	src/window/layout-custom.c \
	src/window/layout-set.c \
	src/window/layout.c \
	src/log.c \
	src/ui/menu.c \
	src/window/mode-tree.c \
	src/server/monitor.c \
	src/names.c \
	src/options-table.c \
	src/options.c \
	src/ui/paste.c \
	src/server/proc.c \
	src/ui/prompt-history.c \
	src/ui/prompt.c \
	src/regsub.c \
	src/window/resize.c \
	src/terminal/screen-redraw.c \
	src/terminal/screen-write.c \
	src/terminal/screen.c \
	src/server/server-acl.c \
	src/server/server-client.c \
	src/server/server-fn.c \
	src/server/server.c \
	src/server/session.c \
	src/sort.c \
	src/server/spawn.c \
	src/ui/status.c \
	src/ui/style.c \
	src/server/tmux-protocol.h \
	src/tmux.c \
	src/terminal/tmux-image.h \
	src/tmux.h \
	src/terminal/tty-acs.c \
	src/terminal/tty-draw.c \
	src/terminal/tty-features.c \
	src/terminal/tty-keys.c \
	src/terminal/tty-term.c \
	src/terminal/tty.c \
	src/terminal/utf8-combined.c \
	src/terminal/utf8.c \
	src/window/window-border.c \
	src/window/window-buffer.c \
	src/window/window-client.c \
	src/window/window-clock.c \
	src/window/window-copy.c \
	src/flash/flash.h \
	src/window/window-customize.c \
	src/window/window-panes.c \
	src/window/window-switch.c \
	src/window/window-tree.c \
	src/window/window-visible.c \
	src/window/window.c \
	src/xmalloc.c \
	src/xmalloc.h

# The compile-time version comes from VERSION via configure.
src/tmux.$(OBJEXT): $(srcdir)/VERSION

nodist_dainemo_SOURCES = src/platform/osdep-@PLATFORM@.c

# Add compat file for forkpty.
if NEED_FORKPTY
nodist_dainemo_SOURCES += src/compat/forkpty-@PLATFORM@.c
endif

# Add compat file for Linux session keyrings.
if HAVE_KEYCTL
nodist_dainemo_SOURCES += src/compat/keyring-linux.c
endif

# Add compat file for systemd.
if HAVE_SYSTEMD
nodist_dainemo_SOURCES += src/compat/systemd.c
endif

# Add compat file for utf8proc.
if HAVE_UTF8PROC
nodist_dainemo_SOURCES += src/compat/utf8proc.c
endif

# Enable image support.
if ENABLE_IMAGES
dist_dainemo_SOURCES += \
	src/terminal/image.c \
	src/terminal/image-decode.c \
	src/terminal/image-grid.c \
	src/terminal/image-sixel.c \
	src/terminal/image-kitty.c \
	src/terminal/image-fallback.c
endif

# Add bits for fuzzing if enabled.
if NEED_FUZZING
check_PROGRAMS = \
	fuzz/input-fuzzer \
	fuzz/cmd-parse-fuzzer \
	fuzz/format-fuzzer \
	fuzz/style-fuzzer \
	fuzz/layout-fuzzer \
	fuzz/json-fuzzer \
	fuzz/imsg-frame-fuzzer \
	fuzz/modes-tree-fuzzer \
	fuzz/session-cmds-fuzzer \
	fuzz/copy-mode-fuzzer
fuzz_input_fuzzer_LDFLAGS = $(FUZZING_LIBS)
fuzz_input_fuzzer_LDADD = $(LDADD) $(dainemo_OBJECTS)
fuzz_cmd_parse_fuzzer_LDFLAGS = $(FUZZING_LIBS)
fuzz_cmd_parse_fuzzer_LDADD = $(LDADD) $(dainemo_OBJECTS)
fuzz_format_fuzzer_LDFLAGS = $(FUZZING_LIBS)
fuzz_format_fuzzer_LDADD = $(LDADD) $(dainemo_OBJECTS)
fuzz_style_fuzzer_LDFLAGS = $(FUZZING_LIBS)
fuzz_style_fuzzer_LDADD = $(LDADD) $(dainemo_OBJECTS)
fuzz_layout_fuzzer_LDFLAGS = $(FUZZING_LIBS)
fuzz_layout_fuzzer_LDADD = $(LDADD) $(dainemo_OBJECTS)
fuzz_json_fuzzer_LDFLAGS = $(FUZZING_LIBS)
fuzz_json_fuzzer_LDADD = $(LDADD) $(dainemo_OBJECTS)
fuzz_imsg_frame_fuzzer_LDFLAGS = $(FUZZING_LIBS)
fuzz_imsg_frame_fuzzer_LDADD = $(LDADD) $(dainemo_OBJECTS)
fuzz_modes_tree_fuzzer_LDFLAGS = $(FUZZING_LIBS)
fuzz_modes_tree_fuzzer_LDADD = $(LDADD) $(dainemo_OBJECTS)
fuzz_session_cmds_fuzzer_LDFLAGS = $(FUZZING_LIBS)
fuzz_session_cmds_fuzzer_LDADD = $(LDADD) $(dainemo_OBJECTS)
fuzz_copy_mode_fuzzer_LDFLAGS = $(FUZZING_LIBS)
fuzz_copy_mode_fuzzer_LDADD = $(LDADD) $(dainemo_OBJECTS)
endif

# C3 components are linked by the C compiler with the rest of the program.
pane_indicator.o: $(srcdir)/src/window/pane-indicator.c3 Makefile
	$(AM_V_GEN)$(C3C) compile-only --obj-out . --use-stdlib=no --reloc=pic $(C3FLAGS) "$(srcdir)/src/window/pane-indicator.c3"

flash.o: $(srcdir)/src/flash/flash.c3 Makefile
	$(AM_V_GEN)$(C3C) compile-only --obj-out . --use-stdlib=no --reloc=pic $(C3FLAGS) "$(srcdir)/src/flash/flash.c3"

# Install dainemo.1 in the right format.
install-exec-hook:
	if test x@MANFORMAT@ = xmdoc; then \
	sed -e "s|@SYSCONFDIR@|$(sysconfdir)|g" $(srcdir)/docs/dainemo.1 \
			>dainemo.1.mdoc; \
	else \
	sed -e "s|@SYSCONFDIR@|$(sysconfdir)|g" $(srcdir)/docs/dainemo.1| \
		$(AWK) -f $(srcdir)/tools/mdoc2man.awk >dainemo.1.man; \
	fi
	$(mkdir_p) $(DESTDIR)$(mandir)/man1
	$(INSTALL_DATA) dainemo.1.@MANFORMAT@ \
		$(DESTDIR)$(mandir)/man1/dainemo.1

# And uninstall it.
uninstall-hook:
	rm -f $(DESTDIR)$(mandir)/man1/dainemo.1

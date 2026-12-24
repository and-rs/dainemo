#!/bin/sh

# The normal-mode badge belongs to the client viewport, not a pane grid.
. ./regress-common.inc

PATH=/bin:/usr/bin
TERM=screen
LC_ALL=C.UTF-8
export TERM LC_ALL

[ -z "$TEST_TMUX" ] && TEST_TMUX=$(readlink -f ../dainemo)
DIR=$(test_tmpdir) || exit 1
outer() { "$TEST_TMUX" -S "$DIR/outer" -f/dev/null "$@"; }
inner() { "$TEST_TMUX" -S "$DIR/inner" -f/dev/null "$@"; }
trap 'outer kill-server 2>/dev/null; inner kill-server 2>/dev/null; rm -rf "$DIR"' 0

mkfifo "$DIR/input" || exit 1
inner new -d -x20 -y5 "exec cat '$DIR/input'" || exit 1
inner set -g status off || exit 1
inner set -g copy-mode-position-format '#[align=right]COPY' || exit 1
outer new -d -x20 -y5 "unset TMUX; export TERM=screen; '$TEST_TMUX' -S '$DIR/inner' attach" || exit 1
outer set -g status off || exit 1
wait_for_clients 1 inner || exit 1
exec 3>"$DIR/input"

badge='12345678901 Dainemo'
printf '12345678901234567890' >&3
wait_for_output "$badge" outer capture-pane -p -S0 -E0 || exit 1
wait_for_output '12345678901234567890' inner capture-pane -p -S0 -E0 || exit 1

# Redraws into the label's columns must leave it visible.
printf '\033[1;14HABCDEFG' >&3
wait_for_output '1234567890123ABCDEFG' inner capture-pane -p -S0 -E0 || exit 1
wait_for_output "$badge" outer capture-pane -p -S0 -E0 || exit 1

inner copy-mode || exit 1
inner send-keys -X start-of-line || exit 1
wait_for_output '1234567890123ABCCOPY' outer capture-pane -p -S0 -E0 || exit 1
inner send-keys -X cancel || exit 1
wait_for_output "$badge" outer capture-pane -p -S0 -E0 || exit 1

# A reverse index must move the original row, not the overlay.
printf '\033[H\033M' >&3
wait_for_output '1234567890123ABCDEFG' outer capture-pane -p -S1 -E1 || exit 1
wait_for_output '            Dainemo' outer capture-pane -p -S0 -E0 || exit 1

# Scroll up again: the label stays at the top and out of the pane's history.
printf '\033[5;1H\n' >&3
wait_for_output "$badge" outer capture-pane -p -S0 -E0 || exit 1
if inner capture-pane -p -S- | grep -q Dainemo; then
	exit 1
fi

inner set-option -s pane-indicator off || exit 1
wait_for_output '1234567890123ABCDEFG' outer capture-pane -p -S0 -E0 || exit 1
inner set-option -s pane-indicator on || exit 1
wait_for_output "$badge" outer capture-pane -p -S0 -E0 || exit 1

# Put the active pane below a split. The badge stays at the top of the client.
inner split-window -v -l 2 'exec sleep 100' || exit 1
wait_for_text '─' outer capture-pane -p -S2 -E2 || exit 1
printf '\033[1;1H12345678901234567890' >&3
wait_for_output "$badge" outer capture-pane -p -S0 -E0 || exit 1
wait_until capture_has_count Dainemo 1 "$DIR/capture" outer capture-pane -p ||
	exit 1

# A top status line moves the badge down to the first viewport row.
inner set -g status-position top \; set -g status on \; \
	set -g status-format[0] 'TOP' || exit 1
wait_for_output 'TOP' outer capture-pane -p -S0 -E0 || exit 1
printf '\033[1;1H12345678901234567890' >&3
wait_for_output "$badge" outer capture-pane -p -S1 -E1 || exit 1

# The right sidebar takes space from the viewport; the badge stays beside it.
inner set -g side-status-width 5 \; set -g side-status right || exit 1
wait_for_text ' Dainemo │' outer capture-pane -p -S1 -E1 || exit 1

# Pan across a wider window. The badge stays at the client's right edge.
inner set -g side-status off \; set -g status off \; \
	resize-window -x30 -y5 || exit 1
printf '\033[1;1Habcdefghijklmnopqrstuvwxyz1234' >&3
wait_for_output 'abcdefghijklmnopqrstuvwxyz1234' inner capture-pane -t %0 \
	-p -S0 -E0 || exit 1
inner refresh-client -R 5 || exit 1
wait_for_output 'fghijklmnop Dainemo' outer capture-pane -p -S0 -E0 || exit 1

#!/bin/sh

# The normal-mode label is drawn on the attached client, not the pane grid.
. ./regress-common.inc

PATH=/bin:/usr/bin
TERM=screen
export TERM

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

printf '12345678901234567890' >&3
wait_for_output '1234567890123Dainemo' outer capture-pane -p -S0 -E0 || exit 1
wait_for_output '12345678901234567890' inner capture-pane -p -S0 -E0 || exit 1

# Redraws into the label's columns must leave it visible.
printf '\033[1;14HABCDEFG' >&3
wait_for_output '1234567890123ABCDEFG' inner capture-pane -p -S0 -E0 || exit 1
wait_for_output '1234567890123Dainemo' outer capture-pane -p -S0 -E0 || exit 1

inner copy-mode || exit 1
inner send-keys -X start-of-line || exit 1
wait_for_output '1234567890123ABCCOPY' outer capture-pane -p -S0 -E0 || exit 1
inner send-keys -X cancel || exit 1
wait_for_output '1234567890123Dainemo' outer capture-pane -p -S0 -E0 || exit 1

# A reverse index must move the original row, not the overlay.
printf '\033[H\033M' >&3
wait_for_output '1234567890123ABCDEFG' outer capture-pane -p -S1 -E1 || exit 1
wait_for_output '             Dainemo' outer capture-pane -p -S0 -E0 || exit 1

# Scroll up again: the label stays at the top and out of the pane's history.
printf '\033[5;1H\n' >&3
wait_for_output '1234567890123Dainemo' outer capture-pane -p -S0 -E0 || exit 1
if inner capture-pane -p -S- | grep -q Dainemo; then
	exit 1
fi

inner set-option -s pane-indicator off || exit 1
wait_for_output '1234567890123ABCDEFG' outer capture-pane -p -S0 -E0 || exit 1
inner set-option -s pane-indicator on || exit 1
wait_for_output '1234567890123Dainemo' outer capture-pane -p -S0 -E0 || exit 1

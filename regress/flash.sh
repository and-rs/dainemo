#!/bin/sh

. ./regress-common.inc

PATH=/bin:/usr/bin
TERM=screen-256color
export PATH TERM

[ -z "$TEST_TMUX" ] && TEST_TMUX=$(readlink -f ../dainemo)
DIR=$(test_tmpdir) || exit 1
outer() { "$TEST_TMUX" -S "$DIR/outer" -f/dev/null "$@"; }
inner() { "$TEST_TMUX" -S "$DIR/inner" -f/dev/null "$@"; }
trap 'outer kill-server 2>/dev/null; inner kill-server 2>/dev/null; rm -rf "$DIR"' 0

mkfifo "$DIR/input" || exit 1
inner new -d -x40 -y7 "exec cat '$DIR/input'" || exit 1
inner set -g window-size manual || exit 1
inner set -w mode-keys vi || exit 1
inner set -w copy-mode-position-format '' || exit 1
inner set -g status-right 'STATUS-TAIL' || exit 1
inner set -g message-style 'fg=white,bg=blue,fill=blue' || exit 1
inner bind f flash || exit 1
inner bind -T copy-mode-vi f flash || exit 1
outer new -d -x40 -y8 'exec sleep 100' || exit 1
outer set -g status off || exit 1
outer respawn-pane -k "unset TMUX; export TERM=$TERM; '$TEST_TMUX' -S '$DIR/inner' attach" || exit 1
wait_for_clients 1 inner || exit 1
exec 3>"$DIR/input"
printf '\t界alpha!\r\n\t界alpine!\r\n\033[31mready\033[0m' >&3
printf '\0337\033[4;1H\033[32m│\033[31medge\033[32m│█\033[0m\0338' >&3
original=$(printf '\033[31mready')
border=$(printf '\033[32m│█')
wait_for_text "$original" outer capture-pane -pe -S2 -E2 || exit 1
wait_for_text "$border" outer capture-pane -pe -S3 -E3 || exit 1
wait_for_text 'STATUS-TAIL' outer capture-pane -p -S7 -E7 || exit 1

position() {
	wait_for_output "$1" inner display-message -p '#{copy_cursor_x},#{copy_cursor_y},#{scroll_position}'
}

backdrop_is_bright_black() {
	capture=$(outer capture-pane -pe -S2 -E2) || return 1
	printf '%s\n' "$capture" | grep -Eq "$(printf '\033')\[(90|38;5;8)mready"
}

border_is_green() {
	capture=$(outer capture-pane -pe -S3 -E3) || return 1
	esc=$(printf '\033')
	printf '%s\n' "$capture" | grep -Eq "${esc}\[32m(${esc}\[49m)?│█"
}

# Typing an available continuation refines the query and preserves labels.
outer send-keys C-b f || exit 1
wait_for_output 'Flash:' outer capture-pane -p -S7 -E7 || exit 1
wait_until backdrop_is_bright_black || exit 1
wait_for_text "$border" outer capture-pane -pe -S3 -E3 || exit 1
wait_for_text "$original" inner capture-pane -pe -S2 -E2 || exit 1
outer send-keys a l || exit 1
wait_for_output 'Flash: al' outer capture-pane -p -S7 -E7 || exit 1
wait_for_text '界algha!' outer capture-pane -p -S0 -E0 || exit 1
position '5,2,0' || exit 1
outer send-keys p || exit 1
wait_for_text '界alpga!' outer capture-pane -p -S0 -E0 || exit 1
wait_for_text '界alpha!' inner capture-pane -p -S0 -E0 || exit 1
outer send-keys g || exit 1
position '10,0,0' || exit 1
wait_for_text '界alpha!' outer capture-pane -p -S0 -E0 || exit 1
wait_for_text "$original" outer capture-pane -pe -S2 -E2 || exit 1
wait_for_text 'STATUS-TAIL' outer capture-pane -p -S7 -E7 || exit 1

# A second jump extends a selection instead of recreating copy mode.
inner send-keys -X begin-selection || exit 1
outer send-keys f a l p i Enter || exit 1
position '10,1,0' || exit 1
wait_for_output '1,10,0,10,1' inner display-message -p \
	'#{selection_active},#{selection_start_x},#{selection_start_y},#{selection_end_x},#{selection_end_y}' || exit 1

# Escape preserves the existing cursor and selection, or restores a live pane.
outer send-keys f z || exit 1
wait_for_output 'Flash: z' outer capture-pane -p -S7 -E7 || exit 1
outer send-keys Escape || exit 1
wait_for_text 'STATUS-TAIL' outer capture-pane -p -S7 -E7 || exit 1
position '10,1,0' || exit 1
wait_for_output 1 inner display-message -p '#{selection_active}' || exit 1
inner send-keys -X cancel || exit 1
outer send-keys C-b f || exit 1
wait_for_text 'Flash:' outer capture-pane -p || exit 1
outer send-keys Escape || exit 1
wait_for_output 0 inner display-message -p '#{pane_in_mode}' || exit 1
wait_for_text "$original" outer capture-pane -pe -S2 -E2 || exit 1

# Box drawing and block glyphs keep their color and cannot be jump targets.
# A label for text ending at the border must leave the border in place.
outer send-keys C-b f || exit 1
wait_for_output 'Flash:' outer capture-pane -p -S7 -E7 || exit 1
outer send-keys -l '│' || exit 1
outer send-keys Enter || exit 1
wait_for_output 'Flash: │' outer capture-pane -p -S7 -E7 || exit 1
position '5,2,0' || exit 1
outer send-keys BSpace e d g e || exit 1
wait_for_output 'Flash: edge' outer capture-pane -p -S7 -E7 || exit 1
wait_until border_is_green || exit 1
outer send-keys Enter || exit 1
position '1,3,0' || exit 1
inner send-keys -X cancel || exit 1

# Enter can land on a wide character in history without scrolling the view.
printf '\r\nline1\r\nline2\r\nline3\r\nline4\r\nline5\r\nline6\r\nline7\r\nend' >&3
wait_for_text end inner capture-pane -p || exit 1
inner copy-mode \; send-keys -X history-top || exit 1
offset=$(inner display-message -p '#{scroll_position}') || exit 1
[ "$offset" -gt 0 ] || exit 1
outer send-keys f || exit 1
outer send-keys -l '界a' || exit 1
outer send-keys Enter || exit 1
position "8,0,$offset" || exit 1

# Resize clears a live Flash session, so an old label cannot move the cursor.
inner send-keys -X cancel || exit 1
outer send-keys C-b f || exit 1
wait_for_text 'Flash:' outer capture-pane -p || exit 1
inner resize-window -x39 -y7 || exit 1
wait_for_output 0 inner display-message -p '#{pane_in_mode}' || exit 1

# A disabled status line must not make text behind the prompt jumpable.
inner set -g status off || exit 1
inner resize-window -x39 -y8 || exit 1
printf '\033[H\033[2J\033[8;1Hhidden' >&3
wait_for_text hidden inner capture-pane -p -S7 -E7 || exit 1
outer send-keys C-b : || exit 1
outer send-keys -l flash || exit 1
outer send-keys Enter || exit 1
wait_for_text 'Flash:' outer capture-pane -p || exit 1
outer send-keys -l hidden || exit 1
outer send-keys Enter || exit 1
wait_for_text 'Flash: hidden' outer capture-pane -p || exit 1

# Replacing copy mode closes Flash, including the temporary copy-mode entry.
inner clock-mode || exit 1
wait_for_output '' inner display-message -p '#{copy_cursor_x}' || exit 1
outer send-keys Escape || exit 1
wait_for_output 0 inner display-message -p '#{pane_in_mode}' || exit 1

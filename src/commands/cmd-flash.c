#include "tmux.h"
#include "../flash/flash.h"

static enum cmd_retval cmd_flash_exec(struct cmd *, struct cmdq_item *);

const struct cmd_entry cmd_flash_entry = {
	.name = "flash",
	.description = "Jump to a visible match in a pane.",
	.args = {"t:", 0, 0, NULL},
	.usage = CMD_TARGET_PANE_USAGE,
	.target = {'t', CMD_FIND_PANE, 0},
	.exec = cmd_flash_exec
};

static enum cmd_retval
cmd_flash_exec(struct cmd *self, struct cmdq_item *item)
{
	struct client *c = cmdq_get_client(item);
	struct cmd_find_state *target = cmdq_get_target(item);
	struct window_pane *wp = target->wp;
	struct window_mode_entry *wme = TAILQ_FIRST(&wp->modes);
	int opened = (wme == NULL);

	if (c == NULL || c->session == NULL || (c->flags & CLIENT_CONTROL) ||
	    c->session->curw->window != wp->window ||
	    !window_pane_is_visible(wp)) {
		cmdq_error(
			item,
			"flash requires a pane visible to an attached client"
		);
		return (CMD_RETURN_ERROR);
	}
	if (c->prompt != NULL || window_pane_has_prompt(wp)) {
		cmdq_error(item, "a prompt is already open");
		return (CMD_RETURN_ERROR);
	}
	if (!opened && wme->mode != &window_copy_mode) {
		cmdq_error(item, "flash requires a live pane or copy mode");
		return (CMD_RETURN_ERROR);
	}
	if (opened &&
	    window_pane_set_mode(
		    wp, wp, &window_copy_mode, item, NULL, cmd_get_args(self)
	    ) != 0)
		return (CMD_RETURN_ERROR);
	if (window_copy_flash_start(wp, c, opened) != 0) {
		cmdq_error(item, "flash is already open in this pane");
		return (CMD_RETURN_ERROR);
	}
	return (CMD_RETURN_NORMAL);
}

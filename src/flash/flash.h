#ifndef DAINEMO_FLASH_H
#define DAINEMO_FLASH_H

/* Backing-grid coordinates, including scrollback and excluding the gutter. */
struct flash_view {
	u_int x, y, width, height;
	u_int cursor_x, cursor_y;
};

struct flash_match {
	u_int x, y;
	u_int label_x;
	u_int label;
};

struct flash_results {
	struct flash_match next;
	u_int found;
	u_int count;
	struct flash_match labels[52];
};

/* Byte count, zero for gaps, or -1 for line art. */
int flash_grid_cell(struct grid *, u_int, u_int, char *, u_int *);
void flash_search(
	struct grid *,
	const struct flash_view *,
	const char *,
	struct flash_results *
);
int window_copy_flash_start(struct window_pane *, struct client *, int);
int window_copy_flash_cancel(struct window_mode_entry *);

#endif

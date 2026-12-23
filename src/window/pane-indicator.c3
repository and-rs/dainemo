module pane_indicator;

extern fn char* options_get_string(void* options, char* name);
extern fn char* format_expand(void* formats, char* value);
extern fn void screen_write_cursormove(void* ctx, int x, int y, int origin);
extern fn void format_draw(void* ctx, void* style, uint width, char* text, void* ranges, int flags);
extern fn void free(void* ptr);
extern fn void tty_draw_pane_indicator(void* tty, uint x, uint y, char* text, uint width);

fn void draw_copy(
	void* ctx,
	void* style,
	void* options,
	void* formats,
	uint row,
	uint left,
	uint width,
	int visible
) @export("pane_indicator_draw_copy")
{
	if (row != 0 || !visible) return;
	char* value = options_get_string(options, "copy-mode-position-format");
	if (!*value) return;
	char* expanded = format_expand(formats, value);
	if (*expanded)
	{
		screen_write_cursormove(ctx, (int)left, 0, 0);
		format_draw(ctx, style, width, expanded, null, 0);
	}
	free(expanded);
}

fn void draw_normal(
	void* tty,
	uint pane_width,
	uint px,
	uint width,
	uint x,
	uint y
) @export("pane_indicator_draw_normal")
{
	const LABEL = " Dainemo ";
	uint length = (uint)LABEL.len;
	if (pane_width < length) return;

	uint start = pane_width - length;
	uint left = px > start ? px : start;
	uint right = px + width < pane_width ? px + width : pane_width;
	if (left < right)
	{
		tty_draw_pane_indicator(tty, x + left - px, y, LABEL.ptr + (left - start), right - left);
	}
}

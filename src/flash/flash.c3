module flash;

extern fn int flash_grid_cell(void* grid, uint x, uint y, char* bytes, uint* width);
extern fn uint grid_line_length(void* grid, uint y);
extern fn usz strlen(char* text);
extern fn int memcmp(void* left, void* right, usz length);
extern fn void* xreallocarray(void* ptr, usz count, usz size);
extern fn void free(void* ptr);
alias Compare = fn int(void*, void*);
extern fn void qsort(void* items, usz count, usz size, Compare compare);

const LABELS = "asdfghjklqwertyuiopzxcvbnmASDFGHJKLQWERTYUIOPZXCVBNM";

struct View
{
	uint x, y, width, height;
	uint cursor_x, cursor_y;
}

struct Match
{
	uint x, y;
	uint label_x;
	uint label;
}

struct Results
{
	Match next;
	uint found;
	uint count;
	Match[52] labels;
}

struct Candidate
{
	Match match;
	ulong distance;
}

// Match whole terminal cells. Tabs are gaps; padding cells cannot be targets.
fn bool match_at(void* grid, uint x, uint y, uint right, char* pattern, usz length, uint* end, uint* last)
{
	char[32] bytes;
	uint width;
	usz offset = 0;
	for (uint col = x; col < right;)
	{
		int size = flash_grid_cell(grid, col, y, &bytes[0], &width);
		if (size < 0) return false;
		if (size == 0)
		{
			if (col == x) return false;
			col += width > 0 ? width : 1;
			continue;
		}
		if (width == 0 || width > right - col || (usz)size > length - offset) return false;
		if (memcmp(&bytes[0], pattern + offset, (usz)size) != 0) return false;
		offset += (usz)size;
		if (offset == length)
		{
			*last = col;
			*end = col + width;
			return true;
		}
		col += width;
	}
	return false;
}

fn int rank(void* lhs, void* rhs)
{
	Candidate* a = (Candidate*)lhs;
	Candidate* b = (Candidate*)rhs;
	if (a.distance != b.distance) return a.distance < b.distance ? -1 : 1;
	if (a.match.y != b.match.y) return a.match.y < b.match.y ? -1 : 1;
	if (a.match.x != b.match.x) return a.match.x < b.match.x ? -1 : 1;
	return 0;
}

fn bool add_label(Results* out, Match* match, char label, bool* unavailable)
{
	if (unavailable[label]) return false;
	for (uint i = 0; i < out.count; i++)
	{
		Match* drawn = &out.labels[i];
		if (drawn.y == match.y && drawn.label_x == match.label_x) return false;
	}
	match.label = label;
	out.labels[out.count++] = *match;
	unavailable[label] = true;
	return true;
}

fn void search(void* grid, View* view, char* pattern, Results* out) @export("flash_search")
{
	Results previous = *out;
	out.count = 0;
	out.found = 0;
	usz length = strlen(pattern);
	if (length == 0) return;

	Candidate* candidates = null;
	defer free(candidates);
	usz count = 0;
	usz capacity = 0;
	bool[256] unavailable = {};
	bool forward = false;
	uint right = view.x + view.width;
	ulong cursor = (ulong)view.cursor_y * view.width + view.cursor_x;

	for (uint y = view.y; y < view.y + view.height; y++)
	{
		uint length_on_grid = grid_line_length(grid, y);
		uint row_end = length_on_grid < right ? length_on_grid : right;
		for (uint x = view.x; x < row_end; x++)
		{
			uint end, last;
			if (!match_at(grid, x, y, row_end, pattern, length, &end, &last)) continue;
			Match match = { .x = x, .y = y, .label_x = last };
			bool after_cursor = y > view.cursor_y || (y == view.cursor_y && x > view.cursor_x);
			if (!out.found || (!forward && after_cursor))
			{
				out.next = match;
				out.found = 1;
				forward = after_cursor;
			}

			// A label must not steal a key that can extend the current query.
			for (uint col = end; col < right;)
			{
				char[32] bytes;
				uint width;
				int size = flash_grid_cell(grid, col, y, &bytes[0], &width);
				if (size < 0) break;
				if (col == end && width > 0 && width <= right - col) match.label_x = col;
				if (size == 1) unavailable[bytes[0]] = true;
				if (size != 0) break;
				col += width > 0 ? width : 1;
			}
			if (count == capacity)
			{
				capacity = capacity == 0 ? 64 : capacity * 2;
				candidates = (Candidate*)xreallocarray(candidates, capacity, Candidate::size);
			}
			ulong pos = (ulong)y * view.width + x;
			candidates[count++] = { .match = match, .distance = pos > cursor ? pos - cursor : cursor - pos };
		}
	}
	if (count == 0) return;
	qsort(candidates, count, Candidate::size, &rank);

	// Retain lowercase labels for matches that survive a query edit.
	for (usz i = 0; i < count; i++)
	{
		Match* match = &candidates[i].match;
		for (uint j = 0; j < previous.count; j++)
		{
			Match* old = &previous.labels[j];
			if (old.x == match.x && old.y == match.y && old.label >= 'a' && old.label <= 'z')
			{
				add_label(out, match, (char)old.label, &unavailable[0]);
				break;
			}
		}
	}
	usz label = 0;
	for (usz i = 0; i < count && label < LABELS.len; i++)
	{
		Match* match = &candidates[i].match;
		if (match.label != 0) continue;
		while (label < LABELS.len && unavailable[LABELS[label]]) label++;
		if (label < LABELS.len && add_label(out, match, LABELS[label], &unavailable[0])) label++;
	}
}

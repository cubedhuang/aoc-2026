package main

import "core:container/queue"
import "core:fmt"
import "core:strings"

input_9 := #load("input/9.input", string)

Tile :: enum u8 {
	Obstruction = '#',
	Damaged     = '.',
	Vertical    = '|',
	Horizontal  = '-',
	BelowRight  = 'F',
	BelowLeft   = '7',
	AboveRight  = 'L',
	AboveLeft   = 'J',
}

Dir :: enum u8 {
	N,
	E,
	S,
	W,
}

tile_dirs := #partial #sparse[Tile]bit_set[Dir] {
	.Vertical   = {.N, .S},
	.Horizontal = {.W, .E},
	.BelowRight = {.S, .E},
	.BelowLeft  = {.S, .W},
	.AboveRight = {.N, .E},
	.AboveLeft  = {.N, .W},
}
dir_tile :: proc(dirs: bit_set[Dir]) -> Tile {
	switch dirs {
	case {.N, .S}:
		return .Vertical
	case {.W, .E}:
		return .Horizontal
	case {.S, .E}:
		return .BelowRight
	case {.S, .W}:
		return .BelowLeft
	case {.N, .E}:
		return .AboveRight
	case {.N, .W}:
		return .AboveLeft
	}
	panic("invalid dir_tile arg")
}

tile_times := #partial #sparse[Tile]int {
	.Vertical   = 2,
	.Horizontal = 3,
	.BelowRight = 5,
	.BelowLeft  = 7,
	.AboveRight = 11,
	.AboveLeft  = 13,
}

day_9_load :: proc() -> (input: string, grid: [][]Tile) {
	input = strings.clone(input_9)
	lines := strings.split_lines(input[:len(input) - 1])
	grid = transmute([][]Tile)lines
	return
}

day_9_1_solve :: proc(grid: [][]Tile) {
	for {
		changes := false

		for &row, r in grid {
			for &cell, c in row {
				if cell != .Damaged do continue

				determine_side :: proc(
					grid: [][]Tile,
					r, c: int,
					has: Dir,
					dir: Dir,
				) -> (
					must: bit_set[Dir],
					cant: bit_set[Dir],
				) {
					if r < 0 || r >= len(grid) || c < 0 || c >= len(grid[0]) do return {}, {dir}
					else if cell := grid[r][c]; cell == .Damaged do return {}, {}
					else if has in tile_dirs[cell] do return {dir}, {}
					else do return {}, {dir}
				}

				must, cant: bit_set[Dir]
				a, b := determine_side(grid, r - 1, c, .S, .N)
				must, cant = must | a, cant | b
				a, b = determine_side(grid, r + 1, c, .N, .S)
				must, cant = must | a, cant | b
				a, b = determine_side(grid, r, c + 1, .W, .E)
				must, cant = must | a, cant | b
				a, b = determine_side(grid, r, c - 1, .E, .W)
				must, cant = must | a, cant | b

				shape: bit_set[Dir]
				if card(must) > 2 do panic("unresolvable")
				else if card(must) == 2 do shape = must
				else if card(cant) == 2 do shape = ~cant

				if shape != nil {
					changes = true
					cell = dir_tile(shape)
				}
			}
		}

		if !changes do break
	}
}

day_9_time :: proc(grid: [][]Tile) -> (t: int) {
	for row, r in grid {
		for cell, c in row {
			t += tile_times[cell] * (1 + r + 1000 * c)
		}
	}
	return
}

day_9_1 :: proc() {
	input, grid := day_9_load()
	defer delete(input)
	defer delete(grid)
	day_9_1_solve(grid)
	fmt.println(day_9_time(grid))
}

day_9_2 :: proc() {
	input, grid := day_9_load()
	defer delete(input)
	defer delete(grid)
	// probably doing the easy stuff will make the backtracking faster?
	// actually now that i think about it backtracking would have solved these first anyways
	day_9_1_solve(grid)

	Edge :: enum u8 {
		Unknown,
		Connected,
		Disconnected,
	}
	Edge_Ref :: struct {
		horizontal: bool,
		r, c:       int,
	}

	Log :: union {
		Log_Edge,
		Log_End,
	}
	Log_Edge :: struct {
		edge: Edge_Ref,
		old:  Edge,
	}
	Log_End :: struct {
		cell: [2]int,
		old:  [2]int,
	}

	Solver :: struct {
		// NOTE: only updated at the very end; use h/v/other_end. this is just good for looking up #
		grid:       [][]Tile,
		// h[r][c] is the edge between grid[r][c] and grid[r][c+1]
		// v[r][c] is the edge between grid[r][c] and grid[r+1][c]
		h, v:       [][]Edge,
		other_end:  [][][2]int,
		log:        [dynamic]Log,
		connected:  int,
		open_cells: int,
	}

	edge_ref :: proc(s: ^Solver, r, c: int, dir: Dir) -> (Edge_Ref, bool) {
		if r < 0 || r >= len(s.other_end) || c < 0 || c >= len(s.other_end[0]) do return {}, false
		switch dir {
		case .N:
			if r <= 0 do return {}, false
			return {false, r - 1, c}, true
		case .S:
			if r >= len(s.other_end) - 1 do return {}, false
			return {false, r, c}, true
		case .W:
			if c <= 0 do return {}, false
			return {true, r, c - 1}, true
		case .E:
			if c >= len(s.other_end[0]) - 1 do return {}, false
			return {true, r, c}, true
		}
		unreachable()
	}

	get_edge :: proc(s: ^Solver, r, c: int, dir: Dir) -> Edge {
		ref, ok := edge_ref(s, r, c, dir)
		if !ok do return .Disconnected
		return s.h[ref.r][ref.c] if ref.horizontal else s.v[ref.r][ref.c]
	}

	cell_dirs :: proc(
		s: ^Solver,
		r, c: int,
	) -> (
		connected: bit_set[Dir],
		disconnected: bit_set[Dir],
	) {
		for d in Dir {
			edge := get_edge(s, r, c, d)
			if edge == .Connected do connected |= {d}
			else if edge == .Disconnected do disconnected |= {d}
		}
		return
	}

	@(require_results)
	set_edge :: proc(s: ^Solver, ref: Edge_Ref, to: Edge) -> (ok: bool) {
		if ref.horizontal {
			edge := s.h[ref.r][ref.c]
			if edge != .Unknown {
				if edge == to do return true
				else do return false
			}
			if to == .Connected {
				a, b := s.other_end[ref.r][ref.c], s.other_end[ref.r][ref.c + 1]
				if a == {ref.r, ref.c + 1} && s.connected + 1 != s.open_cells {
					return false
				}
				s.connected += 1
				append(
					&s.log,
					Log_End{a, s.other_end[a.x][a.y]},
					Log_End{b, s.other_end[b.x][b.y]},
				)
				s.other_end[a.x][a.y], s.other_end[b.x][b.y] = b, a
			}
			append(&s.log, Log_Edge{ref, edge})
			s.h[ref.r][ref.c] = to
			return true
		} else {
			edge := s.v[ref.r][ref.c]
			if edge != .Unknown {
				if edge == to do return true
				else do return false
			}
			if to == .Connected {
				a, b := s.other_end[ref.r][ref.c], s.other_end[ref.r + 1][ref.c]
				if a == {ref.r + 1, ref.c} && s.connected + 1 != s.open_cells {
					return false
				}
				s.connected += 1
				append(
					&s.log,
					Log_End{a, s.other_end[a.x][a.y]},
					Log_End{b, s.other_end[b.x][b.y]},
				)
				s.other_end[a.x][a.y], s.other_end[b.x][b.y] = b, a
			}
			append(&s.log, Log_Edge{ref, edge})
			s.v[ref.r][ref.c] = to
			return true
		}
	}

	// only propagates *guaranteed* connections
	//
	// ok = false when there are contradictions
	@(require_results)
	propagate :: proc(s: ^Solver) -> (ok: bool) {
		q: queue.Queue([2]int)
		defer queue.destroy(&q)
		for row, r in s.other_end {
			for cell, c in row {
				queue.enqueue(&q, {r, c})
			}
		}
		for queue.len(q) > 0 {
			cell := queue.dequeue(&q)
			r, c := cell.x, cell.y
			if r < 0 || r >= len(s.other_end) || c < 0 || c >= len(s.other_end[0]) do continue
			connected, disconnected := cell_dirs(s, r, c)
			if s.grid[r][c] == .Obstruction do continue
			if card(connected) >= 3 || card(disconnected) >= 3 do return false
			if card(connected) + card(disconnected) == 4 do continue
			if card(connected) == 2 do for other in ~connected {
				ref := edge_ref(s, r, c, other) or_continue
				set_edge(s, ref, .Disconnected) or_return
				queue.append(&q, {r - 1, c}, {r + 1, c}, {r, c - 1}, {r, c + 1})
			}
			else if card(disconnected) == 2 do for other in ~disconnected {
				ref := edge_ref(s, r, c, other) or_continue
				set_edge(s, ref, .Connected) or_return
				queue.append(&q, {r - 1, c}, {r + 1, c}, {r, c - 1}, {r, c + 1})
			}
		}
		return true
	}

	solve :: proc(s: ^Solver) -> (ok: bool) {
		propagate(s) or_return
		if s.connected == s.open_cells do return true

		guess_target: Edge_Ref
		choose: for row, r in s.other_end {
			for cell, c in row {
				connected, disconnected := cell_dirs(s, r, c)
				if card(connected) + card(disconnected) == 4 do continue
				for d in ~(connected | disconnected) {
					guess_target, ok = edge_ref(s, r, c, d)
					assert(ok, "unknown edge ref must be valid")
					break choose
				}
			}
		}

		log_start := len(s.log)
		if set_edge(s, guess_target, .Connected) && solve(s) do return true
		rollback(s, log_start)

		set_edge(s, guess_target, .Disconnected) or_return
		return solve(s)
	}

	rollback :: proc(s: ^Solver, target_len: int) {
		for len(s.log) > target_len {
			log := pop(&s.log)
			switch log in log {
			case Log_Edge:
				if log.edge.horizontal {
					if s.h[log.edge.r][log.edge.c] == .Connected do s.connected -= 1
					s.h[log.edge.r][log.edge.c] = log.old
				} else {
					if s.v[log.edge.r][log.edge.c] == .Connected do s.connected -= 1
					s.v[log.edge.r][log.edge.c] = log.old
				}
			case Log_End:
				s.other_end[log.cell.x][log.cell.y] = log.old
			}
		}
	}

	update_grid :: proc(s: ^Solver) {
		for row, r in s.grid {
			for &cell, c in row {
				if cell != .Damaged do continue
				connected, _ := cell_dirs(s, r, c)
				cell = dir_tile(connected)
			}
		}
	}

	s: Solver
	defer delete(s.log)
	s.grid = grid
	for row in grid do for cell in row do if cell != .Obstruction do s.open_cells += 1

	s.other_end = make([][][2]int, len(grid))
	defer delete(s.other_end)
	for &row in s.other_end do row = make([][2]int, len(grid[0]))
	defer for row in s.other_end do delete(row)
	for row, r in s.other_end {
		for &cell, c in row {
			cell = {r, c}
		}
	}

	s.h = make([][]Edge, len(grid))
	defer delete(s.h)
	for &row in s.h do row = make([]Edge, len(grid[0]) - 1)
	defer for row in s.h do delete(row)
	s.v = make([][]Edge, len(grid) - 1)
	defer delete(s.v)
	for &row in s.v do row = make([]Edge, len(grid[0]))
	defer for row in s.v do delete(row)

	for row, r in grid {
		for cell, c in row {
			if cell == .Obstruction {
				for d in Dir {
					ref := edge_ref(&s, r, c, d) or_continue
					ok := set_edge(&s, ref, .Disconnected)
					assert(ok)
				}
			} else if cell != .Damaged {
				dirs := tile_dirs[cell]
				for d in Dir {
					ref := edge_ref(&s, r, c, d) or_continue
					ok := set_edge(&s, ref, .Connected if d in dirs else .Disconnected)
					assert(ok)
				}
			}
		}
	}

	assert(solve(&s), "should find a solution")
	update_grid(&s)

	// for row in grid {
	// 	for cell in row {
	// 		fmt.printf("%c", u8(cell))
	// 	}
	// 	fmt.println()
	// }

	fmt.println(day_9_time(s.grid))
}

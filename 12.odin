package main

import "core:container/priority_queue"
import "core:container/queue"
import "core:fmt"
import "core:strings"

input_12 := #load("input/12.input", string)

SENTINEL :: max(int) / 8

day_12_1 :: proc() {
	ROOMS :: 36
	W :: 19
	LAYERS :: 10

	is_valid :: proc(pos: [2]int) -> bool {
		return 0 <= pos.x && pos.x < W && 0 <= pos.y && pos.y < W
	}

	Dir :: enum u8 {
		N,
		E,
		S,
		W,
	}
	STEP := [Dir][2]int {
		.N = {-1, 0},
		.E = {0, 1},
		.S = {1, 0},
		.W = {0, -1},
	}
	opposite :: proc(d: Dir) -> Dir {
		return Dir((u8(d) + 2) % 4)
	}
	ENTRANCES :: [Dir][2]int {
		.N = {0, W / 2},
		.W = {W / 2, 0},
		.S = {W - 1, W / 2},
		.E = {W / 2, W - 1},
	}
	OFFSETS :: [][2]int{{1, 0}, {0, 1}, {-1, 0}, {0, -1}}

	start_room: u8
	// room names replaced with index into recursives/mundanes
	recursives: [ROOMS][W][W]u8
	// `#` and `.`
	mundanes: [ROOMS][W][W]u8

	{
		room_names: [max(u8)]u8
		i: u8 = 0
		trimmed := strings.trim_space(input_12)
		for raw in strings.split_iterator(&trimmed, "\n\n\n") {
			// `Room "m":`
			name := raw[6]
			room_names[name] = i
			if name == 'T' do start_room = i
			defer i += 1
			trimmed := raw[11:]
			for row in 0 ..< W {
				copy(recursives[i][row][:], trimmed[row * (W + 1):][:W])
			}
			trimmed = trimmed[W * (W + 1) + 1:]
			for row in 0 ..< W {
				copy(mundanes[i][row][:], trimmed[row * (W + 1):][:W])
			}
		}
		for &room in recursives {
			for &row in room {
				for &cell in row {
					cell = room_names[cell]
				}
			}
		}
	}

	// for &room in recursives {
	// 	for &row in room {
	// 		fmt.println(row)
	// 	}
	// 	fmt.println()
	// }
	// for &room in mundanes {
	// 	for &row in room {
	// 		fmt.println(transmute(string)row[:])
	// 	}
	// 	fmt.println()
	// }

	dp: [LAYERS][ROOMS][Dir][Dir]int

	{
		q: queue.Queue([2]int)
		defer queue.destroy(&q)
		for room, room_i in mundanes {
			for entrance, entrance_dir in ENTRANCES {
				distance: [W][W]int
				queue.clear(&q)
				queue.enqueue(&q, entrance)
				for queue.len(q) > 0 {
					curr := queue.dequeue(&q)
					for offset in OFFSETS {
						next := curr + offset
						if !is_valid(next) || room[next.x][next.y] == '#' || distance[next.x][next.y] != 0 || next == entrance do continue
						distance[next.x][next.y] = distance[curr.x][curr.y] + 1
						queue.enqueue(&q, next)
					}
				}
				for exit, exit_dir in ENTRANCES {
					d := distance[exit.x][exit.y]
					dp[0][room_i][entrance_dir][exit_dir] = SENTINEL if d == 0 else d
				}
			}
		}
	}

	Pos :: struct {
		using pos: [2]int,
		dir:       Dir,
		dist:      int,
	}
	pq: priority_queue.Priority_Queue(Pos)
	priority_queue.init(
		&pq,
		proc(a, b: Pos) -> bool {return a.dist < b.dist},
		priority_queue.default_swap_proc(Pos),
	)
	defer priority_queue.destroy(&pq)

	for layer in 1 ..< LAYERS {
		for room, room_i in recursives {
			for entrance, entrance_dir in ENTRANCES {
				distance: [W][W][Dir]int = ---
				for &row in distance do for &cell in row do for &dir in cell do dir = SENTINEL
				priority_queue.clear(&pq)
				priority_queue.push(&pq, {entrance, entrance_dir, 0})
				for priority_queue.len(pq) > 0 {
					curr := priority_queue.pop(&pq)
					if distance[curr.x][curr.y][curr.dir] <= curr.dist do continue
					distance[curr.x][curr.y][curr.dir] = curr.dist
					for next_dir in Dir {
						if next_dir == curr.dir do continue
						next_dist := dp[layer - 1][room[curr.x][curr.y]][curr.dir][next_dir]
						priority_queue.push(&pq, {curr.pos, next_dir, curr.dist + next_dist})
					}
					next_pos := curr.pos + STEP[curr.dir]
					if !is_valid(next_pos) do continue
					next_dir := opposite(curr.dir)
					priority_queue.push(&pq, {next_pos, next_dir, curr.dist + 1})
				}

				for exit, exit_dir in ENTRANCES {
					d := distance[exit.x][exit.y][exit_dir]
					dp[layer][room_i][entrance_dir][exit_dir] = SENTINEL if d == 0 else d
				}
			}
		}
	}

	fmt.println(dp[LAYERS - 1][start_room][.W][.E])
}

day_12_2 :: proc() {
	panic("day 12 part 2 doesn't exist!")
}

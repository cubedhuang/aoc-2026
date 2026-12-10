package main

import "core:container/queue"
import "core:fmt"
import "core:strings"

input_10 := #load("input/10.test", string)

day_10_1 :: proc() {
	product := 1
	for region in strings.split_iterator(&input_10, "\n\n") {
		steps := day_10_1_region(region)
		product *= steps
	}
	fmt.println(product)
}

day_10_1_region :: proc(region: string) -> (steps: int) {
	region := region
	lines := strings.split_lines(region)
	defer delete(lines)
	grid := transmute([][]u8)lines

	visited: map[[2]int]struct{}
	defer delete(visited)

	Point :: struct {
		pos:  [2]int,
		dist: int,
	}
	q: queue.Queue(Point)
	defer queue.destroy(&q)

	for start_row, start_r in grid do for start_cell, start_c in start_row {
		if start_cell != '@' do continue

		defer clear(&visited)
		defer queue.clear(&q)

		queue.enqueue(&q, {{start_r, start_c}, 0})
		for queue.len(q) > 0 {
			point := queue.dequeue(&q)
			if point.pos in visited do continue
			visited[point.pos] = {}

			if grid[point.pos.x][point.pos.y] == 'S' {
				steps += point.dist
				break
			}

			OFFSETS :: [][2]int{{1, 0}, {0, 1}, {-1, 0}, {0, -1}}
			for offset in OFFSETS {
				next := point.pos + offset
				if grid[next.x][next.y] != '#' {
					queue.enqueue(&q, {next, point.dist + 1})
				}
			}
		}
	}

	return
}

day_10_2 :: proc() {
	product := 1
	for region in strings.split_iterator(&input_10, "\n\n") {
		steps := day_10_2_region(region)
		product *= steps
		fmt.println("running product", product)
	}
	fmt.println(product)
}

day_10_2_region :: proc(region: string) -> (steps: int) {
	// odin can't use slices as map keys (reasonable) but there are only so many robots
	MAX_ROBOTS :: 12

	region := region
	lines := strings.split_lines(region)
	defer delete(lines)
	grid := transmute([][]u8)lines

	robot_count := 0
	start_positions: [MAX_ROBOTS][2]int
	for row, r in grid do for cell, c in row {
		if cell == '@' {
			start_positions[robot_count] = {r, c}
			robot_count += 1
		}
	}

	visited: map[[MAX_ROBOTS][2]int]struct{}
	defer delete(visited)

	State :: struct {
		// each robot's position
		positions: [MAX_ROBOTS][2]int,
		steps:     int,
	}
	q: queue.Queue(State)
	defer queue.destroy(&q)

	queue.enqueue(&q, {start_positions, 0})
	for queue.len(q) > 0 {
		state := queue.dequeue(&q)
		if state.positions in visited do continue
		visited[state.positions] = {}

		done := true
		for i in 0 ..< robot_count {
			pos := state.positions[i]
			if grid[pos.x][pos.y] != 'S' {
				done = false
				break
			}
		}
		if done do return state.steps

		OFFSETS :: [][2]int{{1, 0}, {0, 1}, {-1, 0}, {0, -1}}
		for offset in OFFSETS {
			next := state.positions
			for i in 0 ..< robot_count {
				attempt := next[i] + offset
				if grid[attempt.x][attempt.y] != '#' {
					next[i] = attempt
				}
			}
			if next != state.positions {
				queue.enqueue(&q, {next, state.steps + 1})
			}
		}
	}

	return
}

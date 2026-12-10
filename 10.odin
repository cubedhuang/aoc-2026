package main

import "core:container/priority_queue"
import "core:container/queue"
import "core:fmt"
import "core:strings"

input_10 := #load("input/10.input", string)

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

	calculate_distances :: proc(grid: [][]u8) -> (distances: [][]int) {
		distances = make([][]int, len(grid))
		for &row in distances do row = make([]int, len(grid[0]))

		visited: map[[2]int]struct{}
		defer delete(visited)

		Point :: struct {
			pos:  [2]int,
			dist: int,
		}
		q: queue.Queue(Point)
		defer queue.destroy(&q)

		for start_row, start_r in grid do for start_cell, start_c in start_row {
			if start_cell != 'S' do continue

			defer clear(&visited)
			defer queue.clear(&q)

			queue.enqueue(&q, {{start_r, start_c}, 0})
			for queue.len(q) > 0 {
				point := queue.dequeue(&q)
				if point.pos in visited do continue
				visited[point.pos] = {}
				distances[point.pos.x][point.pos.y] = point.dist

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
	distances := calculate_distances(grid)
	defer delete(distances)
	defer for row in distances do delete(row)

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
	pq: priority_queue.Priority_Queue(State)
	context.user_ptr = &distances
	priority_queue.init(
		&pq,
		proc(a, b: State) -> bool {
			distances := cast(^[][]int)context.user_ptr
			a_max_dist := 0
			for pos in a.positions {
				a_max_dist = max(a_max_dist, distances[pos.x][pos.y])
			}
			b_max_dist := 0
			for pos in b.positions {
				b_max_dist = max(b_max_dist, distances[pos.x][pos.y])
			}
			// fmt.println("max dists", a_max_dist, b_max_dist)
			return a.steps + a_max_dist < b.steps + b_max_dist
		},
		priority_queue.default_swap_proc(State),
	)
	defer priority_queue.destroy(&pq)

	priority_queue.push(&pq, {start_positions, 0})
	for priority_queue.len(pq) > 0 {
		state := priority_queue.pop(&pq)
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
				priority_queue.push(&pq, {next, state.steps + 1})
			}
		}
	}

	return
}

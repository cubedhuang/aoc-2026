
package main
import "core:fmt"
import "core:math"
import "core:slice"
import "core:strconv"
import "core:strings"

input_6 := #load("input/6.input", string)

day_6_edges :: proc() -> (edges: map[int][dynamic; 4]int, start_corner: int) {
	defer free_all(context.temp_allocator)

	for line in strings.split_lines_iterator(&input_6) {
		parts := strings.split(line, "-", context.temp_allocator)
		a, _ := strconv.parse_int(parts[0])
		bs := strings.split(parts[1], ",", context.temp_allocator)
		for b in bs {
			b, _ := strconv.parse_int(b)
			if a not_in edges do edges[a] = {}
			if b not_in edges do edges[b] = {}
			append(&edges[a], b)
			append(&edges[b], a)
		}
	}

	for k, v in edges {
		if len(v) == 2 {
			start_corner = k
			break
		}
	}

	return
}

day_6_1 :: proc() {
	edges, start_corner := day_6_edges()
	defer delete(edges)

	diag_a, adjacent := day_6_1_bfs(edges, start_corner)
	defer delete(diag_a)
	diag_b, _ := day_6_1_bfs(edges, adjacent)
	defer delete(diag_b)

	middle: int
	outer: for x in diag_a {
		for y in diag_b {
			if x == y {
				middle = x
				break outer
			}
		}
	}

	fmt.println(middle)
}

// strategy: BFS from one corner and then an adjacent corner and get the intersection
day_6_1_bfs :: proc(edges: map[int][dynamic; 4]int, start: int) -> (diag: []int, corner: int) {
	corner = -1

	seen: map[int]struct{}
	seen[start] = {}
	defer delete(seen)

	out: [dynamic]int
	append(&out, start)

	next: [dynamic]int
	defer delete(next)

	for {
		for node in out {
			es := edges[node]
			for e in es {
				if e in seen do continue
				seen[e] = {}
				if len(edges[e]) == 2 do corner = e
				append(&next, e)
			}
		}
		out, next = next, out
		if corner != -1 do break
		clear(&next)
	}

	return out[:], corner
}

day_6_2 :: proc() {
	edges, start_corner := day_6_edges()
	defer delete(edges)

	n := int(math.sqrt(f64(len(edges))))

	dists_a, adjacent := day_6_2_bfs(edges, start_corner)
	defer delete(dists_a)
	dists_b, _ := day_6_2_bfs(edges, adjacent)
	defer delete(dists_b)

	// dist_a = r + c
	// dist_b = r + (N - 1 - c)
	// r = (a + b - N + 1) / 2
	// c = (a - b + N - 1) / 2
	coords: map[int][2]int
	defer delete(coords)

	for node, a in dists_a {
		b := dists_b[node]
		coords[node] = {(a + b - n + 1) / 2, (a - b + n - 1) / 2}
	}

	t_1 :: [2]int{47, 30}
	t_2 :: [2]int{29, 59}
	t_3 :: [2]int{56, 35}
	orientations :: []matrix[2, 2]int {
		{1, 0, 0, 1},
		{1, 0, 0, -1},
		{-1, 0, 0, 1},
		{-1, 0, 0, -1},
		{0, 1, 1, 0},
		{0, 1, -1, 0},
		{0, -1, 1, 0},
		{0, -1, -1, 0},
	}

	for m in orientations {
		// t_1 = m * coords[1] + d
		d := t_1 - m * coords[1]
		new_2 := m * coords[2] + d
		new_3 := m * coords[3] + d
		if new_2 == t_2 && new_3 == t_3 {
			new_2026 := m * coords[2026] + d
			fmt.println(new_2026.x, ",", new_2026.y, sep = "")
		}
	}
}

day_6_2_bfs :: proc(
	edges: map[int][dynamic; 4]int,
	start: int,
) -> (
	dists: map[int]int,
	adjacent: int,
) {
	adjacent = -1

	dists[start] = 0

	current: [dynamic]int
	append(&current, start)
	defer delete(current)

	next: [dynamic]int
	defer delete(next)

	dist := 1
	for {
		for node in current {
			es := edges[node]
			for e in es {
				if e in dists do continue
				dists[e] = dist
				if len(edges[e]) == 2 {
					if adjacent == -1 do adjacent = e
				}
				append(&next, e)
			}
		}
		current, next = next, current
		clear(&next)
		if len(current) == 0 do break
		dist += 1
	}

	return
}

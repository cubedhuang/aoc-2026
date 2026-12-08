package main

import "core:container/queue"
import "core:fmt"
import "core:math"
import "core:strconv"
import "core:strings"

input_7 := #load("input/7.input", string)

Location :: union {
	Place,
	Offset,
	Between,
}
Place :: struct {
	name:     string,
	location: [2]int,
}
Offset :: struct {
	name:   string,
	from:   string,
	offset: [2]int,
}
Between :: struct {
	name: string,
	a, b: string,
}

day_7_parse :: proc() -> (instructions: [dynamic]Location) {
	pair :: proc(s: string) -> [2]int {
		xy := strings.split(s, ",", context.temp_allocator)
		x, ok_a, y, ok_b := strconv.parse_int(xy[0]), strconv.parse_int(xy[1])
		assert(ok_a && ok_b)
		return {x, y}
	}
	defer free_all(context.temp_allocator)

	for line in strings.split_lines_iterator(&input_7) {
		parts := strings.split(line, " ", context.temp_allocator)
		name := parts[0]

		switch parts[2] {
		case "at":
			// A is at 123,456
			append(&instructions, Place{name = name, location = pair(parts[3])})
		case "between":
			// A is between B and C
			append(&instructions, Between{name = name, a = parts[3], b = parts[5]})
		case:
			// G is +0,-0 from H
			append(&instructions, Offset{name = name, from = parts[4], offset = pair(parts[2])})
		}
	}
	return
}

day_7_1 :: proc() {
	instructions_list := day_7_parse()
	defer delete(instructions_list)

	instructions: map[string]Location
	defer delete(instructions)
	for i in instructions_list {
		name: string
		switch i in i {
		case Place:
			name = i.name
		case Offset:
			name = i.name
		case Between:
			name = i.name
		}
		instructions[name] = i
	}

	coords: map[string][2]int
	defer delete(coords)

	q: queue.Queue(string)
	defer queue.destroy(&q)

	// if B requires A then "A" -> {"B"}
	out_edges: map[string][dynamic]string
	defer delete(out_edges)
	defer for k in out_edges do delete(out_edges[k])
	degrees: map[string]int
	defer delete(degrees)

	for name, i in instructions {
		switch i in i {
		case Place:
			coords[name] = i.location
			queue.enqueue(&q, name)
		case Offset:
			_, v, _, _ := map_entry(&out_edges, i.from)
			append(v, name)
			degrees[name] = 1
		case Between:
			_, va, _, _ := map_entry(&out_edges, i.a)
			append(va, name)
			_, vb, _, _ := map_entry(&out_edges, i.b)
			append(vb, name)
			degrees[name] = 2
		}
	}

	for queue.len(q) > 0 {
		node := queue.dequeue(&q)
		for next in out_edges[node] {
			degrees[next] -= 1
			if degrees[next] != 0 do continue
			queue.enqueue(&q, next)
			switch i in instructions[next] {
			case Place:
				panic("Place should not have outedge pointing to it")
			case Offset:
				coords[next] = coords[i.from] + i.offset
			case Between:
				coords[next] = (coords[i.a] + coords[i.b]) / 2
			}
		}
	}

	shovel := coords["SHOVEL"]
	fmt.println(shovel.x, ",", shovel.y, sep = "")
}

day_7_2 :: proc() {
	instructions := day_7_parse()
	defer delete(instructions)

	coords: map[string][2]int
	defer delete(coords)

	q: queue.Queue(string)
	defer queue.destroy(&q)

	for i in instructions {
		if i, ok := i.(Place); ok {
			queue.enqueue(&q, i.name)
			coords[i.name] = i.location
		}
	}

	// location -> any constraints that mention it
	mentioned_constraints: map[string][dynamic]int
	defer delete(mentioned_constraints)
	defer for _, v in mentioned_constraints do delete(v)

	for inst, i in instructions {
		switch inst in inst {
		case Place:
		// nothing
		case Offset:
			_, vn, _, _ := map_entry(&mentioned_constraints, inst.name)
			append(vn, i)
			_, vf, _, _ := map_entry(&mentioned_constraints, inst.from)
			append(vf, i)
		case Between:
			_, vn, _, _ := map_entry(&mentioned_constraints, inst.name)
			append(vn, i)
			_, va, _, _ := map_entry(&mentioned_constraints, inst.a)
			append(va, i)
			_, vb, _, _ := map_entry(&mentioned_constraints, inst.b)
			append(vb, i)
		}
	}

	for queue.len(q) > 0 {
		node := queue.dequeue(&q)
		if node not_in mentioned_constraints do continue
		for i in mentioned_constraints[node] {
			constraint := instructions[i]
			switch l in constraint {
			case Place:
				panic("should not mention Place")
			case Offset:
				if l.from == node && l.name not_in coords {
					// A is offset from B; A = B + offset
					coords[l.name] = coords[l.from] + l.offset
					queue.enqueue(&q, l.name)
				} else if l.name == node && l.from not_in coords {
					// A is offset from B; A = B + offset -> B = A - offset
					coords[l.from] = coords[l.name] - l.offset
					queue.enqueue(&q, l.from)
				}
			case Between:
				if l.name in coords && l.a in coords && l.b not_in coords {
					// X is between A and B; X = (A + B) / 2
					// 2X = A + B; B = 2X - A
					coords[l.b] = 2 * coords[l.name] - coords[l.a]
					queue.enqueue(&q, l.b)
				} else if l.name in coords && l.b in coords && l.a not_in coords {
					// A = 2X - B
					coords[l.a] = 2 * coords[l.name] - coords[l.b]
					queue.enqueue(&q, l.a)
				} else if l.a in coords && l.b in coords && l.name not_in coords {
					coords[l.name] = (coords[l.a] + coords[l.b]) / 2
					queue.enqueue(&q, l.name)
				}
			}
		}
	}

	// i thought this constraint solver would be better but it still isn't enough to get X so i needed to do the gaussian elimination anyways

	unknowns: map[string]int
	defer delete(unknowns)
	for inst in instructions {
		switch inst in inst {
		case Place:
		// nothing
		case Offset:
			if inst.name not_in coords && inst.name not_in unknowns do unknowns[inst.name] = len(unknowns)
			if inst.from not_in coords && inst.from not_in unknowns do unknowns[inst.from] = len(unknowns)
		case Between:
			if inst.name not_in coords && inst.name not_in unknowns do unknowns[inst.name] = len(unknowns)
			if inst.a not_in coords && inst.a not_in unknowns do unknowns[inst.a] = len(unknowns)
			if inst.b not_in coords && inst.b not_in unknowns do unknowns[inst.b] = len(unknowns)
		}
	}

	// each entry is a VECTOR not just an int
	m: [dynamic][][2]int
	c := len(unknowns) + 1
	defer delete(m)
	defer for r in m do delete(r)
	for inst in instructions {
		switch inst in inst {
		case Place: // nothing
		case Offset:
			if inst.name in unknowns && inst.from in unknowns {
				// A = B + offset
				// A - B = offset
				row := make([][2]int, c)
				row[unknowns[inst.name]] = 1
				row[unknowns[inst.from]] = -1
				row[c - 1] = inst.offset
				append(&m, row)
			}
		case Between:
			if inst.name in unknowns && inst.a in unknowns && inst.b in unknowns {
				// X = (A + B) / 2; 2X - A - B = 0
				row := make([][2]int, c)
				row[unknowns[inst.name]] = 2
				row[unknowns[inst.a]] = -1
				row[unknowns[inst.b]] = -1
				append(&m, row)
			} else if inst.a in unknowns && inst.b in unknowns {
				// X = (A + B) / 2; A + B = 2X
				row := make([][2]int, c)
				row[unknowns[inst.a]] = 1
				row[unknowns[inst.b]] = 1
				row[c - 1] = 2 * coords[inst.name]
				append(&m, row)
			} else if inst.name in unknowns && inst.b in unknowns {
				// A + B = 2X; 2X - B = A
				row := make([][2]int, c)
				row[unknowns[inst.name]] = 2
				row[unknowns[inst.b]] = -1
				row[c - 1] = coords[inst.a]
				append(&m, row)
			} else if inst.name in unknowns && inst.a in unknowns {
				// A + B = 2X; 2X - A = B
				row := make([][2]int, c)
				row[unknowns[inst.name]] = 2
				row[unknowns[inst.a]] = -1
				row[c - 1] = coords[inst.b]
				append(&m, row)
			}
		}
	}

	r := 0
	for col in 0 ..< c - 1 {
		p := -1
		for t in r ..< len(m) {
			if m[t][col] != 0 {
				p = t
				break
			}
		}
		if p == -1 {
			// fmt.println("col", col, "is FREE")
			continue
		}
		if p != r do m[r], m[p] = m[p], m[r]

		for i in 0 ..< len(m) {
			if i == r || m[i][col] == 0 do continue
			a, b := m[r][col].x, m[i][col].y
			gcd := -1
			for &v, ci in m[i] {
				v = a * m[i][ci] - b * m[r][ci]
				if v != 0 && gcd == -1 {
					gcd = math.gcd(v.x, v.y)
				} else if v != 0 {
					gcd = math.gcd(gcd, v.x)
					gcd = math.gcd(gcd, v.y)
				}
			}
			if gcd != 1 && gcd != -1 {
				for &v in m[i] {
					v /= gcd
				}
			}
		}
		r += 1
	}

	for row in m {
		if row[unknowns["X"]] != 0 {
			x := row[c - 1] / row[unknowns["X"]]
			fmt.println(x.x, x.y, sep = ",")
		}
	}
}

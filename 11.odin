package main

import "core:fmt"
import "core:math"
import "core:slice"
import "core:strconv"
import "core:strings"

input_11 := #load("input/11.input", string)

day_11_1 :: proc() {
	free_all(context.temp_allocator)

	acc := 2026
	for line in strings.split_lines_iterator(&input_11) {
		parts := strings.split(line, " ", context.temp_allocator)
		// acc = acc + 48 if acc < 460
		// acc = 1538 - acc
		if len(parts) > 5 {
			op := parts[7]
			target, ok := strconv.parse_int(parts[8])
			assert(ok, "target ok")
			switch op {
			case "<":
				if !(acc < target) do continue
			case ">":
				if !(acc > target) do continue
			}
		}
		switch parts[3] {
		case "+":
			val, ok := strconv.parse_int(parts[4])
			assert(ok, "+ val ok")
			acc += val
		case "-":
			val, ok := strconv.parse_int(parts[2])
			assert(ok, "- val ok")
			acc = val - acc
		}
	}
	fmt.println(acc)
}

day_11_2 :: proc() {
	free_all(context.temp_allocator)

	Interval :: struct {
		start, end, count: int,
	}
	// sorted
	intervals: [dynamic]Interval
	defer delete(intervals)
	// intervals are INclusive
	append(&intervals, {-1e17, 1e17, 1})

	Event :: struct {
		at:     int,
		change: int,
	}
	events: [dynamic]Event
	defer delete(events)

	perform_op :: proc(parts: []string, start, end: int) -> (int, int) {
		switch parts[3] {
		case "+":
			val, ok := strconv.parse_int(parts[4])
			assert(ok, "+ val ok")
			return start + val, end + val
		case "-":
			val, ok := strconv.parse_int(parts[2])
			assert(ok, "- val ok")
			return val - end, val - start
		}
		panic("invalid parts")
	}

	for line in strings.split_lines_iterator(&input_11) {
		parts := strings.split(line, " ", context.temp_allocator)
		if len(parts) <= 5 {
			switch parts[3] {
			case "+":
				val, ok := strconv.parse_int(parts[4])
				assert(ok, "+ val ok")
				for &interval in intervals {
					interval.start += val
					interval.end += val
				}
			case "-":
				val, ok := strconv.parse_int(parts[2])
				assert(ok, "- val ok")
				for &interval in intervals {
					interval = {val - interval.end, val - interval.start, interval.count}
				}
				slice.reverse(intervals[:])
			}
			continue
		}

		lt :: proc(x, y: int) -> bool {return x < y}
		gt :: proc(x, y: int) -> bool {return x > y}
		op := lt if parts[7] == "<" else gt
		target, ok := strconv.parse_int(parts[8])
		assert(ok, "target ok")

		defer clear(&events)
		for interval in intervals {
			if !op(interval.start, target) && !op(interval.end, target) {
				append(&events, {interval.start, interval.count})
				append(&events, {interval.end + 1, -interval.count})
				continue
			}
			if op(interval.start, target) && op(interval.end, target) {
				a, b := perform_op(parts, interval.start, interval.end)
				append(&events, {a, interval.count})
				append(&events, {b + 1, -interval.count})
				continue
			}
			if parts[7] == "<" {
				a, b := perform_op(parts, interval.start, target - 1)
				append(&events, {a, interval.count})
				append(&events, {b + 1, -interval.count})
				append(&events, {target, interval.count})
				append(&events, {interval.end + 1, -interval.count})
			} else {
				a, b := perform_op(parts, target + 1, interval.end)
				append(&events, {a, interval.count})
				append(&events, {b + 1, -interval.count})
				append(&events, {interval.start, interval.count})
				append(&events, {target + 1, -interval.count})
			}
		}

		slice.sort_by(events[:], proc(a, b: Event) -> bool {return a.at < b.at})

		clear(&intervals)
		n := 0
		for i := 0; i < len(events); i += 1 {
			prev_at: Maybe(int) = nil if i == 0 else events[i - 1].at
			change := events[i].change
			for i < len(events) - 1 && events[i].at == events[i + 1].at {
				i += 1
				change += events[i].change
			}
			if n != 0 {
				append(&intervals, {prev_at.?, events[i].at - 1, n})
			}
			n += change
		}
		assert(n == 0)
	}

	for interval in intervals {
		if interval.start <= 2026 && 2026 <= interval.end {
			fmt.println(interval.count)
		}
	}
}

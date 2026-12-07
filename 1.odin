package main

import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"

input_1 := #load("input/1.input", string)

day_1 :: proc(cmp: proc(a, b: slice.Map_Entry(string, int)) -> bool) {
	counts: map[string]int
	defer delete(counts)
	for line in strings.split_lines_iterator(&input_1) {
		counts[line] += 1
	}
	entries, ok := slice.map_entries(counts)
	assert(ok == nil)
	defer delete(entries)
	slice.sort_by(entries, cmp)

	product := 1
	for entry in entries[:3] {
		value, ok := strconv.parse_int(entry.key)
		assert(ok)
		product *= value
	}
	fmt.println(product)
}

day_1_1 :: proc() {
	day_1(proc(a, b: slice.Map_Entry(string, int)) -> bool {
		return a.value > b.value
	})
}

day_1_2 :: proc() {
	day_1(proc(a, b: slice.Map_Entry(string, int)) -> bool {
		return a.value < b.value
	})
}

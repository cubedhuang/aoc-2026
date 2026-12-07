package main

import "core:fmt"
import "core:slice"
import "core:strings"

input_4 := #load("input/4.input", string)

day_4_1_solve :: proc(seq: string) -> int {
	seq := transmute([]u8)seq
	outer: for l in 1 ..= len(seq) {
		insts := make([]Maybe(Inst), l)
		defer delete(insts)
		for s, i in seq {
			if s == '?' do continue
			s, ok := to_inst(s)
			assert(ok)
			i := i % l
			if insts[i] == nil {
				insts[i] = s
			} else if insts[i] != s {
				continue outer
			}
		}
		return l
	}
	unreachable()
}

day_4_1 :: proc(input_4 := input_4) {
	input_4 := input_4
	total := 0
	for line in strings.split_lines_iterator(&input_4) {
		total += day_4_1_solve(line)
	}
	fmt.println(total)
}

day_4_2 :: proc() {
	joined := slice.filter(transmute([]u8)input_4, proc(c: u8) -> bool {
		return c != '\n'
	})
	defer delete(joined)
	day_4_1(string(joined))
}

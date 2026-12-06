package main

import "core:fmt"
import "core:slice"

input_2 := #load("input/2.input")

Inst :: enum u8 {
	r,
	o,
	y,
	g,
	b,
	v,
}

to_inst :: proc(i: u8) -> (Inst, bool) {
	switch i {
	case 'r':
		return .r, true
	case 'o':
		return .o, true
	case 'y':
		return .y, true
	case 'g':
		return .g, true
	case 'b':
		return .b, true
	case 'v':
		return .v, true
	case:
		return nil, false
	}
}

day_2_1 :: proc(input_2 := input_2) {
	distance := 0
	for inst_s in input_2 {
		inst, ok := to_inst(inst_s)
		if !ok do continue
		offset := int(inst)
		curr_offset := distance % 6
		if offset > curr_offset {
			distance += offset - curr_offset
		} else {
			distance += 6 + offset - curr_offset
		}
	}
	fmt.println(distance)
}

day_2_2 :: proc() {
	input_2 := slice.clone(input_2)
	defer delete(input_2)
	slice.sort_by(input_2, proc(a, b: u8) -> bool {
		if a == '\n' do return false
		if b == '\n' do return true
		a, _, b, _ := to_inst(a), to_inst(b)
		return (6 - int(a)) % 6 < (6 - int(b)) % 6
	})
	day_2_1(input_2)
}

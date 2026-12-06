package main

import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"

input_2 := #load("input/2.input", string)

day_2_1 :: proc() {
	for inst in input_2 {}
}

day_1_2 :: proc() {
	day_1(proc(a, b: slice.Map_Entry(string, int)) -> bool {
		return a.value < b.value
	})
}

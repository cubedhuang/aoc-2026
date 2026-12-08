package main

import "core:debug/trace"

DAY :: #config(DAY, 0)
PART :: #config(PART, 0)

main :: proc() {
	when ODIN_DEBUG {
		track: trace.Tracking_Allocator
		trace.tracking_allocator_init(&track, context.allocator)
		context.allocator = trace.tracking_allocator(&track)

		defer trace.tracking_allocator_destroy(&track)
		defer trace.tracking_allocator_print_results(&track)
	}

	when DAY < 1 || DAY > 12 {
		#panic("invalid DAY; provide -define:DAY=1 through -define:DAY=12")
	} else when PART != 1 && PART != 2 {
		#panic("invalid PART; provide -define:PART=1 or -define:PART=2")
	} else when DAY == 1 {
		when PART == 1 {day_1_1()} else {day_1_2()}
	} else when DAY == 2 {
		when PART == 1 {day_2_1()} else {day_2_2()}
	} else when DAY == 3 {
		when PART == 1 {day_3_1()} else {day_3_2()}
	} else when DAY == 4 {
		when PART == 1 {day_4_1()} else {day_4_2()}
	} else when DAY == 5 {
		when PART == 1 {day_5_1()} else {day_5_2()}
	} else when DAY == 6 {
		when PART == 1 {day_6_1()} else {day_6_2()}
	} else when DAY == 7 {
		when PART == 1 {day_7_1()} else {day_7_2()}
	} else when DAY == 8 {
		when PART == 1 {day_8_1()} else {day_8_2()}
	} else when DAY == 9 {
		when PART == 1 {day_9_1()} else {day_9_2()}
	} else when DAY == 10 {
		when PART == 1 {day_10_1()} else {day_10_2()}
	} else when DAY == 11 {
		when PART == 1 {day_11_1()} else {day_11_2()}
	} else when DAY == 12 {
		when PART == 1 {day_12_1()} else {day_12_2()}
	}
}

package main

import "core:fmt"
import "core:math"
import "core:slice"
import "core:strings"

input_8_seed := "gncqthjs"
input_8_start := 1391
input_8_len := 16

day_8_1 :: proc() {
	defer free_all(context.temp_allocator)

	b: strings.Builder
	defer strings.builder_destroy(&b)
	strings.write_string(&b, input_8_seed)

	for n := 1; strings.builder_len(b) < input_8_start + input_8_len; n += 1 {
		part := strings.reverse(strings.to_string(b)[n - 1:][:n], context.temp_allocator)
		strings.write_string(&b, part)
	}

	fmt.println(strings.to_string(b)[input_8_start - 1:][:input_8_len])
}

day_8_2 :: proc() {
	start := input_8_start + 100000000000000
	l := len(input_8_seed)

	for i in start ..< start + input_8_len {
		i := i
		for i > l {
			// len + step(step+1)/2 >= i
			// 2l + s^2 + s >= 2i
			// s^2 + s >= 2i - 2l
			// s^2 + s + 1/4 >= 2i - 2l + 1/4
			// s + 1/2 >= sqrt(2i - 2l + 1/4)
			// s >= sqrt(2i - 2l + 1/4) - 1/2
			step := int(math.sqrt(2 * f64(i) - 2 * f64(l) + 0.25) - 0.5)
			for l + step * (step + 1) / 2 < i do step += 1
			k := i - (l + step * (step + 1) / 2 - step) - 1
			i = 2 * step - 1 - k
		}
		fmt.print(input_8_seed[i - 1:][:1])
	}
	fmt.println()
}

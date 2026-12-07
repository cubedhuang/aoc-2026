package main

import "core:fmt"
import "core:odin/tokenizer"
import "core:slice"
import "core:strconv"
import "core:strings"

input_5 := #load("input/5.input", string)

Button :: union {
	Append,
	Multiply,
	Divide,
	Replace,
	Oct,
	Bksp,
}
Append :: distinct int
Multiply :: distinct int
Divide :: distinct int
Replace :: distinct [2]string
Oct :: struct {}
Bksp :: struct {}

day_5_parse :: proc(input := input_5) -> []Button {
	t: tokenizer.Tokenizer
	tokenizer.init(&t, input, "")

	buttons: [dynamic]Button

	for {
		token := tokenizer.scan(&t)
		if token.kind != .Open_Bracket do break

		token = tokenizer.scan(&t)
		#partial switch token.kind {
		case .Integer:
			original_text := token.text
			value, ok := strconv.parse_int(token.text)
			assert(ok)
			token = tokenizer.scan(&t)
			if token.kind == .Arrow_Right {
				token = tokenizer.scan(&t)
				append(&buttons, Replace({original_text, token.text}))
				token = tokenizer.scan(&t)
			} else {
				append(&buttons, Append(value))
			}

		case .Mul:
			token = tokenizer.scan(&t)
			value, ok := strconv.parse_int(token.text)
			assert(ok)
			append(&buttons, Multiply(value))
			token = tokenizer.scan(&t)
		case .Quo:
			token = tokenizer.scan(&t)
			value, ok := strconv.parse_int(token.text)
			assert(ok)
			append(&buttons, Divide(value))
			token = tokenizer.scan(&t)

		case .Ident:
			switch token.text {
			case "oct":
				append(&buttons, Oct{})
			case "bksp":
				append(&buttons, Bksp{})
			case:
				panic("invalid token")
			}
			token = tokenizer.scan(&t)

		case:
			panic("invalid token")
		}
		assert(token.kind == .Close_Bracket)
	}

	return buttons[:]
}

day_5_apply :: proc(x: int, button: Button) -> int {
	switch b in button {
	case Append:
		return x * 10 + int(b)
	case Multiply:
		return x * int(b)
	case Divide:
		return x / int(b)
	case Replace:
		buf: [32]byte
		str := strconv.write_int(buf[:], i64(x), 10)
		new_str, was_alloc := strings.replace_all(str, b.x, b.y)
		defer if was_alloc do delete(new_str)
		out, ok := strconv.parse_int(new_str)
		assert(ok)
		return out
	case Oct:
		buf: [32]byte
		str := strconv.write_int(buf[:], i64(x), 8)
		out, ok := strconv.parse_int(str)
		assert(ok)
		return out
	case Bksp:
		return x / 10
	}
	unreachable()
}

day_5_1 :: proc() {
	buttons := day_5_parse()
	defer delete(buttons)

	numbers: map[int]struct{}
	numbers[0] = {}
	defer delete(numbers)

	current := slice.clone([]int{0})
	for _ in 0 ..< 3 {
		next: [dynamic]int
		for x in current {
			for b in buttons {
				y := day_5_apply(x, b)
				append(&next, y)
				numbers[y] = {}
			}
		}
		t := current
		current = next[:]
		delete(t)
	}
	delete(current)

	sum := 0
	for n in numbers {
		sum += n
	}
	fmt.println(sum)
}

day_5_2 :: proc() {
	buttons := day_5_parse()
	defer delete(buttons)

	numbers: map[int]struct{}
	numbers[0] = {}
	defer delete(numbers)

	for {
		current, ok := slice.map_keys(numbers)
		assert(ok == nil)
		defer delete(current)
		for x in current {
			for b in buttons {
				y := day_5_apply(x, b)
				if y > 9999 do continue
				numbers[y] = {}
			}
		}
		if len(current) == len(numbers) do break
	}

	sum := 0
	for n in numbers {
		sum += n
	}
	fmt.println(sum)
}

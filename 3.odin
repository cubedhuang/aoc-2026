package main

import "core:fmt"
import "core:slice"
import "core:strings"

input_3 := #load("input/3.input", string)

day_3_1 :: proc() {
	lines := strings.split_lines(input_3[:len(input_3) - 1])
	defer delete(lines)
	grid := transmute([][]u8)lines

	squares: int
	for delta in 1 ..< len(grid) {
		for i in 0 ..< len(grid) - delta {
			for j in 0 ..< len(grid) - delta {
				if grid[i][j] == '#' &&
				   grid[i + delta][j] == '#' &&
				   grid[i][j + delta] == '#' &&
				   grid[i + delta][j + delta] == '#' {
					squares += 1
				}
			}
		}
	}
	fmt.println(squares)
}

day_3_2 :: proc() {
	lines := strings.split_lines(input_3[:len(input_3) - 1])
	defer delete(lines)
	grid := transmute([][]u8)lines

	squares: int
	for dx in 1 ..< len(grid) {
		for dy in 0 ..< len(grid) - dx {
			for i in 0 ..< len(grid) - dx {
				check: for j in 0 ..< len(grid) - dx {
					points := [4][2]int {
						{i, j},
						{i + dx, j + dy},
						{i - dy, j + dx},
						{i + dx - dy, j + dx + dy},
					}
					for p in points {
						if p.x < 0 || p.x >= len(grid) do continue check
						if p.y < 0 || p.y >= len(grid) do continue check
						if grid[p.x][p.y] != '#' do continue check
					}
					squares += 1
				}
			}
		}
	}
	fmt.println(squares)
}

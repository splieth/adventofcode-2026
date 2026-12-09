package main

import "testing"

func TestCountSquaresExamples(t *testing.T) {
	tests := []struct {
		name string
		grid string
		want int
	}{
		{"one large", "#...#\n.....\n.....\n.....\n#...#", 1},
		{"one offset", ".#..#\n.....\n.....\n.#..#\n.....", 1},
		{"one small", ".....\n.....\n.##..\n.##..\n.....", 1},
		{"one among noise", "#.###\n.##.#\n##.##\n.#.#.\n.##.#", 1},
		{"two nested", "#..#\n.##.\n.##.\n#..#", 2},
		{"two overlapping", "#...#\n.....\n..#.#\n.....\n#.#.#", 2},
		{"two on 7x7", "#...#..\n.......\n..#...#\n.......\n#...#..\n.......\n..#...#", 2},
		{"two with noise", ".##..\n.##.#\n.....\n#.##.\n..##.", 2},
		{"four small one large", "#.#.#\n.....\n#.#.#\n.....\n#.#.#", 5},
		{"full 5x5", "#####\n#####\n#####\n#####\n#####", 30},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			// given
			grid := parse(tt.grid)

			// when
			got := countSquares(grid)

			// then
			if got != tt.want {
				t.Errorf("countSquares = %d, want %d", got, tt.want)
			}
		})
	}
}

func TestCountSquaresIgnoresRectangles(t *testing.T) {
	// given
	grid := parse("#..#\n....\n#..#")

	// when
	got := countSquares(grid)

	// then
	if got != 0 {
		t.Errorf("countSquares = %d, want 0", got)
	}
}

func TestCountRotatedSquaresExamples(t *testing.T) {
	tests := []struct {
		name string
		grid string
		want int
	}{
		{"one aligned", "#...#\n.....\n.....\n.....\n#...#", 1},
		{"one tilted", ".#...\n....#\n.....\n#....\n...#.", 1},
		{"one diamond", "..#..\n.....\n#...#\n.....\n..#..", 1},
		{"one tilted 7x7", "....#..\n.......\n#......\n.......\n......#\n.......\n..#....", 1},
		{"six aligned", "#..#..#\n.......\n.......\n#..#..#\n.......\n.......\n#..#..#", 6},
		{"six tilted", "..#....\n....#..\n.#....#\n...#...\n#....#.\n..#....\n....#..", 6},
		{"five among noise", "#.###\n.##.#\n##.##\n.#.#.\n.##.#", 5},
		{"full 7x7", "#######\n#######\n#######\n#######\n#######\n#######\n#######", 196},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			// given
			grid := parse(tt.grid)

			// when
			got := countRotatedSquares(grid)

			// then
			if got != tt.want {
				t.Errorf("countRotatedSquares = %d, want %d", got, tt.want)
			}
		})
	}
}

func TestCountRotatedSquaresIgnoresRhombus(t *testing.T) {
	// given
	grid := parse("..#..\n#...#\n..#..")

	// when
	got := countRotatedSquares(grid)

	// then
	if got != 0 {
		t.Errorf("countRotatedSquares = %d, want 0", got)
	}
}

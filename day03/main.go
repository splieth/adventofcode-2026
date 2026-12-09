package main

import (
	"fmt"
	"os"
	"strings"
)

func parse(input string) []string {
	var grid []string
	for _, line := range strings.Split(input, "\n") {
		if line = strings.TrimSpace(line); line != "" {
			grid = append(grid, line)
		}
	}
	return grid
}

func tree(grid []string, r, c int) bool {
	return r >= 0 && r < len(grid) && c >= 0 && c < len(grid[r]) && grid[r][c] == '#'
}

// Every pair of trees in a row is a possible top edge; the bottom edge sits one side length below.
func countSquares(grid []string) int {
	count := 0
	for r, row := range grid {
		for c1 := range len(row) {
			if row[c1] != '#' {
				continue
			}
			for c2 := c1 + 1; c2 < len(row); c2++ {
				if row[c2] != '#' {
					continue
				}
				side := c2 - c1
				if tree(grid, r+side, c1) && tree(grid, r+side, c2) {
					count++
				}
			}
		}
	}
	return count
}

// Each edge a->b, turned 90°, gives the other two corners. Every square has four such edges.
func countRotatedSquares(grid []string) int {
	type point struct{ r, c int }
	var trees []point
	for r, row := range grid {
		for c := range len(row) {
			if row[c] == '#' {
				trees = append(trees, point{r, c})
			}
		}
	}
	count := 0
	for _, a := range trees {
		for _, b := range trees {
			if a == b {
				continue
			}
			dr, dc := b.r-a.r, b.c-a.c
			if tree(grid, b.r+dc, b.c-dr) && tree(grid, a.r+dc, a.c-dr) {
				count++
			}
		}
	}
	return count / 4
}

func main() {
	path := "day03/input.txt"
	if len(os.Args) > 1 {
		path = os.Args[1]
	}
	input, err := os.ReadFile(path)
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	grid := parse(string(input))
	fmt.Println("Part 1:", countSquares(grid))
	fmt.Println("Part 2:", countRotatedSquares(grid))
}

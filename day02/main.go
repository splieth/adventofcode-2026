package main

import (
	"fmt"
	"os"
	"strings"
	"unicode"
)

const colors = "roygbv"

func parse(program string) ([]int, error) {
	var targets []int
	for _, c := range program {
		if unicode.IsSpace(c) {
			continue
		}
		target := strings.IndexRune(colors, c)
		if target < 0 {
			return nil, fmt.Errorf("unknown color %q", c)
		}
		targets = append(targets, target)
	}
	return targets, nil
}

func step(pos, target int) int {
	n := len(colors)
	if d := (target - pos + n) % n; d > 0 {
		return d
	}
	return n
}

func part1(targets []int) int {
	pos, total := 0, 0
	for _, t := range targets {
		total += step(pos, t)
		pos = t
	}
	return total
}

func part2(targets []int) int {
	n := len(colors)
	left := make([]int, n)
	for _, t := range targets {
		left[t]++
	}
	pos, total := 0, 0
	for range targets {
		// Farthest first: the current color (n), then the one just behind (n-1), and so on.
		for k := range n {
			t := (pos - k + n) % n
			if left[t] > 0 {
				left[t]--
				total += step(pos, t)
				pos = t
				break
			}
		}
	}
	return total
}

func main() {
	path := "day02/input.txt"
	if len(os.Args) > 1 {
		path = os.Args[1]
	}
	input, err := os.ReadFile(path)
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	targets, err := parse(string(input))
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	fmt.Println("Part 1:", part1(targets))
	fmt.Println("Part 2:", part2(targets))
}

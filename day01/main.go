package main

import (
	"bufio"
	"fmt"
	"io"
	"os"
	"sort"
	"strconv"
	"strings"
)

func parse(r io.Reader) ([]int, error) {
	var ids []int
	sc := bufio.NewScanner(r)
	for sc.Scan() {
		line := strings.TrimSpace(sc.Text())
		if line == "" {
			continue
		}
		n, err := strconv.Atoi(line)
		if err != nil {
			return nil, fmt.Errorf("invalid ID %q: %w", line, err)
		}
		ids = append(ids, n)
	}
	return ids, sc.Err()
}

func topIDs(ids []int, k int) []int {
	counts := make(map[int]int)
	for _, id := range ids {
		counts[id]++
	}
	unique := make([]int, 0, len(counts))
	for id := range counts {
		unique = append(unique, id)
	}
	sort.Slice(unique, func(i, j int) bool {
		a, b := unique[i], unique[j]
		if counts[a] != counts[b] {
			return counts[a] > counts[b]
		}
		return a < b // the puzzle doesn't say how to break ties
	})
	if len(unique) > k {
		unique = unique[:k]
	}
	return unique
}

func part1(ids []int) int {
	product := 1
	for _, id := range topIDs(ids, 3) {
		product *= id
	}
	return product
}

func main() {
	path := "day01/input.txt"
	if len(os.Args) > 1 {
		path = os.Args[1]
	}
	f, err := os.Open(path)
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	defer f.Close()

	ids, err := parse(f)
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	fmt.Println("Part 1:", part1(ids))
}

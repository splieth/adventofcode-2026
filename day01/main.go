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

func rankIDs(ids []int) []int {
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
	return unique
}

func mostCommon(ids []int, k int) []int {
	ranked := rankIDs(ids)
	return ranked[:min(k, len(ranked))]
}

func leastCommon(ids []int, k int) []int {
	ranked := rankIDs(ids)
	return ranked[max(0, len(ranked)-k):]
}

func product(nums []int) int {
	p := 1
	for _, n := range nums {
		p *= n
	}
	return p
}

func part1(ids []int) int {
	return product(mostCommon(ids, 3))
}

func part2(ids []int) int {
	return product(leastCommon(ids, 3))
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
	fmt.Println("Part 2:", part2(ids))
}

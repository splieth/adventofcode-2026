package main

import (
	"os"
	"slices"
	"testing"
)

func loadExample(t *testing.T) []int {
	t.Helper()
	f, err := os.Open("example.txt")
	if err != nil {
		t.Fatal(err)
	}
	defer f.Close()
	ids, err := parse(f)
	if err != nil {
		t.Fatal(err)
	}
	return ids
}

func TestMostCommonExample(t *testing.T) {
	// given
	ids := loadExample(t)

	// when
	got := mostCommon(ids, 3)

	// then
	want := []int{57, 43, 76}
	if !slices.Equal(got, want) {
		t.Errorf("mostCommon = %v, want %v", got, want)
	}
}

func TestLeastCommonExample(t *testing.T) {
	// given
	ids := loadExample(t)

	// when
	got := leastCommon(ids, 3)

	// then
	want := []int{78, 45, 55}
	if !slices.Equal(got, want) {
		t.Errorf("leastCommon = %v, want %v", got, want)
	}
}

func TestRankIDsTieBreaksBySmallerID(t *testing.T) {
	// given
	ids := []int{9, 9, 5, 5, 7, 7}

	// when
	got := rankIDs(ids)

	// then
	want := []int{5, 7, 9}
	if !slices.Equal(got, want) {
		t.Errorf("rankIDs = %v, want %v", got, want)
	}
}

func TestPart1Example(t *testing.T) {
	// given
	ids := loadExample(t)

	// when
	got := part1(ids)

	// then
	if want := 186276; got != want {
		t.Errorf("part1 = %d, want %d", got, want)
	}
}

func TestPart2Example(t *testing.T) {
	// given
	ids := loadExample(t)

	// when
	got := part2(ids)

	// then
	if want := 193050; got != want {
		t.Errorf("part2 = %d, want %d", got, want)
	}
}

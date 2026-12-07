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

func TestTopIDsExample(t *testing.T) {
	// given
	ids := loadExample(t)

	// when
	got := topIDs(ids, 3)

	// then
	want := []int{57, 43, 76}
	if !slices.Equal(got, want) {
		t.Errorf("topIDs = %v, want %v", got, want)
	}
}

func TestTopIDsTieBreaksBySmallerID(t *testing.T) {
	// given
	ids := []int{9, 9, 5, 5, 7, 7}

	// when
	got := topIDs(ids, 2)

	// then
	want := []int{5, 7}
	if !slices.Equal(got, want) {
		t.Errorf("topIDs = %v, want %v", got, want)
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

package main

import "testing"

func mustParse(t *testing.T, program string) []int {
	t.Helper()
	targets, err := parse(program)
	if err != nil {
		t.Fatal(err)
	}
	return targets
}

func TestPart1Examples(t *testing.T) {
	tests := []struct {
		program string
		want    int
	}{
		{"obbvb", 16},
		{"roygbv", 11},
		{"vbgyor", 30},
		{"vvvvvv", 35},
	}
	for _, tt := range tests {
		t.Run(tt.program, func(t *testing.T) {
			// given
			targets := mustParse(t, tt.program)

			// when
			got := part1(targets)

			// then
			if got != tt.want {
				t.Errorf("part1(%q) = %d, want %d", tt.program, got, tt.want)
			}
		})
	}
}

func TestPart2Examples(t *testing.T) {
	tests := []struct {
		program string
		want    int
	}{
		{"rybryb", 32},
		{"vrvbvg", 33},
		{"groovyyoyo", 55},
		{"roygbvroygbvroygbv", 103},
	}
	for _, tt := range tests {
		t.Run(tt.program, func(t *testing.T) {
			// given
			targets := mustParse(t, tt.program)

			// when
			got := part2(targets)

			// then
			if got != tt.want {
				t.Errorf("part2(%q) = %d, want %d", tt.program, got, tt.want)
			}
		})
	}
}

func TestPart1OnRearrangedExample(t *testing.T) {
	// given
	rearranged := mustParse(t, "rrbbyy")

	// when
	got := part1(rearranged)

	// then
	if got != 32 {
		t.Errorf("part1(rrbbyy) = %d, want 32", got)
	}
}

func TestParseIgnoresWhitespace(t *testing.T) {
	// given
	program := "obb\nvb\n"

	// when
	targets := mustParse(t, program)

	// then
	if got := part1(targets); got != 16 {
		t.Errorf("part1 = %d, want 16", got)
	}
}

func TestParseRejectsUnknownColor(t *testing.T) {
	// given
	program := "rox"

	// when
	_, err := parse(program)

	// then
	if err == nil {
		t.Error("expected an error for unknown color 'x'")
	}
}

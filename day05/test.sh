#!/usr/bin/env bash

set -euo pipefail

source "$(dirname "$0")/microwave.sh"

failures=0

expect() {
    local name=$1
    local got=$2
    local want=$3
    if [[ $got != "$want" ]]; then
        echo "FAIL $name: got $got, want $want"
        (( failures += 1 ))
    fi
}

expect_press() {
    # given
    local value=$1
    local button=$2
    local want=$3

    # when
    press "$value" "$button"

    # then
    expect "[$button] on $value" "$REPLY" "$want"
}

test_button_examples() {
    expect_press 0 3 3
    expect_press 3 3 33
    expect_press 0 '*11' 0
    expect_press 123 '*11' 1353
    expect_press 118 /7 16
    expect_press 16 /7 2
    expect_press 101 '1->8' 808
    expect_press 0 '0->8' 8
    expect_press 123 oct 173
    expect_press 173 oct 255
    expect_press 26 bksp 2
    expect_press 2 bksp 0
    expect_press 0 bksp 0
}

test_replace_drops_leading_zeros() {
    expect_press 101 '1->0' 0
    expect_press 12 '1->0' 2
}

test_parse_buttons() {
    # given
    local input='[9] [*9] [/2] [1->9] [oct] [bksp]'

    # when
    parse_buttons "$input"

    # then
    expect "parsed buttons" "${BUTTONS[*]}" '9 *9 /2 1->9 oct bksp'
}

test_example_sum() {
    # given
    parse_buttons '[9] [*9] [/2] [1->9] [oct] [bksp]'

    # when
    reachable_sum 3 0 "${BUTTONS[@]}"

    # then
    expect "example sum" "$REPLY" 4268
}

test_overflowing_press_does_nothing() {
    # given
    parse_buttons '[4096] [*2]'

    # when
    reachable_sum any 4 "${BUTTONS[@]}"

    # then
    expect "4096 and 8192, but no 16384" "$REPLY" $(( 4096 + 8192 ))
}

test_part2_example() {
    # given
    parse_buttons '[9] [*9] [/2] [1->9] [oct] [bksp]'

    # when
    reachable_sum any 4 "${BUTTONS[@]}"

    # then
    expect "part 2 example sum" "$REPLY" 35332647
}

test_button_examples
test_replace_drops_leading_zeros
test_parse_buttons
test_example_sum
test_overflowing_press_does_nothing
test_part2_example

if (( failures == 0 )); then
    echo ok
fi
(( failures == 0 ))

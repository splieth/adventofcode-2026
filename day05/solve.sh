#!/usr/bin/env bash

set -euo pipefail

source "$(dirname "$0")/microwave.sh"

input=$(<"${1:-input.txt}")
parse_buttons "$input"
reachable_sum 3 0 "${BUTTONS[@]}"
echo "Part 1: $REPLY"
reachable_sum any 4 "${BUTTONS[@]}"
echo "Part 2: $REPLY"

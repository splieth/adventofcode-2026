#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

CFLAGS=(-std=c17 -Wall -Wextra -Wpedantic -O2)

case "${1:-run}" in
    run)
        cc "${CFLAGS[@]}" -o day04 main.c barcode.c
        ./day04 input.txt
        ;;
    test)
        cc "${CFLAGS[@]}" -o test_runner test.c barcode.c
        ./test_runner
        ;;
    clean) rm -f day04 test_runner ;;
    *) echo "usage: $0 [run|test|clean]" >&2; exit 2 ;;
esac

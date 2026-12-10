#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

case "${1:-run}" in
    run) ./solve.sh input.txt ;;
    test) ./test.sh ;;
    clean) ;;
    *) echo "usage: $0 [run|test|clean]" >&2; exit 2 ;;
esac

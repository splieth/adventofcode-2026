#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

case "${1:-run}" in
    run) go run . input.txt ;;
    test) go test . ;;
    clean) ;;
    *) echo "usage: $0 [run|test|clean]" >&2; exit 2 ;;
esac

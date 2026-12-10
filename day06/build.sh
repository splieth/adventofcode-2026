#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

case "${1:-run}" in
    run) perl solve.pl input.txt ;;
    test) prove test.t ;;
    clean) ;;
    *) echo "usage: $0 [run|test|clean]" >&2; exit 2 ;;
esac

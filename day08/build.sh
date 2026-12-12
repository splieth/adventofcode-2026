#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

case "${1:-run}" in
    run) clojure -M -m day08.password input.txt ;;
    test) clojure -M:test ;;
    clean) rm -rf .cpcache ;;
    *) echo "usage: $0 [run|test|clean]" >&2; exit 2 ;;
esac

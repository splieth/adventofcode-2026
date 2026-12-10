#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

command -v php >/dev/null || { echo "php not found (brew install php)" >&2; exit 1; }

case "${1:-run}" in
    run) php solve.php input.txt ;;
    test) php test.php ;;
    clean) ;;
    *) echo "usage: $0 [run|test|clean]" >&2; exit 2 ;;
esac

#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

scala_cli() {
  if command -v scala-cli >/dev/null; then
    scala-cli "$@"
    return
  fi
  local bin="$HOME/.local/bin/scala-cli"
  if [[ ! -x "$bin" ]]; then
    echo "scala-cli is missing, installing it" >&2
    case "$(uname -s)" in
      Darwin) brew install scala-cli; scala-cli "$@"; return ;;
      Linux)
        mkdir -p "$(dirname "$bin")"
        curl -fsSL "https://github.com/VirtusLab/scala-cli/releases/latest/download/scala-cli-$(uname -m)-pc-linux.gz" \
          | gzip -d > "$bin"
        chmod +x "$bin" ;;
      *) echo "Install scala-cli yourself: https://scala-cli.virtuslab.org" >&2; exit 1 ;;
    esac
  fi
  "$bin" "$@"
}

case "${1:-}" in
  run) scala_cli run . -- input.txt ;;
  test) scala_cli test . ;;
  clean) scala_cli clean . ;;
  *) echo "usage: $0 run|test|clean" >&2; exit 1 ;;
esac

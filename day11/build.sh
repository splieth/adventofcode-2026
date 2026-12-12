#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

image=aoc2026-day11

ensure_docker() {
  if ! command -v docker >/dev/null; then
    echo "docker is missing, installing it" >&2
    case "$(uname -s)" in
      Darwin) brew install colima docker && colima start ;;
      *) echo "Install Docker yourself: https://docs.docker.com/engine/install/" >&2; exit 1 ;;
    esac
  fi
  docker info >/dev/null 2>&1 || { echo "Docker is installed but not running" >&2; exit 1; }
}

dos() {
  ensure_docker
  local log
  log=$(docker build --progress=plain --tag "$image" . 2>&1) || { echo "$log" >&2; return 1; }
  docker run --rm --memory=1g --memory-swap=1g -v "$PWD:/src:ro" "$image" "$@"
}

case "${1:-}" in
  run) dos DAY11 INPUT.TXT ;;
  test) dos TEST ;;
  clean) docker image rm -f "$image" >/dev/null 2>&1 || true ;;
  *) echo "usage: $0 run|test|clean" >&2; exit 1 ;;
esac

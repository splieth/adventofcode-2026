#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

image=aoc2026-day10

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

build() {
  local log
  log=$(docker build --progress=plain --target "$1" --tag "$image-$1" . 2>&1) || { echo "$log" >&2; return 1; }
}

case "${1:-}" in
  run) ensure_docker; build app; docker run --rm --memory=2g --memory-swap=2g -v "$PWD/input.txt:/data/input.txt:ro" "$image-app" ;;
  test) ensure_docker; build sdk; docker run --rm --memory=2g --memory-swap=2g "$image-sdk" dotnet test tests --no-build -c Release ;;
  clean) docker image rm -f "$image-app" "$image-sdk" >/dev/null 2>&1 || true; rm -rf src/bin src/obj tests/bin tests/obj ;;
  *) echo "usage: $0 run|test|clean" >&2; exit 1 ;;
esac

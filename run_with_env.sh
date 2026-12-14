#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $(basename "$0") <env-file> <command> [args...]" >&2
}

if [[ $# -lt 2 ]]; then
  usage
  exit 2
fi

env_file="$1"
shift

if [[ ! -f "$env_file" ]]; then
  echo "Error: environment file not found: $env_file" >&2
  exit 1
fi

if [[ ! -r "$env_file" ]]; then
  echo "Error: environment file is not readable: $env_file" >&2
  exit 1
fi

set -o allexport
# shellcheck source=/dev/null
source "$env_file"
set +o allexport

exec "$@"

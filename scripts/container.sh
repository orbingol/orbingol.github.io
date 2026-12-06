#!/usr/bin/env bash
# Dispatch compose commands to Docker Compose or opossum.
# WEB_COMPOSE_RUNTIME=docker|opossum overrides detection.
# When unset, docker compose wins if `docker compose version` succeeds; otherwise opossum.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

usage() {
  cat <<'EOF'
Usage: scripts/container.sh <command> [args]

  up [--build] [--foreground] [service...]   start detached (opossum up / docker compose up -d)
  run [args...]                              one-off container (pass --rm)
  logs [args...]
  ps [args...]
  stop [args...]
  down [args...]
  exec [args...]

WEB_COMPOSE_RUNTIME=docker|opossum selects the runtime.
When unset, docker compose is used if it runs, otherwise opossum.
EOF
}

docker_ok() {
  command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1
}

opossum_ok() {
  command -v opossum >/dev/null 2>&1
}

select_runtime() {
  local choice="${WEB_COMPOSE_RUNTIME:-}"
  case "$choice" in
    "")
      if docker_ok; then
        printf '%s\n' docker
      elif opossum_ok; then
        printf '%s\n' opossum
      else
        echo "Neither docker compose nor opossum is available." >&2
        exit 1
      fi
      ;;
    docker)
      if ! docker_ok; then
        echo "WEB_COMPOSE_RUNTIME=docker but docker compose is not available." >&2
        exit 1
      fi
      printf '%s\n' docker
      ;;
    opossum)
      if ! opossum_ok; then
        echo "WEB_COMPOSE_RUNTIME=opossum but opossum is not available." >&2
        exit 1
      fi
      printf '%s\n' opossum
      ;;
    *)
      echo "WEB_COMPOSE_RUNTIME must be docker or opossum." >&2
      exit 1
      ;;
  esac
}

cmd_up() {
  local foreground=0
  local -a args=()
  local arg
  for arg in "$@"; do
    case "$arg" in
      --foreground) foreground=1 ;;
      -d | --detach) ;;
      *) args+=("$arg") ;;
    esac
  done
  # macOS /bin/bash is 3.2. With set -u, "${array[@]}" is unbound when the array is empty.
  local -a prefix=()
  case "$RUNTIME" in
    docker)
      if ((foreground)); then
        prefix=(docker compose up)
      else
        prefix=(docker compose up -d)
      fi
      ;;
    opossum)
      if ((foreground)); then
        prefix=(opossum up --foreground)
      else
        prefix=(opossum up)
      fi
      ;;
  esac
  if ((${#args[@]})); then
    "${prefix[@]}" "${args[@]}"
  else
    "${prefix[@]}"
  fi
}

cmd_pass() {
  local sub="$1"
  shift
  case "$RUNTIME" in
    docker) docker compose "$sub" "$@" ;;
    opossum) opossum "$sub" "$@" ;;
  esac
}

main() {
  if [[ $# -lt 1 || "$1" == "-h" || "$1" == "--help" || "$1" == "help" ]]; then
    usage
    return 0
  fi
  local cmd="$1"
  shift
  RUNTIME="$(select_runtime)"
  case "$cmd" in
    up) cmd_up "$@" ;;
    run | logs | ps | stop | down | exec) cmd_pass "$cmd" "$@" ;;
    *)
      echo "Unknown command: $cmd" >&2
      usage >&2
      return 1
      ;;
  esac
}

main "$@"

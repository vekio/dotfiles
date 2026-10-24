#!/usr/bin/env bash

set -Eeuo pipefail

usage() {
  cat <<'EOF'
Usage: secrets <command> [length]

Commands:
  oidc-secret       Generate a 72-character OIDC secret and its PBKDF2-SHA512 digest
  secret [length]   Generate an alphanumeric application secret (default: 64)
  password [length] Generate an RFC3986 user or service password (default: 24)

Set AUTHELIA_IMAGE to override docker.io/authelia/authelia:latest.
EOF
}

fail() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 1
}

main() {
  local image="${AUTHELIA_IMAGE:-docker.io/authelia/authelia:latest}"
  local length charset
  local crypto_args=()

  case "${1:-}" in
    ''|-h|--help)
      usage
      return 0
      ;;
    oidc-secret)
      (( $# == 1 )) || fail 'oidc-secret does not accept a length'
      crypto_args=(hash generate pbkdf2 --variant sha512 --random
        --random.length 72 --random.charset rfc3986)
      ;;
    secret|password)
      (( $# <= 2 )) || fail 'Expected a command and an optional length'
      if [[ $1 == secret ]]; then
        length="${2-64}"
        charset=alphanumeric
      else
        length="${2-24}"
        charset=rfc3986
      fi
      [[ $length =~ ^[1-9][0-9]*$ ]] || fail 'Length must be a positive integer'
      crypto_args=(rand --length "$length" --charset "$charset")
      ;;
    *)
      usage >&2
      fail "Unknown command: $1"
      ;;
  esac

  command -v podman >/dev/null 2>&1 || fail 'podman is not installed'

  exec podman run --rm --pull=missing "$image" authelia crypto "${crypto_args[@]}"
}

main "$@"

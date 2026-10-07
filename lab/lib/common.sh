#!/usr/bin/env bash
#
# lab/lib/common.sh – delte hjælpefunktioner til laboratoriets scripts.
#
# Filen definerer kun funktioner og har ingen side-effekter, så den kan sources
# af både bootstrap- og rollback-scripts:
#
#   SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
#   . "${SCRIPT_DIR}/../lib/common.sh"
#
# Rollback-scripts bruger desuden confirm() og run(); se lab/k3s/rollback.sh.

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m[+] \033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

need_cmd() { command -v "$1" >/dev/null 2>&1; }

# confirm "<spørgsmål>" – sand hvis brugeren svarer ja.
# Sæt ASSUME_YES=1 (via --yes) for at springe spørgsmålet over.
confirm() {
  if [ "${ASSUME_YES:-0}" = "1" ]; then
    log "$1 → ja (--yes)"
    return 0
  fi
  printf '\033[1;33m[?]\033[0m %s [j/N] ' "$1"
  local reply=""
  read -r reply || true
  case "$reply" in
    [jJyY]*) return 0 ;;
    *)       return 1 ;;
  esac
}

# run <kommando...> – udfører kommandoen, eller viser den ved DRY_RUN=1.
run() {
  if [ "${DRY_RUN:-0}" = "1" ]; then
    printf '    (dry-run) %s\n' "$*"
    return 0
  fi
  "$@"
}

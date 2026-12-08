#!/usr/bin/env bash
#
# Build the mdBook and validate source and generated links.
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || {
    printf 'ERROR: required command not found: %s\n' "$1" >&2
    exit 1
  }
}

need_cmd mdbook
need_cmd python3

cd "${REPO_ROOT}"

printf 'Building documentation with %s\n' "$(mdbook --version)"
mdbook build

printf 'Checking source and generated links\n'
python3 scripts/check_docs_links.py

printf 'Documentation checks passed.\n'

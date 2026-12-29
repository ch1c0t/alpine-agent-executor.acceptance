#!/usr/bin/env bash
set -euo pipefail

check_file() {
  awk '
    length($0) >= 74 {
      printf "%s:%d: line has %d characters\n",
        FILENAME, NR, length($0)
      failed = 1
    }
    END {
      if (NR >= 37) {
        printf "%s: file has %d lines\n", FILENAME, NR
        failed = 1
      }
      exit failed
    }
  ' "$1" || exit 1
}

while IFS= read -r -d '' file; do
  check_file "$file"
done < <(find spec -type f -print0)

while IFS= read -r -d '' file; do
  check_file "$file"
done < <(find scripts -type f -name '*.rb' -print0)

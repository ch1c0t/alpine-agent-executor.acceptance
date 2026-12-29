#!/usr/bin/env bash
set -euo pipefail

executable="\${1:?usage: run-canonical-acceptance.sh EXECUTABLE}"
name="\${EXECUTABLE_NAME:?EXECUTABLE_NAME is required}"

case "$name" in
  ""|*/*|.|..)
    echo "invalid executable filename" >&2
    exit 1
    ;;
esac

scripts/ci/run-acceptance.sh "$executable"

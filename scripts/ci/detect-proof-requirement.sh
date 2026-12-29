#!/usr/bin/env bash
set -euo pipefail

changed="$(git diff --name-only "$BASE_SHA" "$HEAD_SHA")"
pattern='^(spec/acceptance/|spec/support/|spec/spec_helper\.rb$|'
pattern+='(\.github/acceptance-proofs\.yml|\.rspec|Gemfile(\.lock)?)$)'

if printf '%s\n' "$changed" | grep -Eq "$pattern"; then
  echo "needed=true" >> "$GITHUB_OUTPUT"
else
  echo "needed=false" >> "$GITHUB_OUTPUT"
fi

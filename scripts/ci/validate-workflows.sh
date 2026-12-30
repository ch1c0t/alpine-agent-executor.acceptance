#!/usr/bin/env bash
set -euo pipefail

ruby -ryaml -e 'ARGV.each { |path| YAML.load_file(path) }' \
  .github/workflows/acceptance.yml \
  .github/workflows/acceptance-rspec.yml \
  .github/workflows/acceptance-publish-green.yml \
  .github/workflows/ci.yml \
  .github/workflows/comment-proofs.yml \
  .github/workflows/mark-red-pending.yml \
  .github/workflows/phase-pending.yml \
  .github/workflows/proposed-test-proofs.yml \
  .github/workflows/publish-proof-comment.yml \
  .github/workflows/validate.yml \
  .github/acceptance-proofs.yml \
  .acceptance-kit.yml

#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$BASH_SOURCE")/../.." && pwd)"
PACKAGES="$(ruby -ryaml -e '
  data = YAML.safe_load_file(ARGV.fetch(0), aliases: false)
  names = data.fetch("proofs").flat_map do |proof|
    proof.fetch("executor").fetch("system_packages", [])
  end.uniq
  names = %w[build-essential cmake libssl-dev nlohmann-json3-dev] if
    names.empty? && !data.fetch("proofs").empty?
  valid = names.all? do |name|
    name.is_a?(String) && name.match?(/\A[a-z0-9][a-z0-9+.-]*\z/)
  end
  abort "invalid system package name" unless valid
  puts names
' "$ROOT/.github/acceptance-proofs.yml")"
[[ -n "$PACKAGES" ]] || exit 0
sudo apt-get update
printf '%s\n' "$PACKAGES" | xargs -r sudo apt-get install -y

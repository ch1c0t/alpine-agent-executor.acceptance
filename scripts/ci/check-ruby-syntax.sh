#!/usr/bin/env bash
set -euo pipefail

find scripts spec -type f -name '*.rb' -print0 |
  xargs -0 -r -n1 ruby -c

#!/usr/bin/env bash
set -euo pipefail

cat > "$PROOF_COMMENT_PATH" <<'REPORT'
<!-- acceptance-test-proofs -->
## Acceptance test red-phase proof

Proof execution did not complete. See the **Acceptance RED** CI job
for the setup failure.
REPORT

# Alpine Agent Executor Acceptance

Canonical black-box acceptance suite for Alpine Agent Executor
implementations.

The suite tests an executable through its public process and protocol
interfaces. It is shared by the C++ and Rust implementations and is
intended to be implementation-language independent.

## Contents

- `spec/acceptance/`: protocol, execution, stream, timeout, hotplug, and
  child-process signal behavior.
- `spec/support/`: process harness and shared protocol/audit matchers.
- `scripts/ci/run-acceptance.sh`: runner for a built executor executable.
- `.github/acceptance-proofs.yml`: behavior-specific red-phase proof registry.
- `.github/workflows/acceptance.yml`: reusable GitHub Actions workflow.
- `.github/workflows/comment-proofs.yml`: trusted PR proof-comment publisher.

## Local execution

Use Ruby 4.1 and install the locked dependencies:

~~~sh
bundle install
~~~

Run the suite against an executable:

~~~sh
scripts/ci/run-acceptance.sh /path/to/alpine-agent-executor
~~~

Set `SPEC_MIN_EXAMPLES` to adjust the minimum number of examples. The default
for the full suite is 24. A JSON report is written to
`build/acceptance.rspec-report.json`, including when examples fail.

## Pull request test proofs

A proposed or modified acceptance spec must demonstrate the RED phase:
it must fail against a pinned known-bad implementation for the behavior
the spec claims to protect. The proof checks the RSpec exit status, example
and failure counts, and expected failure-message fragments. A test that
fails for an unrelated reason does not establish a valid red proof.

The proof registry is `.github/acceptance-proofs.yml`. Each registered
spec maps to one immutable known-bad executor revision, its build command,
and the expected RSpec failure. A proposed spec without a proof entry fails
CI. A changed shared RSpec helper or proof registry reruns all registered
red proofs.

This acceptance-suite PR does not require a known-good reference: at test
creation time, the requested behavior may not yet be implemented. GREEN
validation belongs to implementation work. Each executor's CI should run
the published acceptance suite against its newly built executable and
upload the full RSpec report. The behavior is ready for release only when
supported implementations pass the updated suite.

The child-process SIGPIPE spec is checked against the pinned known-bad C++
revision `e69a913fefcb4597fc8edcdf213c149d40ea74321770435c28848acf4a8a0423`.
It must fail because the child exits 0 instead of 141.

## Reuse from an executor repository

Build the executable and upload it as a workflow artifact. Then call this
repository's reusable workflow from the executor's CI:

~~~yaml
jobs:
  acceptance:
    needs: build
    uses: ch1c0t/alpine-agent-executor.acceptance/.github/workflows/acceptance.yml@<SUITE_SHA>
    with:
      suite-ref: <SUITE_SHA>
      artifact-name: alpine-agent-executor
      executable-name: alpine-agent-executor
~~~

Replace `<SUITE_SHA>` in both locations with the same immutable 40-character
commit SHA from this repository. Pinning both the workflow and suite
checkout prevents the acceptance criteria from changing underneath an
executor pull request.

The reusable workflow downloads the executable artifact from the caller's
workflow run. It uploads the JSON report as
`acceptance.rspec-report`, containing
`acceptance.rspec-report.json`.

## Adding acceptance coverage

Add tests under `spec/acceptance/` only for externally observable
behavior shared by all conforming implementations. Keep implementation-
specific unit and integration tests in their respective executor
repositories.

When changing the acceptance contract, update the suite and publish a
reviewed immutable commit before updating consumers.

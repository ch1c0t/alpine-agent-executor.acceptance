# Alpine Agent Executor Acceptance

Canonical black-box acceptance suite for Alpine Agent Executor
implementations.

The suite tests an executable through its public process and protocol
interfaces. It is shared by the C++ and Rust implementations and is
intended to be implementation-language independent.

## Contents

- `spec/acceptance/`: protocol, execution, stream, timeout, and hotplug
  behavior.
- `spec/support/`: process harness and shared protocol/audit matchers.
- `scripts/ci/run-acceptance.sh`: runner for a built executor executable.
- `.github/workflows/acceptance.yml`: reusable GitHub Actions workflow.

## Local execution

Use Ruby 4.1 and install the locked dependencies:

~~~sh
bundle install
~~~

Run the suite against an executable:

~~~sh
scripts/ci/run-acceptance.sh /path/to/alpine-agent-executor
~~~

Set `SPEC_MIN_EXAMPLES` to adjust the minimum example count. The default
for the full suite is 24. A JSON report is written to
`build/acceptance.rspec-report.json`, including when examples fail.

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

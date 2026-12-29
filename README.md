# Alpine Agent Executor Acceptance

Canonical black-box acceptance suite for Alpine Agent Executor
implementations.

The suite tests an executable through its public process and protocol
interfaces. It is shared by the C++ and Rust implementations and is
intended to be implementation-language independent.

## Contents

- `spec/acceptance/`: protocol, execution, stream, timeout, hotplug, and
  process behavior.
- `spec/support/`: process harness and shared protocol/audit matchers.
- `scripts/ci/run-acceptance.sh`: runner for a built executor executable.
- `.github/acceptance-proofs.yml`: behavior-specific RED-proof registry.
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

## Proposed acceptance-test validation

New and modified acceptance specs must demonstrate the RED phase. Each
spec is registered in `.github/acceptance-proofs.yml` with an immutable
known-bad executor revision, its build command, and the expected RSpec
failure. The proof runner checks the exit status, example and failure
counts, and expected failure-message fragments. An unrelated failure,
build failure, or missing report does not count as proof.

A spec added or modified without a proof entry fails CI. Changes to shared
RSpec support or the proof registry rerun all registered proofs. Unrelated
documentation and project changes do not rebuild reference executors.

A known-good revision is deliberately not required when creating an
acceptance test. GREEN validation belongs to implementation work: each
executor's CI runs the published acceptance suite against its newly built
executable. The behavior is ready for release when supported implementations
pass the updated suite.

The proof-generation job has read-only permissions and does not persist
checkout credentials. It uploads its report as an artifact. The separate
trusted `workflow_run` publisher updates one PR comment and skips stale
runs, keeping write-capable credentials away from proposed PR code.

The proof registry may be empty while the validation workflow is first
introduced. Every new or modified acceptance spec must have a corresponding
entry before its PR can pass the red-proof job.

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

## Tracking RED and GREEN phases

Acceptance-suite PRs use one bot-maintained RED label:
`phase:red-pending`, `phase:red-verified`, `phase:red-failed`,
or `phase:red-unverified`. A trusted `pull_request_target` workflow
marks behavior changes pending. A separate trusted `workflow_run`
publisher records the result only when the run's head SHA still matches
the current PR head. The proof must include that exact SHA and the
`Acceptance RED` job must have succeeded. Older runs are ignored.

The PR comment carries the report, CI run link, and commit SHA. Workflow
or proof-runner changes combined with behavior changes are marked
unverified rather than allowing the changed verification machinery to
certify itself. A RED proof does not establish GREEN.

Each implementation PR records GREEN through the reusable workflow's
`Acceptance GREEN / <implementation>` check. Set the `implementation`
input to a stable name such as `C++` or `Rust`. GREEN evidence pins two independent revisions:

- The reusable workflow `uses` reference pins the reviewed workflow
  implementation.
- The `suite-ref` input pins the exact acceptance tests and harness
  executed by that workflow.

They may be the same commit, but need not be. For a proposed test PR,
`suite-ref` can point to its immutable merge snapshot while `uses`
points to the reviewed reusable-workflow commit. A GREEN result is valid
only for that implementation commit, workflow revision, and suite
revision.

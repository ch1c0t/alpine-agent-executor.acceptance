# Alpine Agent Executor Acceptance

Canonical black-box acceptance suite for Alpine Agent Executor
implementations.

The suite tests an executable through its public process and protocol
interfaces. It is shared by the C++ and Rust implementations and is
intended to be implementation-language independent.

## Contents

- `spec/acceptance/`: protocol, execution, stream, timeout,
  hotplug, and process behavior.
- `spec/support/`: process harness and shared protocol/audit
  matchers.
- `scripts/ci/run-acceptance.sh`: runner for a built executor.
- `.acceptance-kit.yml`: canonical behavior-specific RED registry.
- `.github/workflows/acceptance.yml`: reusable GREEN workflow.
- `.github/workflows/comment-proofs.yml`: trusted RED publisher.

## Local execution

Use Ruby 4.1 and install the locked dependencies:

~~~sh
bundle install
~~~

Run the suite against an executable:

~~~sh
scripts/ci/run-acceptance.sh /path/to/alpine-agent-executor
~~~

Set `SPEC_MIN_EXAMPLES` to adjust the minimum number of examples.
The default for the full suite is 24. A JSON report is written to
`build/acceptance.rspec-report.json`, including when examples fail.

## Proposed acceptance-test validation

New and modified acceptance specs must demonstrate the RED phase. Each
spec is registered in `.acceptance-kit.yml` with an immutable
known-bad executor revision, its build command, and expected RSpec failure
details. Acceptance Kit checks process exit status, example and failure
counts, and every expected diagnostic fragment. An unrelated failure,
build failure, or missing report does not count as proof.

A spec added or modified without a proof entry fails CI. Changes to shared
RSpec support or the manifest rerun all registered proofs. Unrelated
documentation and project changes do not rebuild reference executors.

The proof manifest keeps suite setup and fixture setup separate. Its
`runner.setup` commands install the C++ build tools and Ruby
dependencies in the suite environment. Each known-bad proof builds its
pinned executor revision in an isolated fixture checkout. The runner uses
argv arrays rather than shell strings and supports SHA-1 and SHA-256 Git
repositories.

The RED runner and publisher call separate reusable Acceptance Kit
workflows at immutable commits. The runner uses read-only repository
permissions and uploads JSON evidence and a Markdown report. The trusted
`workflow_run` publisher downloads that artifact, validates evidence
against the originating run and current PR head, and updates one
bot-owned comment. It adopts comments from the previous unmarked format
and removes duplicate legacy RED comments. A separate local step updates
the `phase:red-*` label after verifying the report and RED job.

The reusable RED runner was merged in
[ch1c0t/acceptance-kit PR #3](https://github.com/ch1c0t/acceptance-kit/pull/3)
and is pinned to its reviewed immutable commit:

`f5affcd629025726a482c68c5963f1332c6ea34b89ff072e98d633a41ff93a95`

The comment publisher includes legacy-comment adoption in
[ch1c0t/acceptance-kit PR #4](https://github.com/ch1c0t/acceptance-kit/pull/4)
and is pinned to:

`4f15ce8167177b999455037c6f7e242d20eb6a2d84cec3d9e857199fc9855b6b`

Both pins are immutable commit SHAs, never movable branches or tags.

A migration PR that changes workflow or proof-publisher code is marked
`phase:red-unverified`. This prevents verification machinery from
certifying itself. Subsequent behavior-only PRs can earn
`phase:red-verified` through the pinned runner.

A known-good revision is deliberately not required when creating an
acceptance test. GREEN validation belongs to implementation work: each
executor's CI runs the published suite against its newly built executable.
The behavior is ready for release when supported implementations pass the
updated suite.

The old `.github/acceptance-proofs.yml` registry and local proof
runner are retained temporarily for already-open PRs. New proofs must use
`.acceptance-kit.yml`; the legacy registry is not read by the new
runner.

## Reproducing proofs locally

### RED proof

Use the exact PR number, base SHA, and head SHA shown in the proof comment.
Check out the acceptance-suite PR head and the pinned Acceptance Kit commit:

~~~sh
git fetch origin refs/pull/<PR_NUMBER>/head
git checkout --detach <HEAD_SHA>
git clone https://github.com/ch1c0t/acceptance-kit.git acceptance-kit
git -C acceptance-kit checkout --detach \
  f5affcd629025726a482c68c5963f1332c6ea34b89ff072e98d633a41ff93a95
BASE_SHA=<BASE_SHA> HEAD_SHA=<HEAD_SHA> \
  ruby acceptance-kit/bin/acceptance-kit prove \
    --root . --manifest .acceptance-kit.yml
~~~

The proof runner rebuilds each selected known-bad fixture at its pinned
commit and verifies RSpec exit code, example count, failure count, and
diagnostic fragments. A verified RED proof exits successfully even though
RSpec intentionally fails: the verifier confirmed the expected failure.

### GREEN proof

Build the implementation at the exact commit recorded in its GREEN comment,
using that implementation repository's CI build steps. Then check out the
exact acceptance-suite revision and run the canonical local runner:

~~~sh
git clone https://github.com/ch1c0t/alpine-agent-executor.acceptance.git suite
git -C suite fetch origin <SUITE_SHA>
git -C suite checkout --detach <SUITE_SHA>
cd suite
bundle install
scripts/ci/run-acceptance.sh /absolute/path/to/executable
~~~

This replays acceptance tests against the locally built executable. It
does not recreate the implementation's CI build artifact. The GREEN comment
records the implementation, suite, and workflow revisions.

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

Replace `<SUITE_SHA>` in both locations with the same immutable
commit SHA from this repository. Pinning workflow and suite checkout
prevents acceptance criteria changing underneath an executor PR.

The reusable workflow downloads the executable artifact from the caller's
workflow run. It uploads the JSON report as `acceptance.rspec-report`,
containing `acceptance.rspec-report.json`.

## Adding acceptance coverage

Add tests under `spec/acceptance/` only for externally observable
behavior shared by all conforming implementations. Keep implementation-
specific unit and integration tests in their respective executor repos.

When changing the acceptance contract, update the suite and publish a
reviewed immutable commit before updating consumers.

## Tracking RED and GREEN phases

Acceptance-suite PRs use one bot-maintained RED label:
`phase:red-pending`, `phase:red-verified`,
`phase:red-failed`, or `phase:red-unverified`.
A trusted `pull_request_target` workflow marks behavior changes
pending. A separate trusted `workflow_run` publisher records the
result only when the run's head SHA still matches the current PR. Older
runs are ignored.

The RED comment links to the run, tested commit, and proof report. Workflow
or proof-publisher changes combined with behavior tests are marked
unverified rather than allowing changed verification machinery to certify
itself. A RED proof does not establish GREEN.

Each implementation PR records GREEN through the reusable workflow's
`Acceptance GREEN / <implementation>` check. Set the
`implementation` input to a stable name such as `C++` or
`Rust`. GREEN evidence pins two independent revisions:

- The reusable workflow `uses` reference pins the reviewed workflow.
- The `suite-ref` input pins the exact acceptance tests and harness.

They may be the same commit, but need not be. For a proposed test PR,
`suite-ref` can point to its immutable merge snapshot while
`uses` points to the reviewed reusable-workflow commit. A GREEN
result is valid only for that implementation, workflow, and suite revision.

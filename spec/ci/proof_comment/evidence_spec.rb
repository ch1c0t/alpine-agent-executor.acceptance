require_relative "../../../scripts/ci/proof_comment/links"

RSpec.describe ProofComment::Links do
  it "links the proposal, RED job, report, spec and baseline" do
    head = "a" * 40
    suite = "b" * 40
    pr = {
      "number" => 9, "html_url" => "https://github.com/o/r/pull/9",
      "head" => { "sha" => head }, "merge_commit_sha" => suite
    }
    run = { "id" => 37, "run_number" => 37,
      "html_url" => "https://ci/run/37" }
    allow(ProofComment::RunLinks).to receive(:call).and_return([
      "- RED job: https://ci/job/42",
      "- Proof report: https://ci/artifact/81"
    ])
    proof = {
      "spec" => "spec/acceptance/probe_spec.rb",
      "executor" => { "repository" => "owner/executor" },
      "known_bad" => { "ref" => "c" * 40 }
    }
    links = described_class.call("owner/suite", pr, run,
      { "proofs" => [proof] }).join("\n")
    expect(links).to include("pull/9", "run/37", "job/42", "artifact/81")
    expect(links).to include("probe_spec.rb", "owner/executor/commit")
    expect(links).to include("PR test merge ref")
  end
end

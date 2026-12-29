require_relative "../../../scripts/ci/proof_comment/links"

RSpec.describe ProofComment::Links do
  it "links the proposal, spec, baseline and suite snapshot" do
    head = "a" * 40
    suite = "b" * 40
    pr = {
      "number" => 9, "html_url" => "https://github.com/o/r/pull/9",
      "head" => { "sha" => head }, "merge_commit_sha" => suite
    }
    run = { "run_number" => 37, "html_url" => "https://ci/run/37" }
    proof = {
      "spec" => "spec/acceptance/probe_spec.rb",
      "executor" => { "repository" => "owner/executor" },
      "known_bad" => { "ref" => "c" * 40 }
    }
    links = described_class.call("owner/suite", pr, run,
      { "proofs" => [proof] }).join("\n")
    expect(links).to include("pull/9", "run/37", suite)
    expect(links).to include("probe_spec.rb", "owner/executor/commit")
  end
end

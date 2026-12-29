require_relative "../../../scripts/ci/proof_comment/phase"
require_relative "phase_context"

RSpec.describe ProofComment::Phase do
  include PhaseContext

  it("does not require proof for unrelated files") {
    expect(classify(["README.md"])).to eq(:not_required)
  }
  it("does not trust modified support files") {
    expect(classify(["spec/support/matcher.rb"])).to eq(:unverified)
  }
  it("does not trust verifier changes alone") {
    expect(classify(["scripts/ci/proof/verify.rb"])).to eq(:unverified)
  }
  it("rejects non pull-request runs") {
    expect(classify(["spec/acceptance/probe_spec.rb"], [], "push")).
      to eq(:failed)
  }
  it("rejects a report for another head") {
    expect(classify(["spec/acceptance/probe_spec.rb"], [],
      "pull_request", "b" * 40)).to eq(:failed)
  }
  it("requires the exact successful RED job") {
    job = { "name" => "fake Acceptance RED", "conclusion" => "success" }
    result = classify(["spec/acceptance/probe_spec.rb"], [job])
    expect(result).to eq(:failed)
  }
  it("verifies the successful RED job") {
    job = { "name" => "red-proof / Acceptance RED",
      "conclusion" => "success" }
    expect(classify(["spec/acceptance/probe_spec.rb"], [job])).
      to eq(:verified)
  }
end

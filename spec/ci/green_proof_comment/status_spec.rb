require_relative "../../../scripts/ci/green_proof_comment/status"

RSpec.describe GreenProofComment::Status do
  def status(suite = "a" * 64, workflow = "b" * 64,
    artifact = "report", failures = 0)
    report = { "summary" => { "example_count" => 25,
      "failure_count" => failures } }
    described_class.call(report, suite, workflow, "success",
      "success", artifact)
  end

  it("passes complete evidence") { expect(status).to eq("PASSED") }
  it("accepts SHA-1 references") {
    expect(status("a" * 40, "b" * 40)).to eq("PASSED")
  }
  it("fails when the report has failures") {
    expect(status("a" * 64, "b" * 64, "report", 1)).to eq("FAILED")
  }
  it("rejects an unpinned suite") {
    expect(status("main")).to eq("UNVERIFIED")
  }
  it("rejects an unpinned workflow") {
    expect(status("a" * 64, "main")).to eq("UNVERIFIED")
  }
  it("requires the report artifact") {
    expect(status("a" * 64, "b" * 64, nil)).to eq("UNVERIFIED")
  }
end

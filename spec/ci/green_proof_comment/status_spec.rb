require_relative "../../../scripts/ci/green_proof_comment/status"

RSpec.describe GreenProofComment::Status do
  def status(suite = "s" * 64, workflow = "w" * 64,
    artifact = "report", failures = 0)
    report = { "summary" => { "example_count" => 25,
      "failure_count" => failures } }
    described_class.call(report, suite, workflow, "success",
      "success", artifact)
  end

  it("passes complete evidence") { expect(status).to eq("PASSED") }
  it("fails when the report has failures") {
    expect(status("s" * 64, "w" * 64, "report", 1)).to eq("FAILED")
  }
  it("rejects an unpinned suite") {
    expect(status("main")).to eq("UNVERIFIED")
  }
  it("rejects an unpinned workflow") {
    expect(status("s" * 64, "main")).to eq("UNVERIFIED")
  }
  it("requires the report artifact") {
    expect(status("s" * 64, "w" * 64, nil)).to eq("UNVERIFIED")
  }
end

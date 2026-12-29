require_relative "../../../scripts/ci/green_proof_comment/body"

RSpec.describe GreenProofComment::Body do
  it "does not pass without an uploaded RSpec report artifact" do
    sha = "a" * 64
    pr = { "number" => 3, "head" => { "sha" => sha } }
    run = { "run_number" => 9, "html_url" => "https://host/run/9" }
    report = { "summary" => {
      "example_count" => 25, "failure_count" => 0 } }
    body = described_class.call("owner/repo", pr, run, report,
      "b" * 64, "C++", "c" * 64, "success", "success", nil)
    expect(body).to include("UNVERIFIED")
    expect(body).not_to include("Result: **PASSED**")
  end
end

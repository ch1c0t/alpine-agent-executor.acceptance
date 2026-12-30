require_relative "../../../scripts/ci/green_proof_comment/body"

RSpec.describe GreenProofComment::Body do
  it "reports a pinned passing implementation" do
    sha = "a" * 64
    pr = { "number" => 3, "html_url" => "https://host/pull/3",
      "head" => { "sha" => sha } }
    run = { "run_number" => 9, "html_url" => "https://host/run/9" }
    report = { "summary" => { "example_count" => 25,
      "failure_count" => 0 } }
    body = described_class.call("owner/repo", pr, run, report,
      "b" * 64, "C++", "c" * 64, "success", "success", "report")
    expect(body).to include("PASSED")
    expect(body).to include("Reusable workflow", "Acceptance suite")
    expect(body).to include("Reproduce locally", "run-acceptance.sh")
  end
  it "does not claim GREEN without a workflow pin" do
    pr = { "number" => 3, "head" => { "sha" => "a" * 64 } }
    run = { "run_number" => 9, "html_url" => "https://host/run/9" }
    report = { "summary" => { "example_count" => 25,
      "failure_count" => 0 } }
    body = described_class.call("owner/repo", pr, run, report,
      "b" * 64, "Rust", nil, "success", "success", "report")
    expect(body).to include("UNVERIFIED")
  end

  it "does not call a failed job GREEN" do
    pr = { "number" => 3, "head" => { "sha" => "a" * 64 } }
    run = { "run_number" => 9, "html_url" => "https://host/run/9" }
    report = { "summary" => { "example_count" => 25,
      "failure_count" => 0 } }
    body = described_class.call("owner/repo", pr, run, report,
      "b" * 64, "Rust", "c" * 64, "success", "failure", "report")
    expect(body).to include("UNVERIFIED")
  end
end

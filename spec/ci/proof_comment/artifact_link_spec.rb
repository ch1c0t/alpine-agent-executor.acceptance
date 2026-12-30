require_relative "../../../scripts/ci/proof_comment/artifact_link"

RSpec.describe ProofComment::ArtifactLink do
  it "links the exact non-expired proof report artifact" do
    item = { "id" => 81, "name" => "acceptance-test-proof-comment",
      "expired" => false }
    result = { "artifacts" => [item] }
    allow(GitHubAPI).to receive(:request).and_return(result)
    run = { "html_url" => "https://ci/runs/67" }
    link = described_class.call("owner/repo", 67,
      "https://ci/runs/67", run)
    expect(link).to include("artifacts/81", "download artifact")
  end

  it "falls back to the run artifacts page" do
    allow(GitHubAPI).to receive(:request).and_return("artifacts" => [])
    run = { "html_url" => "https://ci/runs/67" }
    link = described_class.call("owner/repo", 67,
      "https://ci/runs/67", run)
    expect(link).to include("run artifacts", "#artifacts")
  end
end

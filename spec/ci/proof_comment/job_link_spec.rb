require_relative "../../../scripts/ci/proof_comment/job_link"

RSpec.describe ProofComment::JobLink do
  it "links the exact RED proof job" do
    job = { "id" => 42, "name" => "red-proof / Acceptance RED" }
    allow(GitHubAPI).to receive(:paginate).and_return([job])
    link = described_class.call("owner/repo", 67, "https://ci/runs/67")
    expect(link).to include("job/42", "Acceptance RED")
  end

  it "omits a job link when no RED job exists" do
    allow(GitHubAPI).to receive(:paginate).and_return([])
    expect(described_class.call("owner/repo", 67, "https://ci/runs/67"))
      .to be_nil
  end
end

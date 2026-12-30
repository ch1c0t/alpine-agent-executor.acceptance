require_relative "../../../scripts/ci/proof_comment/implementations"

RSpec.describe ProofComment::Implementations do
  it "points to separate GREEN evidence without reporting its result" do
    links = described_class.call([
      { "repository" => "owner/executor", "pull_request" => 3 }
    ]).join("\n")
    expect(links).to include("owner/executor PR #3")
    expect(links).to include("GREEN results are verified independently")
    expect(links).not_to include("PASSED", "FAILED")
  end
end

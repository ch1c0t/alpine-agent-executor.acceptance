require_relative "../../../scripts/ci/proof_comment/comment"

RSpec.describe ProofComment::Comment do
  it "updates the legacy RED proof comment" do
    item = { "id" => 4, "user" => { "type" => "Bot" },
      "body" => ProofComment::Comment::LEGACY_MARKER }
    allow(GitHubAPI).to receive(:paginate).and_return([item])
    expect(GitHubAPI).to receive(:request).with(
      :patch, "/repos/owner/repo/issues/comments/4", { body: "red" }
    )
    described_class.upsert("owner/repo", 3, "red")
  end

  it "creates a separate GREEN comment beside a RED comment" do
    item = { "id" => 4, "user" => { "type" => "Bot" },
      "body" => ProofComment::Comment::MARKER }
    allow(GitHubAPI).to receive(:paginate).and_return([item])
    expect(GitHubAPI).to receive(:request).with(
      :post, "/repos/owner/repo/issues/3/comments", { body: "green" }
    )
    described_class.upsert("owner/repo", 3, "green",
      marker: "<!-- acceptance-green-proof -->")
  end
end

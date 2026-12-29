require_relative "../../../scripts/ci/proof/manifest/implementations"

RSpec.describe AcceptanceProof::ImplementationManifest do
  it "accepts explicit repository and PR references" do
    entry = { "repository" => "owner/repo", "pull_request" => 7 }
    expect { described_class.validate([entry]) }.not_to raise_error
  end

  it "rejects duplicate implementation references" do
    entry = { "repository" => "owner/repo", "pull_request" => 7 }
    expect do
      described_class.validate([entry, entry])
    end.to raise_error("duplicate implementation PR")
  end
end

require_relative "../../../scripts/ci/proof/config"

RSpec.describe AcceptanceProof::Config do
  it "provides local report and work paths by default" do
    config = described_class.new(
      "BASE_SHA" => "a" * 40, "HEAD_SHA" => "b" * 40
    )
    expect(config.comment).to end_with("build/acceptance-test-proofs.md")
    expect(config.work).to end_with("build/acceptance-test-proof-work")
  end
end

require_relative "../../../scripts/ci/proof_comment/reproduction"

RSpec.describe ProofComment::Reproduction do
  it "pins the PR head and base for local RED reproduction" do
    sha = "a" * 64
    base = "b" * 64
    pr = { "number" => 16, "base" => { "sha" => base },
      "head" => { "sha" => sha } }
    text = described_class.call("owner/suite", pr,
      { "proofs" => [{}] }).join("\n")
    expect(text).to include("refs/pull/16/head", sha)
    expect(text).to include("BASE_SHA=#{base}")
    expect(text).to include("install-proof-dependencies.sh")
    expect(text).to include("prove-acceptance-pr.rb")
  end

  it "omits reproduction when the manifest has no proofs" do
    pr = { "number" => 16 }
    expect(described_class.call("owner/suite", pr,
      { "proofs" => [] })).to be_empty
  end
end

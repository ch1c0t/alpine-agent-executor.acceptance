require_relative "../../../scripts/ci/proof_comment/body"

RSpec.describe ProofComment::Body do
  it "explains why a verified RED proof has successful CI" do
    run = { "run_number" => 67, "html_url" => "https://ci/67",
      "head_sha" => "a" * 40, "conclusion" => "success" }
    body = described_class.call("Red-phase result: VERIFIED", run,
      :verified, "owner/repo")
    expect(body).to include("test failed on known-bad as expected")
    expect(body).to include("verifier confirmed expected RSpec exit")
    expect(body).to include("RED proof: VERIFIED")
    expect(body).to include("CI workflow: success")
  end

  it "keeps an unverified proof distinct from CI success" do
    run = { "head_sha" => "a" * 40, "conclusion" => "success" }
    body = described_class.call("Red-phase result: UNVERIFIED", run,
      :unverified, "owner/repo")
    expect(body).to include("cannot establish a trusted RED result")
  end
end

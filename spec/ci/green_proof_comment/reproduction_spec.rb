require_relative "../../../scripts/ci/green_proof_comment/reproduction"

RSpec.describe GreenProofComment::Reproduction do
  it "pins implementation and suite revisions for local replay" do
    head = "a" * 64
    suite = "b" * 64
    pr = { "number" => 3, "head" => { "sha" => head } }
    text = described_class.call("owner/repo", pr, suite).join("\n")
    expect(text).to include("refs/pull/3/head", head)
    expect(text).to include("checkout --detach #{suite}")
    expect(text).to include("run-acceptance.sh")
  end
end

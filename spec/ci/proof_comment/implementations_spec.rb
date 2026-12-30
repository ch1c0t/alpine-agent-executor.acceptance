require_relative "../../../scripts/ci/proof_comment/implementations"

RSpec.describe ProofComment::Implementations do
  it "renders implementation PRs under their associated proof" do
    proof = {"spec"=>"spec/acceptance/a_spec.rb",
      "implementation_prs"=>[{"repository"=>"owner/executor",
        "pull_request"=>3}]}
    other = {"spec"=>"spec/acceptance/b_spec.rb"}
    body = described_class.call("version"=>2,"proofs"=>[proof,other])
      .join("\n")
    expect(body).to include("a_spec.rb", "owner/executor PR #3")
    expect(body).not_to include("b_spec.rb")
    expect(body).to include("not GREEN evidence")
  end

  it "keeps links from legacy version 1 manifests visible" do
    entry = {"repository"=>"owner/executor","pull_request"=>3}
    body = described_class.call("version"=>1,"implementations"=>[entry])
      .join("\n")
    expect(body).to include("Legacy implementation PRs", "PR #3")
  end
end

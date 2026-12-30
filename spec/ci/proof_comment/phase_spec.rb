require_relative "../../../scripts/ci/proof_comment/phase"

RSpec.describe ProofComment::Phase do
  let(:head) { "a" * 64 }
  let(:run) do
    {"id" => 12, "head_sha" => head, "conclusion" => "success"}
  end

  before do
    stub_const("ENV", ENV.to_h.merge(
      "GITHUB_REPOSITORY" => "a/b",
      "PROOF_PUBLISHER_RESULT" => "success"))
  end

  it "verifies the report and requires successful publication" do
    job = {"name" => "red-proof / Acceptance RED",
      "conclusion" => "success"}
    allow(GitHubAPI).to receive(:paginate).and_return(
      [{"filename" => "spec/acceptance/a_spec.rb"}], [job])
    report = "Head: " + 96.chr + head + 96.chr + "\n**VERIFIED**"
    expect(described_class.call(run, 1, report)).to eq(:verified)
    stub_const("ENV", ENV.to_h.merge(
      "PROOF_PUBLISHER_RESULT" => "failure"))
    allow(GitHubAPI).to receive(:paginate).and_return(
      [{"filename" => "spec/acceptance/a_spec.rb"}])
    expect(described_class.call(run, 1, report)).to eq(:failed)
  end

  it "does not trust workflow changes to an acceptance PR" do
    files = [{"filename" => ".github/workflows/ci.yml"},
      {"filename" => "spec/acceptance/a_spec.rb"}]
    allow(GitHubAPI).to receive(:paginate).and_return(files)
    expect(described_class.call(run, 1, "")).to eq(:unverified)
  end
end

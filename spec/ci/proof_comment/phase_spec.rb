require_relative "../../../scripts/ci/proof_comment/phase"

RSpec.describe ProofComment::Phase do
  let(:head) { "a" * 64 }
  let(:run) do
    {"id" => 12, "head_sha" => head, "conclusion" => "success"}
  end

  before do
    stub_const("ENV", ENV.to_h.merge("GITHUB_REPOSITORY" => "a/b"))
  end

  it "verifies a report for the current head" do
    allow(GitHubAPI).to receive(:paginate).and_return(
      [{"filename" => "spec/acceptance/a_spec.rb"}],
      [{"name" => "Acceptance RED", "conclusion" => "success"}]
    )
    report = "Head: " + 96.chr + head + 96.chr + "\n**VERIFIED**"
    expect(described_class.call(run, 1, report)).to eq(:verified)
  end

  it "does not trust workflow changes" do
    allow(GitHubAPI).to receive(:paginate).and_return(
      [{"filename" => ".github/workflows/ci.yml"}]
    )
    expect(described_class.call(run, 1, "")).to eq(:unverified)
  end
end

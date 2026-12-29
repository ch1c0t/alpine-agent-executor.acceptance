require_relative "../../../scripts/ci/green_proof_comment/workflow"

RSpec.describe GreenProofComment::Workflow do
  it "finds the pinned acceptance workflow" do
    sha = "a" * 40
    run = { "referenced_workflows" => [
      { "path" => "owner/repo/.github/workflows/acceptance.yml",
        "sha" => sha }
    ] }
    expect(described_class.ref(run)).to eq(sha)
  end

  it "rejects an unpinned workflow reference" do
    run = { "referenced_workflows" => [
      { "path" => ".github/workflows/acceptance.yml", "sha" => "main" }
    ] }
    expect(described_class.ref(run)).to be_nil
  end
end

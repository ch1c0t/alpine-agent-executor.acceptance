require_relative "../../../scripts/ci/green_proof_comment/workflow"

RSpec.describe GreenProofComment::Workflow do
  let(:sha) { "a" * 64 }
  let(:path) do
    "ch1c0t/alpine-agent-executor.acceptance/" \
      ".github/workflows/acceptance.yml@#{sha}"
  end
  let(:run) do
    { "referenced_workflows" => [{ "path" => path, "sha" => sha }] }
  end

  it "requires the exact trusted workflow and publisher ref" do
    expect(described_class.ref(run, sha)).to eq(sha)
  end

  it "rejects an unrelated workflow with the same filename" do
    item = {
      "path" => "someone/else/.github/workflows/acceptance.yml@#{sha}",
      "sha" => sha
    }
    payload = { "referenced_workflows" => [item] }
    expect(described_class.ref(payload, sha)).to be_nil
  end

  it "rejects a path and SHA mismatch" do
    item = { "path" => path, "sha" => "b" * 64 }
    payload = { "referenced_workflows" => [item] }
    expect(described_class.ref(payload, sha)).to be_nil
  end

  it "rejects a different publisher ref" do
    expect(described_class.ref(run, "b" * 64)).to be_nil
  end
end

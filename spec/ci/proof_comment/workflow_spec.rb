require "base64"
require_relative "../../../scripts/ci/proof_comment/workflow"

RSpec.describe ProofComment::Workflow do
  it "reads the suite and reusable workflow pins" do
    pin = "a" * 40
    suite = "b" * 40
    repo = "ch1c0t/alpine-agent-executor.acceptance/"
    path = repo + ".github/workflows/acceptance.yml@" + pin
    job = {
      "uses" => path,
      "with" => { "suite-ref" => suite, "implementation" => "C++" }
    }
    data = { "jobs" => { "acceptance" => job } }
    encoded = Base64.strict_encode64(YAML.dump(data))
    allow(GitHubAPI).to receive(:request).and_return(
      "content" => encoded
    )
    workflow = described_class.call("owner/repo", "head")
    expect(workflow.name).to eq("C++")
    expect(workflow.suite_ref).to eq(suite)
    run = { "referenced_workflows" => [
      { "sha" => pin, "path" => path }
    ] }
    expect(workflow.matches?(run)).to be true
  end
end

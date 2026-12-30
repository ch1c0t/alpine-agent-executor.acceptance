require "yaml"

RSpec.describe "Acceptance Kit RED workflows" do
  WORKFLOW_ROOT = File.expand_path("../..", __dir__)
  RUNNER_SHA = [
    "f5affcd629025726a482c68c5963f1332c6ea34b",
    "89ff072e98d633a41ff93a95"
  ].join
  PUBLISHER_SHA = [
    "4f15ce8167177b999455037c6f7e242d20eb6a2d",
    "84cec3d9e857199fc9855b6b"
  ].join

  def workflow(name)
    YAML.safe_load_file(
      File.join(WORKFLOW_ROOT, ".github/workflows", name)
    )
  end

  it "pins the reusable RED proof runner" do
    job = workflow("proposed-test-proofs.yml")
      .dig("jobs", "red-proof")
    expect(job["uses"]).to end_with("@#{RUNNER_SHA}")
    expect(job.dig("with", "kit-ref")).to eq(RUNNER_SHA)
  end

  it "uses a trusted workflow-run publisher" do
    jobs = workflow("publish-proof-comment.yml").fetch("jobs")
    call = jobs.dig("publish-comment", "uses")
    expect(call).to end_with("@#{PUBLISHER_SHA}")
    expect(jobs.dig("publish-comment", "with", "kit-ref"))
      .to eq(PUBLISHER_SHA)
    expect(jobs).to have_key("publish-phase-label")
  end
end

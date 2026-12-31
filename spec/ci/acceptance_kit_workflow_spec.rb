require "yaml"

RSpec.describe "Acceptance Kit RED workflows" do
  WORKFLOW_ROOT = File.expand_path("../..", __dir__)
  KIT_SHA = [
    "dab336a8935df2b500b61a73ac3b108f9be3f37b3e",
    "3ffcc21b2f7f969b977219"
  ].join

  def workflow(name)
    YAML.safe_load_file(
      File.join(WORKFLOW_ROOT, ".github/workflows", name)
    )
  end

  it "pins the reusable RED proof runner" do
    job = workflow("proposed-test-proofs.yml")
      .dig("jobs", "red-proof")
    expect(job["uses"]).to end_with("@#{KIT_SHA}")
    expect(job.dig("with", "kit-ref")).to eq(KIT_SHA)
    step = workflow("validate.yml").dig("jobs", "validate", "steps")
      .find { |item| item["name"] == "Check out pinned Acceptance Kit" }
    expect(step.dig("with", "ref")).to eq(KIT_SHA)
  end

  it "uses a trusted workflow-run publisher" do
    jobs = workflow("publish-proof-comment.yml").fetch("jobs")
    call = jobs.dig("publish-comment", "uses")
    expect(call).to end_with("@#{KIT_SHA}")
    expect(jobs.dig("publish-comment", "with", "kit-ref"))
      .to eq(KIT_SHA)
    expect(jobs).to have_key("publish-phase-label")
  end
end

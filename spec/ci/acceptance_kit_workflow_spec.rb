require "yaml"

RSpec.describe "Acceptance Kit RED workflows" do
  WORKFLOW_ROOT = File.expand_path("../..", __dir__)
  KIT_SHA = [
    "f5affcd629025726a482c68c5963f1332c6ea34b",
    "89ff072e98d633a41ff93a95"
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
  end

  it "uses a trusted workflow-run publisher" do
    jobs = workflow("publish-proof-comment.yml").fetch("jobs")
    call = jobs.dig("publish-comment", "uses")
    expect(call).to end_with("@#{KIT_SHA}")
    expect(jobs).to have_key("publish-phase-label")
  end
end

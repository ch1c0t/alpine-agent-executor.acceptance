require "yaml"

RSpec.describe "Acceptance Kit RED workflows" do
  WORKFLOW_ROOT = File.expand_path("../..", __dir__)
  RUNNER_SHA = [
    "f5affcd629025726a482c68c5963f1332c6ea34b",
    "89ff072e98d633a41ff93a95"
  ].join
  PUBLISHER_SHA = [
    "ff796dc38156397bcb566769a690e5141848f0cc",
    "8e5923f5dad2070d245727ec"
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

require "yaml"

RSpec.describe "acceptance reusable workflows" do
  ROOT = File.expand_path("../..", __dir__)

  def load_workflow(name)
    path = File.join(ROOT, ".github/workflows", name)
    YAML.load_file(path)
  end

  it "delegates each job to its own reusable workflow" do
    jobs = load_workflow("acceptance.yml").fetch("jobs")
    expect(jobs.dig("rspec", "uses")).to eq(
      "./.github/workflows/acceptance-rspec.yml"
    )
    expect(jobs.dig("publish-green", "uses")).to eq(
      "./.github/workflows/acceptance-publish-green.yml"
    )
  end

  it "passes the pinned publisher ref to GREEN" do
    workflow = load_workflow("acceptance-publish-green.yml")
    env = workflow.dig("jobs", "publish", "steps").last.fetch("env")
    expect(env["GREEN_PUBLISHER_REF"]).to eq(
      "${{ inputs.publisher-ref }}"
    )
  end
end

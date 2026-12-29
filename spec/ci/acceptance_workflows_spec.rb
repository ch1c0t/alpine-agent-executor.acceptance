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

  it "passes RSpec outputs to the GREEN publisher" do
    rspec = load_workflow("acceptance-rspec.yml")
    publish = load_workflow("acceptance-publish-green.yml")
    expect(rspec.dig("jobs", "rspec", "outputs")).to include(
      "test_result", "examples", "failures"
    )
    env = publish.dig("jobs", "publish", "steps").last.fetch("env")
    expect(env["GREEN_PUBLISHER_REF"]).to eq(
      "${{ inputs.publisher-ref }}"
    )
  end
end

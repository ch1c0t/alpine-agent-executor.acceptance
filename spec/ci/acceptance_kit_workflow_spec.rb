require "yaml"

RSpec.describe "Acceptance Kit RED workflows" do
  ROOT = File.expand_path("../..", __dir__)
  BOOTSTRAP_SHA = [
    "46c90f7b01926ebd7ff3846fe8374451",
    "08c88e128a3017d47d8017e3758f69fb"
  ].join

  def workflow(name)
    YAML.safe_load_file(File.join(ROOT, ".github/workflows", name))
  end

  it "pins the reusable workflow bootstraps" do
    red = workflow("proposed-test-proofs.yml").dig("jobs", "red-proof")
    publish = workflow("publish-proof-comment.yml")
      .dig("jobs", "publish-comment")
    expect(red["uses"]).to end_with("@#{BOOTSTRAP_SHA}")
    expect(publish["uses"]).to end_with("@#{BOOTSTRAP_SHA}")
    expect(red.fetch("with")).not_to have_key("kit-ref")
    expect(publish.fetch("with")).not_to have_key("kit-ref")
  end

  it "selects the runtime revision from the manifest" do
    path = File.join(ROOT, ".acceptance-kit.yml")
    config = YAML.safe_load_file(path)
    revision = config.dig("acceptance_kit", "revision")
    expect(revision).to match(/\A(?:[0-9a-f]{40}|[0-9a-f]{64})\z/)
    step = workflow("validate.yml").dig("jobs", "validate", "steps")
      .find { |item| item["id"] == "kit" }
    expect(step["run"]).to include("acceptance-kit-revision.rb")
  end

  it "gets publisher configuration from the trusted branch" do
    publish = workflow("publish-proof-comment.yml")
      .dig("jobs", "publish-comment", "with")
    expect(publish["suite-default-branch"])
      .to eq("${{ github.event.repository.default_branch }}")
    expect(publish["fallback-kit-ref"]).to eq(BOOTSTRAP_SHA)
  end
end

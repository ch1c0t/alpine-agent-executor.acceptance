require "yaml"
RSpec.describe "Acceptance Kit RED workflows" do
  ROOT = File.expand_path("../..", __dir__)
  def workflow(name)
    YAML.safe_load_file(File.join(ROOT, ".github/workflows", name))
  end
  def kit_revision
    YAML.safe_load_file(File.join(ROOT, ".acceptance-kit.yml"))
      .dig("acceptance_kit", "revision")
  end
  # Keep the manifest, reusable workflows, and fallback in sync.
  it "pins both workflows to the selected Kit revision" do
    revision = kit_revision
    red = workflow("proposed-test-proofs.yml").dig("jobs", "red-proof")
    pub = workflow("publish-proof-comment.yml")
      .dig("jobs", "publish-comment")
    expect(red["uses"]).to end_with("@#{revision}")
    expect(pub["uses"]).to end_with("@#{revision}")
    expect(red.fetch("with")).not_to have_key("kit-ref")
    expect(pub.fetch("with")).not_to have_key("kit-ref")
  end
  it "selects the runtime revision from the manifest" do
    revision = kit_revision
    expect([40, 64]).to include(revision.length)
    step = workflow("validate.yml").dig("jobs", "validate", "steps")
      .find { |item| item["id"] == "kit" }
    expect(step["run"]).to include("acceptance-kit-revision.rb")
  end
  it "uses trusted publisher config and its manifest fallback" do
    pub = workflow("publish-proof-comment.yml")
      .dig("jobs", "publish-comment", "with")
    expect(pub["suite-default-branch"])
      .to eq("${{ github.event.repository.default_branch }}")
    expect(pub["fallback-kit-ref"]).to eq(kit_revision)
  end
end

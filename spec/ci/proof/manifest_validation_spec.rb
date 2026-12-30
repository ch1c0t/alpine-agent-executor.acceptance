require_relative "../../../scripts/ci/proof/manifest/validation"

RSpec.describe AcceptanceProof::ManifestValidation do
  def proof
    {
      "spec" => "spec/acceptance/example_spec.rb",
      "description" => "An observable behavior.",
      "executor" => { "repository" => "owner/executor",
        "build" => ["make"], "binary" => "build/executor",
        "system_packages" => ["build-essential"] },
      "known_bad" => { "ref" => "a" * 40,
        "expected" => { "exit_code" => 1, "example_count" => 1,
          "failure_count" => 1, "failure_contains" => ["failed"] } }
    }
  end

  it "accepts declared system build packages" do
    expect { described_class.call(proof, []) }.not_to raise_error
  end

  it "rejects package values that are not package names" do
    entry = proof
    entry["executor"]["system_packages"] = ["bad;name"]
    expect do
      described_class.call(entry, [])
    end.to raise_error(ArgumentError)
  end
end

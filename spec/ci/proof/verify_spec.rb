require_relative "../../../scripts/ci/proof/verify"

RSpec.describe AcceptanceProof::Verify do
  let(:expected) do
    { "exit_code" => 1, "example_count" => 2, "failure_count" => 1,
      "failure_contains" => ["broken"] }
  end
  let(:result) do
    { "exit_code" => 1,
      "summary" => { "example_count" => 2, "failure_count" => 1 },
      "examples" => [{ "exception" => { "message" => "broken" } }] }
  end
  def verify(value = result, control = expected)
    described_class.call(value, control)
  end

  it("accepts the exact known-bad failure") {
    expect { verify }.not_to raise_error
  }
  it("rejects a passing baseline") {
    expect { verify(result.merge("exit_code" => 0)) }.
      to raise_error("expected exit_code=1, got 0")
  }
  it("rejects a zero failure count") {
    bad = expected.merge("failure_count" => 0)
    expect { verify(result, bad) }.to raise_error(
      "expected failure_count must be positive"
    )
  }
  it("requires the expected diagnostic") {
    bad = expected.merge("failure_contains" => ["not observed"])
    expect { verify(result, bad) }.to raise_error(
      "expected failure detail not found"
    )
  }
end

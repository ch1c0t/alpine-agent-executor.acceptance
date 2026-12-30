require_relative "../../../scripts/ci/proof/execution_messages"

RSpec.describe AcceptanceProof::ExecutionMessages do
  it "compares expected and observed proof results" do
    runner = Object.new.extend(described_class)
    result = { "exit_code" => 1,
      "summary" => { "example_count" => 1, "failure_count" => 1 } }
    expected = { "exit_code" => 1, "example_count" => 1,
      "failure_count" => 1, "failure_contains" => ["exit=141"] }
    lines = []
    runner.success("bad-sha", result, expected, lines)
    report = lines.join("\n")
    expect(report).to include("Expected RSpec: exit 1")
    expect(report).to include("Observed RSpec: exit 1")
    expect(report).to include("Confirmed failure detail: exit=141")
  end
end

module AcceptanceProof
  module ExecutionMessages
    def success(ref, result, expected, lines)
      actual = result.fetch("summary")
      lines << "- VERIFIED: test rejected known-bad baseline."
      lines << "  Baseline: #{ref}"
      lines << "- Expected RSpec: exit #{expected.fetch("exit_code")},"
      lines << "  #{expected.fetch("example_count")} examples,"
      lines << "  #{expected.fetch("failure_count")} failures."
      lines << "- Observed RSpec: exit #{result.fetch("exit_code")},"
      lines << "  #{actual.fetch("example_count")} examples,"
      lines << "  #{actual.fetch("failure_count")} failures."
      expected.fetch("failure_contains").each do |part|
        lines << "  - Confirmed failure detail: #{part}"
      end
    end
  end
end

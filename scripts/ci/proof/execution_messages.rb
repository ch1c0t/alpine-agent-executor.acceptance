module AcceptanceProof
  module ExecutionMessages
    def success(ref, result, expected, lines)
      summary = result.fetch("summary")
      lines << "- VERIFIED: expected failure on known-bad baseline"
      lines << "  (#{ref}): exit #{result.fetch("exit_code")},"
      lines << "  #{summary.fetch("example_count")} examples,"
      lines << "  #{summary.fetch("failure_count")} failures."
      expected.fetch("failure_contains").each do |part|
        lines << "  - Confirmed failure detail: #{part}"
      end
    end
  end
end

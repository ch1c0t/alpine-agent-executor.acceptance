module AcceptanceProof
  class Verify
    def self.call(result, expected)
      raise "no valid RSpec JSON report" unless result["summary"]
      summary = result.fetch("summary")
      checks = {
        "exit_code" => result.fetch("exit_code"),
        "example_count" => summary.fetch("example_count"),
        "failure_count" => summary.fetch("failure_count")
      }
      %w[exit_code example_count failure_count].each do |key|
        wanted = expected.fetch(key)
        actual = checks.fetch(key)
        raise "expected #{key}=#{wanted}, got #{actual}" unless
          actual == wanted
      end
      messages = result.fetch("examples").filter_map do |example|
        example.dig("exception", "message")
      end
      expected.fetch("failure_contains").each do |fragment|
        found = messages.any? { |message| message.include?(fragment) }
        raise "expected failure detail not found" unless found
      end
    end
  end
end

module AcceptanceProof
  class Verify
    def self.call(result, expected)
      summary = result["summary"]
      raise "no valid RSpec JSON report" unless summary.is_a?(Hash)
      checks = {
        "exit_code" => result.fetch("exit_code"),
        "example_count" => summary.fetch("example_count"),
        "failure_count" => summary.fetch("failure_count")
      }
      %w[exit_code example_count failure_count].each do |key|
        wanted = expected.fetch(key)
        valid = wanted.is_a?(Integer) && wanted.positive?
        raise "expected #{key} must be positive" unless valid
        actual = checks.fetch(key)
        raise "expected #{key}=#{wanted}, got #{actual}" unless
          actual == wanted
      end
      details = expected.fetch("failure_contains")
      valid = details.is_a?(Array) && !details.empty? &&
        details.all? { |part| part.is_a?(String) && !part.empty? }
      raise "expected failure details are invalid" unless valid
      messages = result.fetch("examples").filter_map do |example|
        example.dig("exception", "message") if example.is_a?(Hash)
      end
      details.each do |fragment|
        found = messages.any? { |message| message.include?(fragment) }
        raise "expected failure detail not found" unless found
      end
    end
  end
end

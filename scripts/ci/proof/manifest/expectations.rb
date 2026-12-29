module AcceptanceProof
  module ExpectedFailure
    def self.validate(control)
      ref = control.fetch("ref")
      pattern = /\A[0-9a-f]{40,64}\z/
      raise "fixture ref must be an immutable commit SHA" unless
        ref.match?(pattern)
      expected = control.fetch("expected")
      valid = expected.is_a?(Hash)
      valid &&= expected["exit_code"].is_a?(Integer)
      valid &&= expected["exit_code"] != 0
      valid &&= expected["example_count"].is_a?(Integer)
      valid &&= expected["example_count"].positive?
      valid &&= expected["failure_count"].is_a?(Integer)
      valid &&= expected["failure_count"].positive?
      raise "known-bad proof must expect failures" unless valid
      details = expected.fetch("failure_contains")
      valid = details.is_a?(Array) && !details.empty?
      valid &&= details.all? do |value|
        value.is_a?(String) && !value.empty?
      end
      raise "failure details must be nonempty strings" unless valid
    end
  end
end

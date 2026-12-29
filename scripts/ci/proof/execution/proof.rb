require_relative "../execution_messages"
require_relative "proof_run"

module AcceptanceProof
  class ExecutionProof
    include ExecutionMessages

    def initialize(config)
      @config = config
    end

    def call(proof, cache)
      spec = proof.fetch("spec")
      lines = ["### #{spec}", proof.fetch("description"), ""]
      failures = []
      ref, result, expected = ProofRun.call(proof, @config, cache)
      success(ref, result, expected, lines)
      [lines, failures]
    rescue StandardError => error
      failures ||= []
      lines ||= []
      failures << "#{spec} / known-bad: #{error.message}"
      lines << "- FAIL: #{error.message.lines.first.strip}"
      [lines, failures]
    end
  end
end

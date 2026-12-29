require_relative "execution/proof"

module AcceptanceProof
  class Execution
    def initialize(config)
      @config = config
    end

    def call(proofs)
      cache = {}
      entries = []
      failures = []
      proofs.each do |proof|
        lines, errors = ExecutionProof.new(@config).call(proof, cache)
        entries.concat(lines)
        failures.concat(errors)
        entries << ""
      end
      [entries, failures]
    end
  end
end

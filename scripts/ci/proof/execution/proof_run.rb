require_relative "../fixture"
require_relative "../rspec_report"
require_relative "../verify"

module AcceptanceProof
  class ProofRun
    def self.call(proof, config, cache)
      spec = proof.fetch("spec")
      path = File.join(config.root, spec)
      raise "proposed spec is missing" unless File.file?(path)
      control = proof.fetch("known_bad")
      ref = control.fetch("ref")
      binary = Fixture.build(
        proof.fetch("executor"), ref, config.work, cache
      )
      result = RSpecReport.run(binary, spec, config.root, config.work)
      expected = control.fetch("expected")
      Verify.call(result, expected)
      [ref, result, expected]
    end
  end
end

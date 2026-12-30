require_relative "paths"
require_relative "expectations"

module AcceptanceProof
  module ManifestValidation
    def self.call(proof, seen)
      raise "proof entry must be a mapping" unless proof.is_a?(Hash)
      spec = ManifestPath.validate(
        proof.fetch("spec"), "spec/acceptance/"
      )
      raise "invalid RSpec spec path" unless spec.end_with?("_spec.rb")
      raise "duplicate proof for #{spec}" if seen.include?(spec)
      seen << spec
      description = proof.fetch("description")
      valid = description.is_a?(String) && !description.empty?
      raise "proof description is required" unless valid
      executor = proof.fetch("executor")
      repo = executor.fetch("repository")
      pattern = /\A[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+\z/
      raise "invalid fixture repository" unless repo.match?(pattern)
      build = executor.fetch("build")
      valid = build.is_a?(Array) && !build.empty?
      valid &&= build.all? { |value| value.is_a?(String) }
      raise "build must be a nonempty argument array" unless valid
      ManifestPath.validate(executor.fetch("binary"), "")
      packages = executor.fetch("system_packages", [])
      valid = packages.is_a?(Array)
      valid &&= packages.all? do |name|
        name.is_a?(String) &&
          name.match?(/\A[a-z0-9][a-z0-9+.-]*\z/)
      end
      raise "system_packages must be valid package names" unless valid
      ExpectedFailure.validate(proof.fetch("known_bad"))
    end
  end
end

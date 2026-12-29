require "yaml"
require_relative "manifest/validation"
require_relative "manifest/implementations"

module AcceptanceProof
  class Manifest
    def self.load(path)
      data = YAML.safe_load_file(path, aliases: false)
      valid = data.is_a?(Hash) && data["version"] == 1
      raise "unsupported proof manifest version" unless valid
      proofs = data.fetch("proofs")
      raise "proofs must be an array" unless proofs.is_a?(Array)
      seen = []
      proofs.each { |proof| ManifestValidation.call(proof, seen) }
      ImplementationManifest.validate(data.fetch("implementations", []))
      data
    end
  end
end

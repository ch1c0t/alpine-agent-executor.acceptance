require "yaml"
require_relative "manifest/validation"
require_relative "manifest/implementations"

module AcceptanceProof
  class Manifest
    VERSIONS = [1, 2].freeze

    def self.load(path)
      data = YAML.safe_load_file(path, aliases: false)
      version = data.is_a?(Hash) ? data["version"] : nil
      raise "unsupported proof manifest version" unless
        VERSIONS.include?(version)
      proofs = data.fetch("proofs")
      raise "proofs must be an array" unless proofs.is_a?(Array)
      seen = []
      proofs.each do |proof|
        ManifestValidation.call(proof, seen)
        ImplementationManifest.validate_proof(proof, version)
      end
      ImplementationManifest.validate_global(data, version)
      data
    end
  end
end

module AcceptanceProof
  class ImplementationManifest
    REPOSITORY = /\A[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+\z/
    def self.validate(entries, field = "implementation_prs")
      raise "#{field} must be an array" unless entries.is_a?(Array)
      raise "too many #{field}" if entries.size > 10
      seen = []
      entries.each do |entry|
        raise "#{field} entry must be a mapping" unless entry.is_a?(Hash)
        repo = entry.fetch("repository")
        valid = repo.is_a?(String) && repo.match?(REPOSITORY)
        raise "bad repository in #{field}" unless valid
        number = entry.fetch("pull_request")
        valid = number.is_a?(Integer) && number.positive?
        raise "invalid pull request in #{field}" unless valid
        key = [repo, number]
        raise "duplicate implementation PR" if seen.include?(key)
        seen << key
      end
    end
    def self.validate_proof(proof, version)
      if version == 2
        validate(proof.fetch("implementation_prs", []))
      elsif proof.key?("implementation_prs")
        raise "implementation_prs requires manifest version 2"
      end
    end
    def self.validate_global(data, version)
      entries = data["implementations"] || []
      return validate(entries, "legacy implementations") if version == 1
      raise "version 2 uses proof-level implementation_prs" if
        data.key?("implementations")
    end
  end
end

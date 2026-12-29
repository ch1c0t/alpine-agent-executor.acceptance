module AcceptanceProof
  class ImplementationManifest
    REPOSITORY = /\A[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+\z/

    def self.validate(entries)
      valid = entries.is_a?(Array)
      raise "implementations must be an array" unless valid
      raise "too many implementation PRs" if entries.length > 10
      seen = []
      entries.each do |entry|
        raise "implementation must be a mapping" unless entry.is_a?(Hash)
        repo = entry.fetch("repository")
        valid = repo.is_a?(String) && repo.match?(REPOSITORY)
        raise "bad implementation repository" unless valid
        number = entry.fetch("pull_request")
        valid = number.is_a?(Integer) && number.positive?
        raise "invalid implementation pull request" unless valid
        key = [repo, number]
        raise "duplicate implementation PR" if seen.include?(key)
        seen << key
      end
    end
  end
end

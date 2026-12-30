require_relative "manifest"
require_relative "links"
require_relative "reproduction"
require_relative "implementations"

module ProofComment
  class Evidence
    def self.call(repository, pr, run, state)
      head = pr.dig("head", "sha")
      manifest = Manifest.load(repository, head)
      lines = Links.call(repository, pr, run, manifest)
      if [:verified, :failed].include?(state)
        lines.concat(Reproduction.call(repository, pr, manifest))
      end
      extra = Implementations.call(manifest.fetch("implementations", []))
      (lines + extra).join("\n")
    rescue StandardError => error
      puts "::warning::Evidence links unavailable: #{error.message}"
      ""
    end
  end
end

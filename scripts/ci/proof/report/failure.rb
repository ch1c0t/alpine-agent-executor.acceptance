require "fileutils"

module AcceptanceProof
  class Report
    def self.failure(config, error)
      FileUtils.mkdir_p(File.dirname(config.comment))
      lines = [
        "<!-- acceptance-test-proofs -->",
        "## Acceptance test red-phase proof",
        "",
        "PR head: #{config.head}",
        "Red-phase result: FAILED",
        "",
        "The proof runner could not complete: #{error.message}"
      ]
      File.write(config.comment, lines.join("\n") + "\n")
    end
  end
end

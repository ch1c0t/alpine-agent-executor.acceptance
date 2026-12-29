require "fileutils"

module AcceptanceProof
  class Report
    def self.write(config, changed, entries, failures)
      lines = [
        "<!-- acceptance-test-proofs -->",
        "## Acceptance test red-phase proof",
        "",
        "PR head: #{config.head}",
        ""
      ]
      if changed.empty? && entries.empty? && failures.empty?
        lines << "No acceptance spec or shared RSpec"
        lines << "harness files changed."
        lines << "No red proof was required for this PR."
      else
        lines.concat(entries)
      end
      result = failures.empty? ? "Red-phase result: VERIFIED" :
        "Red-phase result: FAILED"
      lines << result
      failures.each { |failure| lines << "- #{failure}" }
      FileUtils.mkdir_p(File.dirname(config.comment))
      File.write(config.comment, lines.join("\n") + "\n")
    end
  end
end

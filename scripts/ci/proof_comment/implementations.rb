module ProofComment
  class Implementations
    def self.call(manifest)
      return legacy(manifest.fetch("implementations", [])) if
        manifest.fetch("version") == 1
      proofs = manifest.fetch("proofs").reject do |proof|
        proof.fetch("implementation_prs", []).empty?
      end
      return [] if proofs.empty?
      lines = ["", "## Implementation PRs by proof"]
      proofs.each { |proof| lines.concat(proof_lines(proof)) }
      lines << "These links are references, not GREEN evidence."
      lines
    end

    def self.proof_lines(proof)
      ["- #{proof.fetch("spec")}"] +
        proof.fetch("implementation_prs", []).map do |entry|
          "  - #{link(entry)}"
        end
    end

    def self.legacy(entries)
      return [] if entries.empty?
      ["", "## Legacy implementation PRs (manifest v1)"] +
        entries.map { |entry| "- #{link(entry)}" }
    end

    def self.link(entry)
      repo = entry.fetch("repository")
      number = entry.fetch("pull_request")
      url = "https://github.com/#{repo}/pull/#{number}"
      "[#{repo} PR ##{number}](#{url})"
    end
  end
end

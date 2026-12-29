module ProofComment
  class Implementations
    def self.call(entries)
      return [] if entries.empty?
      lines = ["", "## Implementation PRs"]
      entries.each do |entry|
        repo = entry.fetch("repository")
        number = entry.fetch("pull_request")
        url = "https://github.com/#{repo}/pull/#{number}"
        lines << "- [#{repo} PR ##{number}](#{url})"
        lines << "  GREEN proof comment is published there."
      end
      lines
    end
  end
end

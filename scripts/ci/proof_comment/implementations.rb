module ProofComment
  class Implementations
    def self.call(entries)
      return [] if entries.empty?
      lines = ["", "## Implementation PRs",
        "GREEN results are verified independently; this RED report",
        "makes no claim about implementation status."]
      entries.each do |entry|
        repo = entry.fetch("repository")
        number = entry.fetch("pull_request")
        url = "https://github.com/#{repo}/pull/#{number}"
        lines << "- [#{repo} PR ##{number}](#{url})"
        lines << "  See that PR for its independent GREEN result."
      end
      lines
    end
  end
end

require_relative "../github_api"

module ProofComment
  class Comment
    MARKER = "<!-- acceptance-red-proof -->"
    LEGACY_MARKER = "<!-- acceptance-test-proofs -->"

    def self.upsert(repository, number, body, marker: MARKER)
      path = "/repos/#{repository}/issues/#{number}/comments"
      comments = GitHubAPI.paginate(path)
      tags = marker == MARKER ? [marker, LEGACY_MARKER] : [marker]
      existing = comments.find do |item|
        item.dig("user", "type") == "Bot" &&
          tags.any? { |tag| item.fetch("body", "").include?(tag) }
      end
      if existing
        id = existing.fetch("id")
        edit = "/repos/#{repository}/issues/comments/#{id}"
        GitHubAPI.request(:patch, edit, { body: body })
      else
        GitHubAPI.request(:post, path, { body: body })
      end
    end
  end
end

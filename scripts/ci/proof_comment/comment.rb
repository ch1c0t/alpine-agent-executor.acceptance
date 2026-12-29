require_relative "../github_api"

module ProofComment
  class Comment
    MARKER = "<!-- acceptance-test-proofs -->"

    def self.upsert(repository, number, body)
      path = "/repos/#{repository}/issues/#{number}/comments"
      comments = GitHubAPI.paginate(path)
      existing = comments.find do |item|
        item.dig("user", "type") == "Bot" &&
          item.fetch("body", "").include?(MARKER)
      end
      if existing
        comment_id = existing.fetch("id")
        edit = "/repos/#{repository}/issues/comments/#{comment_id}"
        GitHubAPI.request(:patch, edit, { body: body })
      else
        GitHubAPI.request(:post, path, { body: body })
      end
    end
  end
end

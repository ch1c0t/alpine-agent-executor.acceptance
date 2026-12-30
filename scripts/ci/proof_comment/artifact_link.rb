require_relative "../github_api"

module ProofComment
  class ArtifactLink
    NAME = "acceptance-test-proof-comment"

    def self.call(repository, id, base, run)
      path = "/repos/#{repository}/actions/runs/#{id}/artifacts"
      items = GitHubAPI.request(:get, path).fetch("artifacts")
      artifact = items.find do |item|
        item["name"] == NAME && !item["expired"]
      end
      return fallback(run) unless artifact
      url = "#{base}/artifacts/#{artifact.fetch("id")}"
      "- Proof report: [download artifact](#{url})"
    rescue StandardError => error
      warn "::warning::Proof artifact link unavailable: #{error.message}"
      fallback(run)
    end

    def self.fallback(run)
      url = "#{run.fetch("html_url")}#artifacts"
      "- Proof report: [view run artifacts](#{url})"
    end
  end
end

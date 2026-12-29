require_relative "../../github_api"

module ProofComment
  class MetadataArtifacts
    def self.found?(repository, run_id)
      path = "/repos/#{repository}/actions/runs/#{run_id}/artifacts"
      items = GitHubAPI.paginate(path, key: "artifacts")
      items.any? do |item|
        item["name"] == "acceptance-test-proof-comment" &&
          !item["expired"]
      end
    end
  end
end

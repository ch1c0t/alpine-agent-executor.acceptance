require_relative "../github_api"

module GreenProofComment
  class Artifact
    def self.url(repository, run)
      path = "/repos/#{repository}/actions/runs/#{run["id"]}/artifacts"
      items = GitHubAPI.paginate(path, key: "artifacts")
      found = items.any? do |item|
        item["name"] == "acceptance.rspec-report" && !item["expired"]
      end
      "#{run["html_url"]}#artifacts" if found
    end
  end
end

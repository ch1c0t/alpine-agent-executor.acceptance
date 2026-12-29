require "base64"
require "yaml"
require_relative "../github_api"

module ProofComment
  class Manifest
    def self.load(repository, head)
      path = "/repos/#{repository}/contents/"
      path += ".github/acceptance-proofs.yml?ref=#{head}"
      data = GitHubAPI.request(:get, path)
      content = Base64.decode64(data.fetch("content"))
      YAML.safe_load(content, aliases: false)
    end
  end
end

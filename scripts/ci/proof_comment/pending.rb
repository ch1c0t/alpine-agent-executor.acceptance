require "json"
require_relative "../github_api"
require_relative "paths"
require_relative "labels"

module ProofComment
  class Pending
    def call
      event = JSON.parse(File.read(ENV.fetch("GITHUB_EVENT_PATH")))
      pull = event.fetch("pull_request")
      repo = ENV.fetch("GITHUB_REPOSITORY")
      number = pull.fetch("number")
      path = "/repos/#{repo}/pulls/#{number}"
      current = GitHubAPI.request(:get, path)
      return unless current.dig("head", "sha") == pull.dig("head", "sha")
      files = GitHubAPI.paginate("#{path}/files")
      paths = files.map { |file| file.fetch("filename") }
      state = Paths.required?(paths) ? :pending : :not_required
      Labels.apply(repo, number, state)
    end
  end
end

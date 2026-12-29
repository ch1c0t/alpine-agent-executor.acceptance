require "json"
require_relative "../github_api"
require_relative "paths"
require_relative "labels"

module ProofComment
  class Pending
    def call
      event = JSON.parse(File.read(ENV.fetch("GITHUB_EVENT_PATH")))
      run = event["workflow_run"]
      pull = pull_request(event)
      return unless pull
      return if run && run["head_sha"] != pull.dig("head", "sha")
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

    private

    def pull_request(event)
      return event["pull_request"] if event["pull_request"]
      pulls = event.dig("workflow_run", "pull_requests") || []
      pulls.one? ? pulls.first : nil
    end
  end
end

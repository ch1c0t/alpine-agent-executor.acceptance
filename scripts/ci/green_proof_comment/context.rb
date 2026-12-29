require "json"
require_relative "../github_api"

module GreenProofComment
  class Context
    def self.call(repository)
      event = JSON.parse(File.read(ENV.fetch("GITHUB_EVENT_PATH")))
      payload = event["pull_request"]
      return unless payload
      number = payload.fetch("number")
      path = "/repos/#{repository}/pulls/#{number}"
      pr = GitHubAPI.request(:get, path)
      head = pr.dig("head", "sha")
      return unless head == payload.dig("head", "sha")
      run_id = ENV.fetch("GITHUB_RUN_ID")
      path = "/repos/#{repository}/actions/runs/#{run_id}"
      run = GitHubAPI.request(:get, path)
      return unless run["event"] == "pull_request"
      return unless run["head_sha"] == head
      [pr, run]
    end
  end
end

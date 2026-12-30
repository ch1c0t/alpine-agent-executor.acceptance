require "json"
require_relative "../github_api"
require_relative "phase"
require_relative "labels"

module ProofComment
  class Publisher
    def call
      event = JSON.parse(File.read(ENV.fetch("GITHUB_EVENT_PATH")))
      run = event.fetch("workflow_run")
      prs = run.fetch("pull_requests", [])
      return unless prs.one?
      repo = ENV.fetch("GITHUB_REPOSITORY")
      number = prs.first.fetch("number")
      path = "/repos/#{repo}/pulls/#{number}"
      pr = GitHubAPI.request(:get, path)
      return unless pr.dig("head", "sha") == run.fetch("head_sha")
      state = Phase.call(run, number, read_report)
      Labels.apply(repo, number, state)
    end

    private

    def read_report
      path = ENV.fetch("PROOF_REPORT_PATH")
      return File.read(path) if File.file?(path)
      "The RED proof report was not published."
    end
  end
end

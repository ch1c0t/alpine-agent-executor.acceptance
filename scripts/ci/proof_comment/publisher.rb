require "json"
require_relative "../github_api"
require_relative "phase"
require_relative "labels"
require_relative "body"
require_relative "comment"
require_relative "evidence"

module ProofComment
  class Publisher
    def call
      event = JSON.parse(File.read(ENV.fetch("GITHUB_EVENT_PATH")))
      run = event.fetch("workflow_run")
      repo = ENV.fetch("GITHUB_REPOSITORY")
      number = Integer(ENV.fetch("PROOF_PR_NUMBER"), 10)
      path = "/repos/#{repo}/pulls/#{number}"
      pr = GitHubAPI.request(:get, path)
      return unless pr.dig("head", "sha") == run.fetch("head_sha")
      report = read_report
      state = Phase.call(run, number, report)
      Labels.apply(repo, number, state)
      body = Body.call(report, run, state, repo)
      links = Evidence.call(repo, pr, run, state)
      content = body + "\n\n" + links
      Comment.upsert(repo, number, content)
    end
    private

    def read_report
      path = ENV.fetch("PROOF_REPORT_PATH")
      return File.binread(path).force_encoding("UTF-8").scrub if
        File.file?(path)
      "The CI run did not publish a proof report."
    end
  end
end

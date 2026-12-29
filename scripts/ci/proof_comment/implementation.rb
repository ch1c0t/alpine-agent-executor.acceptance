require_relative "../github_api"
require_relative "workflow"

module ProofComment
  class Implementation
    def initialize(entry)
      @repository = entry.fetch("repository")
      @number = entry.fetch("pull_request")
    end

    def call
      path = "/repos/#{@repository}/pulls/#{@number}"
      pr = GitHubAPI.request(:get, path)
      head = pr.dig("head", "sha")
      workflow = Workflow.call(@repository, head)
      return missing unless workflow
      run = matching_run(head, workflow, pr)
      return missing unless run
      result(run, pr, head, workflow)
    rescue StandardError => error
      ["- #{@repository} PR ##{@number}: unavailable (#{error.class})."]
    end

    private

    def missing
      ["- #{@repository} PR ##{@number}: no GREEN run pinned to suite."]
    end
  end
end

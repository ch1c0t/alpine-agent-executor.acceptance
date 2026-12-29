require "json"
require_relative "../github_api"
require_relative "metadata/artifacts"

module ProofComment
  class Metadata
    def call
      event = JSON.parse(File.read(ENV.fetch("GITHUB_EVENT_PATH")))
      run = event.fetch("workflow_run")
      prs = run.fetch("pull_requests", [])
      return skip unless prs.one?
      number = prs.first.fetch("number")
      repo = ENV.fetch("GITHUB_REPOSITORY")
      path = "/repos/#{repo}/pulls/#{number}"
      pr = GitHubAPI.request(:get, path)
      return skip unless pr.dig("head", "sha") == run.fetch("head_sha")
      found = MetadataArtifacts.found?(repo, run.fetch("id"))
      output("skip", "false")
      output("pr_number", number)
      output("artifact_found", found)
    end
    private
    def output(name, value)
      File.open(ENV.fetch("GITHUB_OUTPUT"), "a") do |file|
        file.puts("#{name}=#{value}")
      end
    end
    def skip
      output("skip", "true")
      puts "::notice::Skipping stale or ambiguous workflow run."
    end
  end
end

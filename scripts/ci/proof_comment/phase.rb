require_relative "../github_api"
require_relative "paths"

module ProofComment
  class Phase
    def self.call(run, number, report)
      repo = ENV.fetch("GITHUB_REPOSITORY")
      path = "/repos/#{repo}/pulls/#{number}/files"
      files = GitHubAPI.paginate(path)
      paths = files.map { |file| file.fetch("filename") }
      return :unverified if Paths.untrusted?(paths)
      return :not_required unless Paths.required?(paths)
      return :failed unless run["event"] == "pull_request"
      return :failed unless run["conclusion"] == "success"
      return :failed unless run.dig("repository", "full_name") == repo
      head = run["head_sha"]
      return :failed unless head.is_a?(String) && report.is_a?(String)
      return :failed unless report.include?("PR head: #{head}")
      return :failed unless report.include?("Red-phase result: VERIFIED")
      path = "/repos/#{repo}/actions/runs/#{run.fetch("id")}/jobs"
      jobs = GitHubAPI.paginate(path, key: "jobs")
      proof = jobs.find do |job|
        job["name"] == "red-proof / Acceptance RED"
      end
      proof && proof["conclusion"] == "success" ? :verified : :failed
    end
  end
end

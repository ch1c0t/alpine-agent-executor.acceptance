require_relative "../github_api"
require_relative "paths"

module ProofComment
  class Phase
    def self.call(run, number, report)
      repo = ENV.fetch("GITHUB_REPOSITORY")
      path = "/repos/#{repo}/pulls/#{number}/files"
      files = GitHubAPI.paginate(path)
      paths = files.map { |file| file.fetch("filename") }
      return :not_required unless Paths.required?(paths)
      return :unverified if Paths.untrusted?(paths)
      return :failed unless publisher_succeeded?
      return :failed unless run["conclusion"] == "success"
      head = run.fetch("head_sha")
      token = "Head: " + 96.chr + head + 96.chr
      return :failed unless report.include?(token)
      return :failed unless report.include?("**VERIFIED**")
      path = "/repos/#{repo}/actions/runs/#{run.fetch("id")}/jobs"
      jobs = GitHubAPI.paginate(path, key: "jobs")
      proof = jobs.find { |job| job["name"].end_with?("Acceptance RED") }
      proof && proof["conclusion"] == "success" ? :verified : :failed
    end

    def self.publisher_succeeded?
      ENV.fetch("PROOF_PUBLISHER_RESULT", "success") == "success"
    end
  end
end

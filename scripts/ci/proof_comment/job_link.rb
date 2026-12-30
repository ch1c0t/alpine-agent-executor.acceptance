require_relative "../github_api"

module ProofComment
  class JobLink
    def self.call(repository, id, base)
      path = "/repos/#{repository}/actions/runs/#{id}/jobs"
      jobs = GitHubAPI.paginate(path, key: "jobs")
      proof = jobs.find do |job|
        job["name"].end_with?("Acceptance RED")
      end
      return unless proof
      url = "#{base}/job/#{proof.fetch("id")}"
      "- RED job: [#{proof.fetch("name")}](#{url})"
    rescue StandardError => error
      warn "::warning::RED job link unavailable: #{error.message}"
      nil
    end
  end
end

require_relative "job_link"
require_relative "artifact_link"

module ProofComment
  class RunLinks
    def self.call(repository, run)
      id = run.fetch("id")
      base = "https://github.com/#{repository}/actions/runs/#{id}"
      [JobLink.call(repository, id, base),
        ArtifactLink.call(repository, id, base, run)].compact
    end
  end
end

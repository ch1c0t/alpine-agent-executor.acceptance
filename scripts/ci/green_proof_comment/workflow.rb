module GreenProofComment
  class Workflow
    SUFFIX = ".github/workflows/acceptance.yml"

    def self.ref(run)
      item = run.fetch("referenced_workflows", []).find do |entry|
        entry.fetch("path", "").end_with?(SUFFIX)
      end
      sha = item && item["sha"]
      sha if sha&.match?(/\A[0-9a-f]{40}\z/)
    end
  end
end

module GreenProofComment
  class Status
    SHA = /\A(?:[0-9a-f]{40}|[0-9a-f]{64})\z/

    def self.call(report, suite, workflow, test, job, artifact)
      summary = report.fetch("summary", {})
      count = summary["example_count"]
      failures = summary["failure_count"]
      return "FAILED" if test == "failure" ||
        (failures.is_a?(Integer) && failures.positive?)
      valid = suite.is_a?(String) && SHA.match?(suite)
      valid &&= workflow.is_a?(String) && SHA.match?(workflow)
      valid &&= artifact.is_a?(String) && !artifact.empty?
      valid &&= test == "success" && job == "success"
      valid &&= count.is_a?(Integer) && count.positive? && failures == 0
      valid ? "PASSED" : "UNVERIFIED"
    end
  end
end

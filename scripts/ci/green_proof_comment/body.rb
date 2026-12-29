module GreenProofComment
  class Body
    MARKER = "<!-- acceptance-green-proof -->"
    SUITE = "ch1c0t/alpine-agent-executor.acceptance"
    def self.call(repo, pr, run, report, suite, name, workflow,
      test_result, job_result, artifact)
      summary = report.fetch("summary", {})
      count = summary["example_count"]
      failures = summary["failure_count"]
      status = "UNVERIFIED"
      status = "FAILED" if test_result == "failure" ||
        (failures.is_a?(Integer) && failures.positive?)
      valid = suite.match?(/\A[0-9a-f]{40}\z/)
      status = "PASSED" if test_result == "success" &&
        job_result == "success" && workflow && valid &&
        count.is_a?(Integer) && failures == 0
      head = pr.dig("head", "sha")
      lines = [MARKER, "## Acceptance GREEN proof"]
      lines << "- Implementation: #{name}"
      link = "[##{pr["number"]}](#{pr["html_url"]})"
      lines << "- Pull request: #{link}"
      url = "https://github.com/#{repo}/commit/#{head}"
      lines << "- Commit: [#{head[0, 7]}](#{url})"
      url = "https://github.com/#{SUITE}/commit/#{suite}"
      lines << "- Acceptance suite: [#{suite[0, 7]}](#{url})"
      url = "https://github.com/#{SUITE}/commit/#{workflow}"
      pin = workflow ? "[#{workflow[0, 7]}](#{url})" : "unavailable"
      lines << "- Reusable workflow: #{pin}"
      link = "[##{run["run_number"]}](#{run["html_url"]})"
      lines << "- CI run: #{link}"
      lines << "- Result: **#{status}**."
      lines << "- RSpec report: [artifact](#{artifact})" if artifact
      lines.join("\n")
    end
  end
end

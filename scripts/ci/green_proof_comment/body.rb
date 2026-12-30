require_relative "status"
require_relative "reproduction"

module GreenProofComment
  class Body
    MARKER = "<!-- acceptance-green-proof -->"
    SUITE = "ch1c0t/alpine-agent-executor.acceptance"
    def self.call(repo, pr, run, report, suite, name, workflow,
      test_result, job_result, artifact)
      status = Status.call(report, suite, workflow, test_result,
        job_result, artifact)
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
      pin = Status::SHA.match?(workflow.to_s)
      pin = pin ? "[#{workflow[0, 7]}](#{url})" : "unavailable"
      lines << "- Reusable workflow: #{pin}"
      link = "[##{run["run_number"]}](#{run["html_url"]})"
      lines << "- CI run: #{link}"
      lines << "- Result: **#{status}**."
      lines << "- RSpec report: [artifact](#{artifact})" if
        artifact.is_a?(String) && !artifact.empty?
      lines.concat(Reproduction.call(repo, pr, suite))
      lines.join("\n")
    end
  end
end

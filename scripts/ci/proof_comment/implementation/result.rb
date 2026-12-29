module ProofComment
  class Implementation
    def result(run, pr, head, workflow)
      path = "/repos/#{@repository}/actions/runs/#{run["id"]}/jobs"
      jobs = GitHubAPI.paginate(path, key: "jobs")
      suffix = "Acceptance GREEN / #{workflow.name}"
      job = jobs.find { |item| item["name"].end_with?(suffix) }
      outcome = job ? job["conclusion"] : "unverified"
      pr_link = "[PR ##{@number}](#{pr["html_url"]})"
      lines = ["- #{workflow.name}: #{pr_link}"]
      head_url = "https://github.com/#{@repository}/commit/#{head}"
      lines << "  [head](#{head_url})"
      base = "https://github.com/ch1c0t/alpine-agent-executor.acceptance"
      suite_url = "#{base}/commit/#{workflow.suite_ref}"
      suite = "[suite #{workflow.suite_ref[0, 7]}](#{suite_url})"
      lines << "  #{suite}"
      run_link = "[CI run](#{run["html_url"]})"
      lines << "  #{run_link}"
      if report_available?(run)
        artifact = "#{run["html_url"]}#artifacts"
        lines << "  [RSpec report](#{artifact})"
      end
      lines << "  Result: **#{outcome}**."
      lines
    end
  end
end

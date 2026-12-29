module ProofComment
  class Body
    STATUS = {
      not_required: "NOT REQUIRED",
      verified: "VERIFIED",
      failed: "FAILED",
      unverified: "UNVERIFIED"
    }.freeze

    def self.call(report, run, state, repository)
      run_number = run.fetch("run_number")
      url = run.fetch("html_url")
      head = run.fetch("head_sha")
      commit = "https://github.com/#{repository}/commit/#{head}"
      [
        report.rstrip,
        "",
        "## Phase status",
        "- RED: #{STATUS.fetch(state)}.",
        "- Evidence: CI run [##{run_number}](#{url}).",
        "  Commit SHA: [#{head[0, 7]}](#{commit}).",
        "- See evidence links below.",
        "",
        "---",
        "CI conclusion: #{run["conclusion"]}."
      ].join("\n")
    end
  end
end

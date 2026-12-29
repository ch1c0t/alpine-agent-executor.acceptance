module ProofComment
  class Body
    STATUS = {
      not_required: "NOT REQUIRED",
      verified: "VERIFIED",
      failed: "FAILED",
      unverified: "UNVERIFIED"
    }.freeze

    def self.call(report, run, state)
      run_number = run.fetch("run_number")
      url = run.fetch("html_url")
      head = run.fetch("head_sha")
      [
        report.rstrip,
        "",
        "## Phase status",
        "- RED: #{STATUS.fetch(state)}.",
        "- Evidence: CI run [##{run_number}](#{url}).",
        "  Commit SHA: #{head}.",
        "- GREEN is reported on implementation PR checks.",
        "  Pin one immutable suite SHA in workflow and suite-ref.",
        "",
        "---",
        "CI conclusion: #{run["conclusion"]}."
      ].join("\n")
    end
  end
end

module ProofComment
  class Body
    STATUS = {
      not_required: "NOT REQUIRED",
      verified: "VERIFIED",
      failed: "FAILED",
      unverified: "UNVERIFIED"
    }.freeze
    MEANING = {
      not_required: "No acceptance spec or shared harness changed.",
      verified: "The test failed on known-bad as expected. CI passed " \
        "because the verifier confirmed expected RSpec exit, counts, " \
        "and details.",
      failed: "The proof did not match its registered expectations.",
      unverified: "Proof machinery changed; this run cannot establish " \
        "a trusted RED result."
    }.freeze
    def self.call(report, run, state, repository)
      head = run.fetch("head_sha")
      commit = "https://github.com/#{repository}/commit/#{head}"
      [
        report.rstrip,
        "",
        "## Interpretation",
        MEANING.fetch(state),
        "",
        "## Phase status",
        "- RED proof: #{STATUS.fetch(state)}.",
        "- CI workflow: #{run["conclusion"]}.",
        "- Tested commit: [#{head[0, 7]}](#{commit})."
      ].join("\n")
    end
  end
end

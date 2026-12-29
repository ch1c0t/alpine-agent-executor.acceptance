module ProofComment
  class Links
    def self.call(repository, pr, run, manifest)
      base = "https://github.com/#{repository}"
      head = pr.dig("head", "sha")
      snapshot = pr["merge_commit_sha"]
      lines = ["## Evidence links"]
      pr_link = "[PR ##{pr["number"]}](#{pr["html_url"]})"
      lines << "- Proposal: #{pr_link}"
      head_url = "#{base}/commit/#{head}"
      lines << "- Proposed head: [#{head[0, 7]}](#{head_url})"
      red_link = "[##{run["run_number"]}](#{run["html_url"]})"
      lines << "- RED run: #{red_link}"
      artifacts = "#{run["html_url"]}#artifacts"
      lines << "- RED artifact: [proof report](#{artifacts})"
      if snapshot
        url = "#{base}/commit/#{snapshot}"
        label = "[#{snapshot[0, 7]}](#{url})"
        lines << "- Proposal merge snapshot: #{label}"
      end
      lines << ""
      lines << "## Specs and known-bad baselines"
      manifest.fetch("proofs").each do |proof|
        spec = proof.fetch("spec")
        fixture = proof.fetch("executor").fetch("repository")
        ref = proof.fetch("known_bad").fetch("ref")
        url = "#{base}/blob/#{head}/#{spec}"
        lines << "- [#{spec}](#{url})"
        url = "https://github.com/#{fixture}/commit/#{ref}"
        lines << "  Known-bad: [#{ref[0, 7]}](#{url})"
      end
      lines
    end
  end
end

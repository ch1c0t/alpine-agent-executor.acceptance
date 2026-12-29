module ProofComment
  class Implementation
    def matching_run(head, workflow, pr)
      path = "/repos/#{@repository}/actions/runs?head_sha=#{head}"
      runs = GitHubAPI.paginate(path, key: "workflow_runs")
      runs.select do |run|
        run["head_sha"] == head && run["status"] == "completed" &&
          run["path"] == ".github/workflows/ci.yml" &&
          associated?(run, head, pr) && workflow.matches?(run)
      end.max_by { |run| run.fetch("created_at") }
    end

    def associated?(run, head, pr)
      run.fetch("pull_requests", []).any? do |item|
        item["number"] == pr["number"] &&
          item.dig("head", "sha") == head
      end
    end

    def report_available?(run)
      path = "/repos/#{@repository}/actions/runs/#{run["id"]}/artifacts"
      items = GitHubAPI.paginate(path, key: "artifacts")
      items.any? do |item|
        item["name"] == "acceptance.rspec-report" && !item["expired"]
      end
    end
  end
end

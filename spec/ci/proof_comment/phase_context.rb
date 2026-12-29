module PhaseContext
  def classify(paths, jobs = [], event = "pull_request",
    report_head = "a" * 40)
    run = { "id" => 10, "event" => event, "conclusion" => "success",
      "head_sha" => "a" * 40,
      "repository" => { "full_name" => "owner/repo" } }
    report = "PR head: #{report_head}\nRed-phase result: VERIFIED"
    allow(ENV).to receive(:fetch).with("GITHUB_REPOSITORY").
      and_return("owner/repo")
    root = "/repos/owner/repo"
    allow(GitHubAPI).to receive(:paginate).with("#{root}/pulls/9/files").
      and_return(paths.map { |path| { "filename" => path } })
    allow(GitHubAPI).to receive(:paginate).with(
      "#{root}/actions/runs/10/jobs", key: "jobs"
    ).and_return(jobs)
    described_class.call(run, 9, report)
  end
end

require "json"
require_relative "github_api"

def write_output(name, value)
  File.open(ENV.fetch("GITHUB_OUTPUT"), "a") do |file|
    file.puts("#{name}=#{value}")
  end
end

event = JSON.parse(File.read(ENV.fetch("GITHUB_EVENT_PATH")))
run = event.fetch("workflow_run")
pull_requests = run.fetch("pull_requests", [])

unless pull_requests.length == 1
  write_output("skip", "true")
  puts "::notice::Expected exactly one pull request for this CI run."
  exit
end

repository = ENV.fetch("GITHUB_REPOSITORY")
pull_number = pull_requests.first.fetch("number")
pr = GitHubAPI.request(
  :get, "/repos/#{repository}/pulls/#{pull_number}"
)

unless pr.dig("head", "sha") == run.fetch("head_sha")
  write_output("skip", "true")
  puts "::notice::Skipping stale CI run for an older PR head."
  exit
end

artifacts = GitHubAPI.paginate(
  "/repos/#{repository}/actions/runs/#{run.fetch("id")}/artifacts",
  key: "artifacts"
)
found = artifacts.any? do |artifact|
  artifact["name"] == "acceptance-test-proof-comment" &&
    !artifact["expired"]
end

write_output("skip", "false")
write_output("pr_number", pull_number)
write_output("artifact_found", found ? "true" : "false")

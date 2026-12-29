require "json"
require_relative "github_api"

MARKER = "<!-- acceptance-test-proofs -->"

event = JSON.parse(File.read(ENV.fetch("GITHUB_EVENT_PATH")))
run = event.fetch("workflow_run")
repository = ENV.fetch("GITHUB_REPOSITORY")
pull_number = Integer(ENV.fetch("PROOF_PR_NUMBER"), 10)
report_path = ENV.fetch("PROOF_REPORT_PATH")

report = if File.file?(report_path)
  File.binread(report_path).force_encoding(Encoding::UTF_8).scrub
else
  "#{MARKER}\n\nThe CI run did not publish a proof report. " \
    "Check the originating CI run for setup or artifact-upload failures."
end

body = report.include?(MARKER) ? report : "#{MARKER}\n\n#{report}"
footer = [
  "",
  "---",
  "CI run: [##{run.fetch("run_number")}]",
  "(#{run.fetch("html_url")}) — #{run["conclusion"]}."
].join(" ")
body = "#{body}\n\n#{footer}"

if body.length > 60_000
  body = "#{body[0, 59_000]}\n\n[Comment truncated.]"
end

comments = GitHubAPI.paginate(
  "/repos/#{repository}/issues/#{pull_number}/comments"
)
existing = comments.find do |comment|
  comment.dig("user", "type") == "Bot" &&
    comment.fetch("body", "").include?(MARKER)
end

if existing
  GitHubAPI.request(
    :patch,
    "/repos/#{repository}/issues/comments/#{existing.fetch("id")}",
    body: { body: body }
  )
  puts "Updated acceptance proof comment."
else
  GitHubAPI.request(
    :post,
    "/repos/#{repository}/issues/#{pull_number}/comments",
    body: { body: body }
  )
  puts "Created acceptance proof comment."
end

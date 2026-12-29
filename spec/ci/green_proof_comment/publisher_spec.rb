require "json"
require_relative "../../../scripts/ci/green_proof_comment/publisher"

RSpec.describe GreenProofComment::Publisher do
  it "ignores a run whose pull request head is stale" do
    event = { "pull_request" => { "number" => 3,
      "head" => { "sha" => "old" } } }
    allow(File).to receive(:read).and_return(JSON.generate(event))
    allow(ENV).to receive(:fetch).and_call_original
    allow(ENV).to receive(:fetch).with("GITHUB_EVENT_PATH").and_return(
      "event"
    )
    allow(ENV).to receive(:fetch).with("GITHUB_REPOSITORY").and_return(
      "owner/repo"
    )
    expect(GitHubAPI).to receive(:request).with(
      :get, "/repos/owner/repo/pulls/3"
    ).and_return({ "head" => { "sha" => "new" } })
    described_class.new.call
  end
end

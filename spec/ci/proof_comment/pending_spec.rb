require_relative "../../spec_helper"
require_relative "../../../scripts/ci/proof_comment/pending"

RSpec.describe ProofComment::Pending do
  it "marks workflow_run pull requests pending" do
    event = {
      "workflow_run" => {
        "head_sha" => "head-sha",
        "pull_requests" => [{
          "number" => 9,
          "head" => { "sha" => "head-sha" }
        }]
      }
    }
    allow(ENV).to receive(:fetch).and_call_original
    allow(ENV).to receive(:fetch).with(
      "GITHUB_EVENT_PATH"
    ).and_return("event.json")
    allow(ENV).to receive(:fetch).with(
      "GITHUB_REPOSITORY"
    ).and_return("owner/repo")
    allow(File).to receive(:read).and_return(JSON.generate(event))
    expect(GitHubAPI).to receive(:request).with(
      :get, "/repos/owner/repo/pulls/9"
    ).and_return({ "head" => { "sha" => "head-sha" } })
    expect(GitHubAPI).to receive(:paginate).with(
      "/repos/owner/repo/pulls/9/files"
    ).and_return([{
      "filename" => "spec/acceptance/probe_spec.rb"
    }])
    expect(Labels).to receive(:apply).with(
      "owner/repo", 9, :pending
    )
    described_class.new.call
  end
end

require_relative "../github_api"
require_relative "../proof_comment/comment"
require_relative "context"
require_relative "workflow"
require_relative "artifact"
require_relative "report"
require_relative "body"

module GreenProofComment
  class Publisher
    def call
      repo = ENV.fetch("GITHUB_REPOSITORY")
      context = Context.call(repo)
      return unless context
      pr, run = context
      name = ENV.fetch("GREEN_IMPLEMENTATION")
      report = Report.read
      workflow = Workflow.ref(run, ENV["GREEN_PUBLISHER_REF"])
      artifact = Artifact.url(repo, run)
      test_result = ENV["GREEN_TEST_RESULT"]
      job_result = ENV["GREEN_JOB_RESULT"]
      suite = ENV.fetch("GREEN_SUITE_REF")
      body = Body.call(repo, pr, run, report, suite, name,
        workflow, test_result, job_result, artifact)
      ProofComment::Comment.upsert(
        repo, pr.fetch("number"), body, marker: Body::MARKER
      )
    end
  end
end

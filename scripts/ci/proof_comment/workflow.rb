require "base64"
require "yaml"
require_relative "../github_api"
module ProofComment
  class Workflow
    PATH = "ch1c0t/alpine-agent-executor.acceptance/"
    attr_reader :name, :suite_ref
    def self.call(repository, head)
      path = "/repos/#{repository}/contents/.github/workflows/ci.yml"
      data = GitHubAPI.request(:get, "#{path}?ref=#{head}")
      yaml = YAML.safe_load(Base64.decode64(data.fetch("content")))
      target = PATH + ".github/workflows/acceptance.yml@"
      job = yaml.fetch("jobs").values.find do |item|
        item["uses"].to_s.include?(target)
      end
      return unless job
      ref = job.fetch("uses").split("@").last
      suite = job.dig("with", "suite-ref")
      valid = [ref, suite].all? { |sha| sha.match?(/\A[0-9a-f]{40}\z/) }
      return unless valid
      name = job.dig("with", "implementation")
      return unless name.is_a?(String) && !name.empty?
      new(ref, name, suite)
    rescue StandardError
      nil
    end
    def initialize(ref, name, suite)
      @ref, @name, @suite_ref = ref, name, suite
    end
    def matches?(run)
      run.fetch("referenced_workflows", []).any? do |item|
        item["sha"] == @ref && item["path"].to_s.include?(PATH)
      end
    end
  end
end

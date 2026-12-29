module GreenProofComment
  class Workflow
    REPOSITORY = "ch1c0t/alpine-agent-executor.acceptance"
    PATH = "#{REPOSITORY}/.github/workflows/acceptance.yml"
    SHA = /\A(?:[0-9a-f]{40}|[0-9a-f]{64})\z/

    def self.ref(run, publisher_ref)
      return unless publisher_ref.is_a?(String) &&
        SHA.match?(publisher_ref)
      refs = run.fetch("referenced_workflows", [])
      return unless refs.is_a?(Array)
      matches = refs.select do |entry|
        entry.is_a?(Hash) && entry["sha"] == publisher_ref &&
          entry["path"] == "#{PATH}@#{publisher_ref}"
      end
      publisher_ref if matches.one?
    end
  end
end

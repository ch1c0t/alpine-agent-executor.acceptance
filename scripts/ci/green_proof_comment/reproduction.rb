module GreenProofComment
  class Reproduction
    SUITE = "ch1c0t/alpine-agent-executor.acceptance"
    SHA = /\A[0-9a-f]{40,64}\z/
    def self.call(_repo, pr, suite)
      head = pr.dig("head", "sha")
      number = pr.fetch("number")
      valid = [head, suite].all? do |sha|
        sha.is_a?(String) && SHA.match?(sha)
      end
      return [] unless valid && number.is_a?(Integer)
      [
        "",
        "## Reproduce locally",
        "Requires Ruby 4.1 and a locally built executor binary.",
        "First check out the implementation revision in this PR:",
        "~~~sh",
        "git clone https://github.com/#{_repo}.git implementation",
        "cd implementation",
        "git fetch origin refs/pull/#{number}/head",
        "git checkout --detach #{head}",
        "~~~",
        "Build using this repository's documented CI build steps.",
        "Then run the pinned acceptance suite against that binary:",
        "~~~sh",
        "git clone https://github.com/#{SUITE}.git acceptance-suite",
        "git -C acceptance-suite fetch origin #{suite}",
        "git -C acceptance-suite checkout --detach #{suite}",
        "cd acceptance-suite",
        "bundle install",
        "scripts/ci/run-acceptance.sh /absolute/path/to/executable",
        "~~~",
        "This replays the suite, not the implementation's CI build."
      ]
    end
  end
end

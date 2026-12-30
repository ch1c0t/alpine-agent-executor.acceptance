module ProofComment
  class Reproduction
    SHA = /\A[0-9a-f]{40,64}\z/
    def self.call(repository, pr, manifest)
      return [] if manifest.fetch("proofs").empty?
      base = pr.dig("base", "sha")
      head = pr.dig("head", "sha")
      number = pr["number"]
      valid = [base, head].all? do |sha|
        sha.is_a?(String) && SHA.match?(sha)
      end
      return [] unless valid && number.is_a?(Integer)
      [
        "",
        "## Reproduce locally",
        "Requires Ruby 4.1, Git, and a Debian/Ubuntu host.",
        "",
        "~~~sh",
        "git clone \\",
        "  https://github.com/#{repository}.git acceptance-suite",
        "cd acceptance-suite",
        "git fetch origin refs/pull/#{number}/head",
        "git checkout --detach #{head}",
        "bundle install",
        "scripts/ci/install-proof-dependencies.sh",
        "BASE_SHA=#{base} HEAD_SHA=#{head} \\",
        "  ruby scripts/ci/prove-acceptance-pr.rb",
        "cat build/acceptance-test-proofs.md",
        "~~~",
        "",
        "The runner rebuilds pinned known-bad fixtures and verifies",
        "the registered RSpec exit, counts, and failure diagnostics."
      ]
    end
  end
end

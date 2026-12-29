module ProofComment
  module Paths
    HARNESS = [
      ".github/acceptance-proofs.yml", ".rspec", "Gemfile",
      "Gemfile.lock", "spec/spec_helper.rb"
    ]

    def self.required?(paths)
      paths.any? do |path|
        path.start_with?("spec/acceptance/", "spec/support/") ||
          HARNESS.include?(path)
      end
    end

    def self.untrusted?(paths)
      prefixes = [
        ".github/workflows/", "scripts/ci/", "spec/support/", "spec/ci/"
      ]
      paths.any? do |path|
        HARNESS.include?(path) ||
          prefixes.any? { |prefix| path.start_with?(prefix) }
      end
    end
  end
end

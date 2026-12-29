module ProofComment
  module Paths
    def self.required?(paths)
      paths.any? do |path|
        path.start_with?("spec/acceptance/", "spec/support/") ||
          path == "spec/spec_helper.rb"
      end
    end

    def self.untrusted?(paths)
      prefixes = [
        ".github/workflows/", "scripts/ci/", "spec/support/"
      ]
      paths.any? do |path|
        path == "spec/spec_helper.rb" ||
          prefixes.any? { |prefix| path.start_with?(prefix) }
      end
    end
  end
end

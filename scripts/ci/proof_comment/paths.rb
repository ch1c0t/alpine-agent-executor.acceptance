module ProofComment
  module Paths
    def self.required?(paths)
      paths.any? do |path|
        path.start_with?("spec/acceptance/", "spec/support/") ||
          path == "spec/spec_helper.rb" || path == ".acceptance-kit.yml"
      end
    end

    def self.untrusted?(paths)
      prefixes = [".github/workflows/", "scripts/ci/"]
      paths.any? do |path|
        prefixes.any? { |prefix| path.start_with?(prefix) }
      end
    end
  end
end

module AcceptanceProof
  class Selection
    def self.call(paths, proofs)
      specs = paths.select do |path|
        path.match?(/\Aspec\/acceptance\/.+_spec\.rb\z/)
      end
      shared = paths.any? do |path|
        path.start_with?("spec/support/") ||
          path == "spec/spec_helper.rb" ||
          (path.start_with?("spec/acceptance/") && !specs.include?(path))
      end
      broad = shared || paths.include?(".github/acceptance-proofs.yml")
      selected = if broad
        proofs
      else
        proofs.select { |proof| specs.include?(proof.fetch("spec")) }
      end
      [selected, specs, shared]
    end
  end
end

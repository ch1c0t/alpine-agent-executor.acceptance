require_relative "config"
require_relative "changes"
require_relative "manifest"
require_relative "selection"
require_relative "execution"
require_relative "report"

module AcceptanceProof
  class Runner
    def call
      config = Config.new
      paths = Changes.call(config.root, config.base, config.head)
      manifest = Manifest.load(config.manifest)
      proofs = manifest.fetch("proofs")
      selected, changed, shared = Selection.call(paths, proofs)
      known = proofs.map { |proof| proof.fetch("spec") }
      missing = changed - known
      failures = missing.map do |spec|
        "No proof is registered: #{spec}."
      end
      failures << "Shared support changed without registered proofs." if
        shared && proofs.empty?
      entries, errors = Execution.new(config).call(selected)
      failures.concat(errors)
      Report.write(config, changed, entries, failures)
      exit(failures.empty? ? 0 : 1)
    rescue StandardError => error
      Report.failure(config, error) if config
      exit 1
    end
  end
end

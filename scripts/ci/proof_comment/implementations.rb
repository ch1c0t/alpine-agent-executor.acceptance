require_relative "implementation"
require_relative "implementation/runs"
require_relative "implementation/result"

module ProofComment
  class Implementations
    def self.call(entries)
      return [] if entries.empty?
      lines = ["", "## Implementation GREEN evidence"]
      entries.each do |entry|
        lines.concat(Implementation.new(entry).call)
      end
      lines
    end
  end
end

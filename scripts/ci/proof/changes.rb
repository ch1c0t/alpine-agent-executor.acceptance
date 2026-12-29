require "open3"

module AcceptanceProof
  class Changes
    def self.call(root, base, head)
      out, err, status = Open3.capture3(
        "git", "diff", "--name-only", base, head, chdir: root
      )
      raise "cannot inspect PR changes: #{err}" unless status.success?
      out.lines.map(&:strip).reject(&:empty?)
    end
  end
end

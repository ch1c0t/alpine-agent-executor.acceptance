require "open3"

module AcceptanceProof
  class Command
    def self.run(args, cwd:, env: {})
      out, err, status = Open3.capture3(env, *args, chdir: cwd)
      return [out, err, status] if status.success?
      tail = (out + err).lines.last(18).join
      raise "#{args.join(" ")} failed (#{status.exitstatus}):\n#{tail}"
    end
  end
end

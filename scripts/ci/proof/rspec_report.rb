require "json"
require "open3"

module AcceptanceProof
  class RSpecReport
    def self.run(binary, spec, root, work)
      name = spec.gsub(/[^A-Za-z0-9]+/, "-")
      report = File.join(work, "#{name}-known-bad.rspec.json")
      args = ["bundle", "exec", "rspec", "--format", "progress",
        "--format", "json", "--out", report, spec]
      env = { "ALPINE_AGENT_EXECUTOR" => binary }
      out, err, status = Open3.capture3(env, *args, chdir: root)
      parsed = File.file?(report) ? JSON.parse(File.read(report)) : {}
      {
        "exit_code" => status.exitstatus,
        "summary" => parsed["summary"],
        "examples" => parsed["examples"],
        "log" => (out + err).lines.last(12)
      }
    end
  end
end

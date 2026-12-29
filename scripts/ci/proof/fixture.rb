require "fileutils"
require_relative "command"

module AcceptanceProof
  class Fixture
    def self.build(executor, ref, work, cache)
      key = [executor.fetch("repository"), ref]
      return cache.fetch(key) if cache.key?(key)
      path = File.join(work, "#{key[0].tr("/", "-")}-#{ref[0, 12]}")
      FileUtils.mkdir_p(work)
      url = "https://github.com/#{key[0]}.git"
      Command.run(["git", "clone", "--no-checkout", url, path],
        cwd: work)
      Command.run(["git", "checkout", "--detach", ref], cwd: path)
      Command.run(executor.fetch("build"), cwd: path)
      binary = File.expand_path(executor.fetch("binary"), path)
      valid = File.file?(binary) && File.executable?(binary)
      raise "fixture binary is missing or not executable" unless valid
      cache[key] = binary
    end
  end
end

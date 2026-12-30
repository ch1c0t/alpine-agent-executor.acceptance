require "fileutils"
require "open3"
require "tmpdir"
require "yaml"

root = File.expand_path("../..", __dir__)
path = File.join(root, "scripts/ci/verifier-mutations.yml")
mutations = YAML.safe_load_file(path, aliases: false).fetch("mutations")
mutations.each do |mutation|
  Dir.mktmpdir do |work|
    %w[scripts spec].each do |dir|
      FileUtils.cp_r(File.join(root, dir), work)
    end
    %w[.rspec Gemfile Gemfile.lock].each do |file|
      FileUtils.cp(File.join(root, file), work)
    end
    target = File.join(work, mutation.fetch("path"))
    source = File.read(target)
    before = mutation.fetch("before")
    raise "mutation source mismatch" unless source.scan(before).one?
    File.write(target, source.sub(before, mutation.fetch("after")))
    args = ["bundle", "exec", "rspec", "--options", "/dev/null"]
    args.concat(mutation.fetch("specs"))
    output, status = Open3.capture2e(*args, chdir: work)
    killed = !status.success? &&
      output.match?(/[1-9]\d* examples?, [1-9]\d* failures?/)
    raise "mutant survived: #{mutation["name"]}\n#{output}" unless killed
    puts "Killed: #{mutation.fetch("name")}"
  end
end

#!/usr/bin/env ruby
require "fileutils"
require "json"
require "open3"
require "pathname"
require "yaml"

ROOT = File.expand_path("../..", __dir__)
MANIFEST = File.join(ROOT, ".github/acceptance-proofs.yml")
COMMENT = ENV.fetch("PROOF_COMMENT_PATH")
WORK = ENV.fetch("PROOF_WORK_DIR")
BASE = ENV.fetch("BASE_SHA")
HEAD = ENV.fetch("HEAD_SHA")

def command(args, cwd:, env: {})
  out, err, status = Open3.capture3(env, *args, chdir: cwd)
  return [out, err, status] if status.success?
  tail = (out + err).lines.last(18).join
  raise "#{args.join(' ')} failed (#{status.exitstatus}):\n#{tail}"
end

def changed_paths
  out, err, status = Open3.capture3(
    "git", "diff", "--name-only", BASE, HEAD, chdir: ROOT
  )
  raise "cannot inspect PR changes: #{err}" unless status.success?
  out.lines.map(&:strip).reject(&:empty?)
end

def validate_path(value, prefix)
  path = Pathname.new(value)
  raise "invalid proof path: #{value}" if path.absolute?
  raise "unsafe proof path: #{value}" if path.each_filename.include?("..")
  raise "proof path outside #{prefix}: #{value}" unless value.start_with?(prefix)
  value
end

def load_proofs
  data = YAML.safe_load_file(MANIFEST, aliases: false)
  raise "unsupported proof manifest version" unless data["version"] == 1
  proofs = data.fetch("proofs")
  raise "proof manifest contains no proof cases" unless proofs.is_a?(Array)
  seen = []
  proofs.each do |proof|
    spec = validate_path(proof.fetch("spec"), "spec/acceptance/")
    raise "not an RSpec spec path: #{spec}" unless spec.end_with?("_spec.rb")
    raise "duplicate proof for #{spec}" if seen.include?(spec)
    seen << spec
    executor = proof.fetch("executor")
    repo = executor.fetch("repository")
    raise "invalid fixture repository: #{repo}" unless
      repo.match?(/\A[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+\z/)
    build = executor.fetch("build")
    raise "build must be an argument array" unless
      build.is_a?(Array) && !build.empty? && build.all? { |v| v.is_a?(String) }
    binary = Pathname.new(executor.fetch("binary"))
    raise "unsafe fixture binary path" if binary.absolute? ||
      binary.each_filename.include?("..")
    control = proof.fetch("known_bad")
    ref = control.fetch("ref")
    raise "fixture refs must be immutable commit SHAs" unless
      ref.match?(/\A[0-9a-f]{40,64}\z/)
    expected = control.fetch("expected")
    raise "known-bad proof must expect failures" unless
      expected.fetch("exit_code") != 0 && expected.fetch("failure_count") > 0
  end
  proofs
end

def selected_proofs(paths, proofs)
  specs = paths.select { |path| path.match?(/\Aspec\/acceptance\/.+_spec\.rb\z/) }
  broad = paths.any? do |path|
    path.start_with?("spec/support/") ||
      path == "spec/spec_helper.rb" ||
      path == ".github/acceptance-proofs.yml" ||
      (path.start_with?("spec/acceptance/") && !specs.include?(path))
  end
  return [[], specs] if specs.empty? && !broad
  return [proofs, specs] if broad
  [proofs.select { |proof| specs.include?(proof.fetch("spec")) }, specs]
end

def build_fixture(executor, ref, cache)
  key = [executor.fetch("repository"), ref]
  return cache.fetch(key) if cache.key?(key)
  path = File.join(WORK, "#{key[0].tr('/', '-')}-#{ref[0, 12]}")
  FileUtils.mkdir_p(WORK)
  command(["git", "clone", "--no-checkout",
    "https://github.com/#{key[0]}.git", path], cwd: WORK)
  command(["git", "checkout", "--detach", ref], cwd: path)
  command(executor.fetch("build"), cwd: path)
  binary = File.expand_path(executor.fetch("binary"), path)
  raise "fixture binary missing or not executable: #{binary}" unless
    File.file?(binary) && File.executable?(binary)
  cache[key] = binary
end

def report_for(binary, spec)
  report = File.join(WORK, "#{spec.hash.abs}-known-bad.rspec.json")
  args = ["bundle", "exec", "rspec", "--format", "progress",
    "--format", "json", "--out", report, spec]
  out, err, status = Open3.capture3(
    {"ALPINE_AGENT_EXECUTOR" => binary}, *args, chdir: ROOT)
  parsed = File.file?(report) ? JSON.parse(File.read(report)) : nil
  {"exit_code" => status.exitstatus, "summary" => parsed && parsed.fetch("summary"),
    "examples" => parsed && parsed.fetch("examples"),
    "log" => (out + err).lines.last(12).join}
end

def verify_red(result, expected)
  raise "no valid RSpec JSON report" unless result["summary"]
  summary = result.fetch("summary")
  checks = {"exit_code" => result["exit_code"],
    "example_count" => summary.fetch("example_count"),
    "failure_count" => summary.fetch("failure_count")}
  %w[exit_code example_count failure_count].each do |key|
    wanted = expected.fetch(key)
    actual = checks.fetch(key)
    raise "expected #{key}=#{wanted}, got #{actual}" unless actual == wanted
  end
  messages = result.fetch("examples").filter_map do |example|
    example.dig("exception", "message")
  end
  expected.fetch("failure_contains", []).each do |fragment|
    raise "expected failure detail not found: #{fragment.inspect}" unless
      messages.any? { |message| message.include?(fragment) }
  end
end

def main
  paths = changed_paths
  proofs = load_proofs
  selected, changed_specs = selected_proofs(paths, proofs)
  lines = ["<!-- acceptance-test-proofs -->",
    "## Acceptance test red-phase proof", "", "PR head: #{HEAD}", ""]
  failures = []
  if selected.empty? && changed_specs.empty?
    lines << "No acceptance spec or shared RSpec harness files changed."
    lines << "No behavior-specific red proof was required for this PR."
  else
    missing = changed_specs - proofs.map { |proof| proof.fetch("spec") }
    missing.each { |spec| failures << "No proof case is registered for #{spec}." }
    if selected.empty? && failures.empty?
      failures << "Shared RSpec support changed, but no proof cases are registered."
    end
    cache = {}
    selected.each do |proof|
      spec = proof.fetch("spec")
      lines << "### #{spec}" << proof.fetch("description") << ""
      unless File.file?(File.join(ROOT, spec))
        failures << "Proposed spec is missing from the PR checkout: #{spec}"
        lines << "- FAIL: spec file is missing." << ""
        next
      end
      control = proof.fetch("known_bad")
      ref = control.fetch("ref")
      begin
        binary = build_fixture(proof.fetch("executor"), ref, cache)
        result = report_for(binary, spec)
        verify_red(result, control.fetch("expected"))
        summary = result.fetch("summary")
        lines << "- VERIFIED: expected failure on known-bad baseline " \
          "(#{ref}): exit #{result.fetch('exit_code')}, " \
          "#{summary.fetch('example_count')} examples, " \
          "#{summary.fetch('failure_count')} failures."
        control.fetch("expected").fetch("failure_contains", []).each do |part|
          lines << "  - Confirmed failure detail: #{part}"
        end
      rescue StandardError => error
        failures << "#{spec} / known-bad: #{error.message}"
        lines << "- FAIL: known-bad (#{ref}): #{error.message.lines.first.strip}"
      end
      lines << ""
    end
  end
  lines << (failures.empty? ? "Red-phase result: VERIFIED" : "Red-phase result: FAILED")
  unless failures.empty?
    lines << "" << "Problems:"
    failures.each { |failure| lines << "- #{failure}" }
  end
  FileUtils.mkdir_p(File.dirname(COMMENT))
  File.write(COMMENT, lines.join("\n") + "\n")
  exit(failures.empty? ? 0 : 1)
rescue StandardError => error
  FileUtils.mkdir_p(File.dirname(COMMENT))
  File.write(COMMENT, ["<!-- acceptance-test-proofs -->",
    "## Acceptance test red-phase proof", "", "Red-phase result: FAILED", "",
    "The proof runner could not complete: #{error.message}"].join("\n") + "\n")
  exit 1
end

main

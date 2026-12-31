require "yaml"

manifest = YAML.safe_load_file(ARGV.fetch(0), aliases: false)
revision = manifest.fetch("acceptance_kit").fetch("revision")
valid = revision.match?(/\A(?:[0-9a-f]{40}|[0-9a-f]{64})\z/)
abort "invalid Acceptance Kit revision" unless valid
format = revision.length == 64 ? "sha256" : "sha1"
puts "revision=#{revision}"
puts "object-format=#{format}"

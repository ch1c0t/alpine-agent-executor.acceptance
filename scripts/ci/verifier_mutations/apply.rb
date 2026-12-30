module VerifierMutation
  class Apply
    def self.call(path, mutation)
      lines = File.readlines(path)
      before = mutation.fetch("before").lines(chomp: true)
      indexes = lines.each_index.select do |index|
        lines[index].strip == before.first.strip
      end
      raise "mutation anchor ambiguous" unless indexes.one?
      index = indexes.first
      indent = lines[index][/^\s*/]
      old = before.map { |line| "#{indent}#{line}\n" }
      match = lines[index, old.size] == old
      raise "mutation source mismatch" unless match
      after = mutation.fetch("after").lines(chomp: true)
      lines[index, old.size] = after.map { |line| "#{indent}#{line}\n" }
      File.write(path, lines.join)
    end
  end
end

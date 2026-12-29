require "pathname"

module AcceptanceProof
  module ManifestPath
    def self.validate(value, prefix)
      raise "proof path must be a string" unless value.is_a?(String)
      raise "proof path must not be empty" if value.empty?
      path = Pathname.new(value)
      raise "absolute proof path" if path.absolute?
      unsafe = path.each_filename.include?("..")
      raise "unsafe path" if unsafe
      raise "outside #{prefix}" unless value.start_with?(prefix)
      value
    end
  end
end

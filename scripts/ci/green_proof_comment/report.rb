module GreenProofComment
  class Report
    def self.read
      {
        "summary" => {
          "example_count" => integer("GREEN_EXAMPLE_COUNT"),
          "failure_count" => integer("GREEN_FAILURE_COUNT")
        }
      }
    end

    def self.integer(name)
      value = ENV[name]
      Integer(value, 10) if value
    rescue ArgumentError
      nil
    end
  end
end

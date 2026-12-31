require "open3"
require "tempfile"

RSpec.describe "Acceptance Kit revision resolver" do
  def script
    path = "../../scripts/ci/acceptance-kit-revision.rb"
    File.expand_path(path, __dir__)
  end

  it "emits a SHA and its Git object format" do
    Tempfile.create do |file|
      file.write("acceptance_kit:\n  revision: #{'a' * 64}\n")
      file.flush
      out, error, status = Open3.capture3("ruby", script, file.path)
      expect(status.success?).to be(true), error
      result = "revision=#{'a' * 64}\nobject-format=sha256\n"
      expect(out).to eq(result)
    end
  end

  it "rejects a branch name" do
    Tempfile.create do |file|
      file.write("acceptance_kit:\n  revision: main\n")
      file.flush
      _, _, status = Open3.capture3("ruby", script, file.path)
      expect(status.success?).to be(false)
    end
  end
end

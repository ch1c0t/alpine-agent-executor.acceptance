require "tempfile"
require_relative "../../../scripts/ci/proof/manifest"

RSpec.describe AcceptanceProof::Manifest do
  def load_manifest(data)
    Tempfile.create(["proofs", ".yml"]) do |file|
      file.write(data.to_yaml)
      file.flush
      described_class.load(file.path)
    end
  end

  it "keeps version 1 global implementation links readable" do
    links = [{"repository"=>"o/e","pull_request"=>3}]
    result = load_manifest("version"=>1,"proofs"=>[],
      "implementations"=>links)
    expect(result.fetch("implementations")).to eq(links)
  end

  it "rejects global implementation links in version 2" do
    data = {"version"=>2,"proofs"=>[],"implementations"=>[]}
    expect { load_manifest(data) }.to raise_error(RuntimeError)
  end
end

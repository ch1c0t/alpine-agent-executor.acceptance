require "tempfile"
require_relative "../../../scripts/ci/proof/manifest"

RSpec.describe "proof implementation PR references" do
  def load_manifest(data)
    Tempfile.create(["proofs", ".yml"]) do |file|
      file.write(data.to_yaml)
      file.flush
      AcceptanceProof::Manifest.load(file.path)
    end
  end

  def proof
    {"spec"=>"spec/acceptance/x_spec.rb","description"=>"behavior",
      "executor"=>{"repository"=>"o/e","build"=>["make"],
        "binary"=>"build/bin"},"known_bad"=>{"ref"=>"a"*40,
        "expected"=>{"exit_code"=>1,"example_count"=>1,
          "failure_count"=>1,"failure_contains"=>["fail"]}}}
  end

  it "allows one implementation PR to address multiple proofs" do
    entry = proof
    entry["implementation_prs"]=[{"repository"=>"o/e","pull_request"=>3}]
    second = proof.merge("spec"=>"spec/acceptance/y_spec.rb")
    second["implementation_prs"] = entry["implementation_prs"].map(&:dup)
    result = load_manifest("version"=>2,"proofs"=>[entry,second])
    expect(result.fetch("proofs").size).to eq(2)
  end

  it "rejects invalid implementation PR references" do
    entry = proof
    entry["implementation_prs"]=[{"repository"=>"bad","pull_request"=>0}]
    expect { load_manifest("version"=>2,"proofs"=>[entry]) }
      .to raise_error(RuntimeError)
  end
end

require_relative "../../../scripts/ci/proof_comment/paths"

RSpec.describe ProofComment::Paths do
  it "does not trust acceptance support files" do
    expect(described_class.untrusted?(["spec/support/matcher.rb"])).
      to be(true)
  end

  it "does not trust the RSpec helper" do
    expect(described_class.untrusted?(["spec/spec_helper.rb"])).
      to be(true)
  end

  it "does not trust proof implementation changes" do
    expect(described_class.untrusted?(["scripts/ci/proof/verify.rb"])).
      to be(true)
  end

  it "requires and distrusts proof manifest and build config" do
    paths = [".github/acceptance-proofs.yml", ".rspec",
      "Gemfile", "Gemfile.lock"]
    expect(described_class.required?(paths)).to be(true)
    expect(described_class.untrusted?(paths)).to be(true)
  end

  it "does not trust verifier specs" do
    expect(described_class.untrusted?(["spec/ci/proof/verify_spec.rb"])).
      to be(true)
  end
end

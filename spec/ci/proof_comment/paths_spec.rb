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
end

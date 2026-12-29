module AcceptanceProof
  class Config
    attr_reader :root, :manifest, :comment, :work, :base, :head

    def initialize(env = ENV)
      @root = File.expand_path("../../..", __dir__)
      @manifest = File.join(root, ".github/acceptance-proofs.yml")
      @comment = env.fetch("PROOF_COMMENT_PATH")
      @work = env.fetch("PROOF_WORK_DIR")
      @base = env.fetch("BASE_SHA")
      @head = env.fetch("HEAD_SHA")
    end
  end
end

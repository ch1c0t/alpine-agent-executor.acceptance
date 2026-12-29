module ProofComment
  class Labels
    DEFINITIONS = {
      pending: ["phase:red-pending", "fbca04", "RED proof is running"],
      verified: ["phase:red-verified", "0e8a16", "RED proof verified"],
      failed: ["phase:red-failed", "b60205", "RED proof failed"],
      unverified: [
        "phase:red-unverified", "cfd3d7", "RED proof is unverified"
      ]
    }.freeze
  end
end

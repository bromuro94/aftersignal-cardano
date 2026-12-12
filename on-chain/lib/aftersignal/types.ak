use aiken/crypto.{VerificationKeyHash}

pub type SuccessionDatum {
  owner: VerificationKeyHash,
  beneficiary: VerificationKeyHash,
  heartbeat_deadline: Int,
  vest_start: Int,
  vest_end: Int,
  min_heartbeat_extension: Int,
}

pub type SuccessionRedeemer {
  Heartbeat { new_deadline: Int }
  Cancel
  Claim
  PartialClaim
}

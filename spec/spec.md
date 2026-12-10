# Spec — AfterSignal Cardano
## Datum
owner, beneficiary (VerificationKeyHash), heartbeat_deadline (POSIX ms),
vest_start, vest_end (POSIX ms), min_heartbeat_extension (ms).
Invariant at lock (off-chain enforced, validator-enforced on heartbeat):
vest_start < vest_end; deadline > vest_start.
## Redeemers
1. Heartbeat{new_deadline}: owner signs; tx validity upper bound <= old
   deadline; new_deadline >= old + min_extension; exactly one continuing
   output to same script credential, datum identical except deadline,
   lovelace >= input lovelace.
2. Cancel: owner signs; validity upper bound <= deadline (owner alive).
   Funds return to owner (off-chain constructs; validator only gates spend).
3. Claim: beneficiary signs; validity lower bound > deadline AND >= vest_end.
   Full spend.
4. PartialClaim: beneficiary signs; lower bound > deadline and in
   (vest_start, vest_end); continuing script output keeps >=
   input - vested_share(input, lower_bound) lovelace, datum unchanged.
## Vesting math
vested(t)=0 t<=start; total t>=end; else total*(t-start)/(end-start), floor.
## Threats / limits (honest)
- No heartbeat = presumed incapacity: false positives if owner loses keys
  or forgets; mitigate with long deadlines, reminders (off-chain), guardian
  co-sign as roadmap — NOT in v1, do not claim it.
- PartialClaim uses validity lower bound as 'now': beneficiary cannot claim
  ahead of real time because ledger enforces validity vs slot time.
- ADA-only v1; native-asset accounting is roadmap.
- Unaudited hackathon code. Preprod only.

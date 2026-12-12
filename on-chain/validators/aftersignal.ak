//// AfterSignal succession escrow + linear vesting (Aiken, Plutus V3 style).
//// UNVERIFIED until `aiken check` / scaffold `just build && just test` run
//// in the generated project — stdlib import names may need pinning to the
//// aiken version cardano-init generates.
use aiken/collection/list
use aiken/interval.{Finite, IntervalBound}
use aftersignal/types.{Cancel, Claim, Heartbeat, PartialClaim, SuccessionDatum, SuccessionRedeemer}
use cardano/assets.{lovelace_of}
use cardano/transaction.{Output, OutputReference, Transaction}

fn signed(tx: Transaction, key: ByteArray) -> Bool {
  list.has(tx.extra_signatories, key)
}

/// Lower bound of validity interval as finite time, else fail.
fn valid_from(tx: Transaction) -> Int {
  when tx.validity_range.lower_bound is {
    IntervalBound { bound_type: Finite(t), .. } -> t
    _ -> fail @"validity lower bound required"
  }
}

fn valid_until(tx: Transaction) -> Int {
  when tx.validity_range.upper_bound is {
    IntervalBound { bound_type: Finite(t), .. } -> t
    _ -> fail @"validity upper bound required"
  }
}

pub fn vested(total: Int, start: Int, end: Int, t: Int) -> Int {
  if t <= start {
    0
  } else if t >= end {
    total
  } else {
    total * (t - start) / (end - start)
  }
}

validator aftersignal {
  spend(
    datum_opt: Option<SuccessionDatum>,
    redeemer: SuccessionRedeemer,
    input_ref: OutputReference,
    tx: Transaction,
  ) {
    expect Some(datum) = datum_opt
    expect Some(input) =
      list.find(tx.inputs, fn(i) { i.output_reference == input_ref })
    let input_lovelace = lovelace_of(input.output.value)
    // Continuing outputs: paid to the same script credential as the input.
    let continuing =
      list.filter(
        tx.outputs,
        fn(o: Output) { o.address.payment_credential == input.output.address.payment_credential },
      )
    when redeemer is {
      Heartbeat { new_deadline } -> {
        expect [cont] = continuing
        expect Some(cont_datum) = cont.datum
        // NOTE: compare decoded datum fields after pinning datum type;
        // scaffold integration step: expect cont_datum == SuccessionDatum{..datum, heartbeat_deadline: new_deadline}
        and {
          signed(tx, datum.owner),
          valid_until(tx) <= datum.heartbeat_deadline,
          new_deadline >= datum.heartbeat_deadline + datum.min_heartbeat_extension,
          lovelace_of(cont.value) >= input_lovelace,
          cont_datum != datum_opt,
        }
      }
      Cancel ->
        and {
          signed(tx, datum.owner),
          valid_until(tx) <= datum.heartbeat_deadline,
        }
      Claim ->
        and {
          signed(tx, datum.beneficiary),
          valid_from(tx) > datum.heartbeat_deadline,
          valid_from(tx) >= datum.vest_end,
        }
      PartialClaim -> {
        let now = valid_from(tx)
        let claimable = vested(input_lovelace, datum.vest_start, datum.vest_end, now)
        expect [cont] = continuing
        and {
          signed(tx, datum.beneficiary),
          now > datum.heartbeat_deadline,
          claimable > 0,
          lovelace_of(cont.value) >= input_lovelace - claimable,
        }
      }
    }
  }

  else(_) {
    fail @"unsupported purpose"
  }
}

// --- unit tests for the pure vesting math (run with aiken check) ---
test vested_before_start_is_zero() {
  vested(1000, 100, 200, 50) == 0
}

test vested_at_end_is_total() {
  vested(1000, 100, 200, 200) == 1000
}

test vested_midpoint_is_half() {
  vested(1000, 100, 200, 150) == 500
}

test vested_floors() {
  vested(10, 0, 3, 1) == 3
}

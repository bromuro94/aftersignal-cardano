// Pure vesting/heartbeat logic — mirrors on-chain math exactly (floor div).
export const vested = (total, start, end, t) =>
  t <= start ? 0n : t >= end ? BigInt(total)
  : (BigInt(total) * BigInt(t - start)) / BigInt(end - start);
export function canClaim(d, nowMs) { return nowMs > d.heartbeat_deadline && nowMs >= d.vest_end; }
export function canPartialClaim(d, nowMs) {
  return nowMs > d.heartbeat_deadline && vested(1_000_000n, d.vest_start, d.vest_end, nowMs) > 0n;
}
export function validHeartbeat(d, newDeadline, txValidUntil) {
  return txValidUntil <= d.heartbeat_deadline &&
    newDeadline >= d.heartbeat_deadline + d.min_heartbeat_extension;
}
export function lovelaceToAda(l) { return (Number(BigInt(l)) / 1e6).toFixed(6); }

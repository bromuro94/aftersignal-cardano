import { test } from 'node:test';
import assert from 'node:assert';
import { vested, canClaim, validHeartbeat } from '../off-chain/src/vesting.mjs';
test('vested bounds + midpoint + floor', () => {
  assert.equal(vested(1000n,100,200,50),0n);
  assert.equal(vested(1000n,100,200,200),1000n);
  assert.equal(vested(1000n,100,200,150),500n);
  assert.equal(vested(10n,0,3,1),3n);
});
test('claim only after deadline AND vest end', () => {
  const d={heartbeat_deadline:1000,vest_start:0,vest_end:2000};
  assert.equal(canClaim(d,1500),false); assert.equal(canClaim(d,2001),true);
});
test('heartbeat must be in time and extend enough', () => {
  const d={heartbeat_deadline:1000,min_heartbeat_extension:100};
  assert.equal(validHeartbeat(d,1200,900),true);
  assert.equal(validHeartbeat(d,1050,900),false);
  assert.equal(validHeartbeat(d,1200,1100),false);
});

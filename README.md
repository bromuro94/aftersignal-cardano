# AfterSignal Cardano — Succession Escrow + Linear Vesting

Team: Ivan Ghisleni (solo, Italy) · Cardano DevX Hackathon (10–13 Dec 2026)
Category: Payments and escrow / Token launches and vesting

> AI disclosure: this project was built with substantial AI assistance
> (Muse), directed and submitted by Ivan Ghisleni. Prior-work disclosure:
> the *concept* (dead-man's-switch succession) comes from the author's
> earlier AfterSignal prototypes on other chains. All Cardano code in this
> repository is new, written during the hackathon period on top of a
> cardano-init generated scaffold and ContractsLibrary; only that new
> functionality is offered for judging.

## What it is
A DeFi succession vault for Cardano: an owner locks ADA (extensible to
native assets) in a script UTxO naming a beneficiary and a heartbeat
deadline. While alive/active the owner heartbeats (extends the deadline)
or cancels. If the deadline passes with no heartbeat, the beneficiary can
claim — but only the linearly vested share between `vest_start` and
`vest_end`, so an heir/team/DAO receives funds gradually, not in one
panic-sell lump. Partial claims leave a continuing script output.

Why Cardano/eUTxO fits: each vault is one deterministic UTxO; heartbeat,
claim and cancel are single-UTxO spends with validity-interval time
checks — no keeper network, no oracle, no admin key.

## Toolkit use (required)
- Scaffold: `cardano-init --name aftersignal-cardano --on-chain aiken --off-chain meshjs --devnet yaci`
  (first commit of the public repo = generated project, unmodified).
- ContractsLibrary: Aiken dependency
  `input-output-hk/contracts-library-aiken` v0.2.0 and off-chain
  `@contracts-library/meshjs@next` (see `off-chain/package.json.additions.json`);
  the linear-vesting contract/spec is the reference model this validator
  composes with a heartbeat/succession condition. Verify exact exported
  builder names against the installed version before wiring (preview API).
- Preprod: frontend runs against preprod; provider key supplied by runner.

## Run
```bash
just build      # generated scaffold: builds on-chain + off-chain
just test       # generated scaffold: unit + devnet e2e tests
just frontend   # add recipe from Justfile.aftersignal-additions; serves frontend/ on :4173
node --test tests/*.test.mjs   # pure-logic mirror tests (no deps)
```
Copy `.env.example` to `.env` and set a preprod Blockfrost/Demeter key.
Never commit `.env`.

## Preprod deployment (fill after deploy — required by rules)
- Succession validator script address (preprod): `TBD`
- Policy IDs: `TBD` (none minted in v1; ADA-only vault)
- Example lock tx / heartbeat tx / claim tx: `TBD`

## Layout
- `on-chain/validators/aftersignal.ak` — succession+vesting validator (Aiken)
- `on-chain/lib/aftersignal/types.ak` — datum/redeemer types
- `off-chain/src/` — MeshJS tx-builder interface + vesting math (TS)
- `frontend/` — static preprod UI (CIP-30 detect, vesting simulator, Blockfrost lookup)
- `spec/spec.md` — behaviour spec, threat model
- `pitch.md` — profitability pitch outline (export PDF for final commit)

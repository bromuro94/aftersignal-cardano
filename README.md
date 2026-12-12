# AfterSignal Cardano — Succession Escrow + Linear Vesting

Team: AfterSignal — Ivan Ghisleni (solo, Italy) · Cardano DevX Hackathon (10–13 Dec 2026)
Category: Payments and escrow / Token launches and vesting

> AI disclosure: this project was built with substantial AI assistance
> (Muse), directed and submitted by Ivan Ghisleni. Prior-work disclosure:
> the *concept* (dead-man's-switch succession) comes from the author's
> earlier AfterSignal prototypes on other chains. All Cardano code in this
> repository is new, written during the hackathon period; only that new
> functionality is offered for judging.
>
> Honest status (12 Dec 2026): the cardano-init scaffold generation and the
> preprod deployment could not be completed in the author's environment
> before the deadline, so this repository contains the new Aiken validator,
> off-chain vesting logic, frontend, spec and tests, but **not** a generated
> cardano-init first commit and **not** a live preprod deployment yet.
> Nothing below claims otherwise. The validator composes the
> ContractsLibrary linear-vesting model with a heartbeat/succession
> condition; wiring it into a generated scaffold is the first post-hackathon
> step.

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

## Run what is here
```bash
node --test tests/*.test.mjs   # pure-logic mirror tests, no deps (3/3)
# frontend: serve frontend/ statically, e.g.
python3 -m http.server 4173 --directory frontend
```
Copy `.env.example` to `.env` and set a preprod Blockfrost/Demeter key
supplied by whoever runs it. Never commit `.env`. The frontend detects
CIP-30 wallets, simulates vesting, and does preprod UTxO lookups with the
runner's own provider key (used only in-page).

## Preprod deployment
- Succession validator script address (preprod): not deployed yet
- Policy IDs: none (ADA-only vault design; no minting in v1)
- Example lock / heartbeat / claim tx: none yet

## Layout
- `on-chain/validators/aftersignal.ak` — succession+vesting validator (Aiken)
- `on-chain/lib/aftersignal/types.ak` — datum/redeemer types
- `off-chain/src/` — MeshJS tx-builder interface + vesting math
- `frontend/` — static preprod UI (CIP-30 detect, vesting simulator, lookup)
- `spec/spec.md` — behaviour spec and threat model
- `pitch.md` / `pitch.pdf` — profitability pitch
- `tests/vesting.test.mjs` — vesting/heartbeat logic tests

Unaudited hackathon prototype. Preprod only; do not use with real funds.

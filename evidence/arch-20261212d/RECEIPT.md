# Verification Receipt: Global Magic Registry Evening Sync (46 Magics)

- **Date:** 2026-12-12
- **Repository:** `aien-architecture-mv` (`https://interplane.io/drakestapleton/aien-architecture-mv`)
- **Base commit:** `cf0331807159c621d81a52724dfaa7c5a198d882` (`feat(registry): register M4 OMDH01 and OMZK01`)
- **Host environment:** NVIDIA DGX Spark (Linux AArch64)
- **Pinned compilers:** `omc` SHA-256 `6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173` (for `tools/magic_registry_check.om`), `AIEN_OMC` SHA-256 `734f0a39319fbfa930bcc62cb30dbf06d47d78e126372b74f5baf478e6126b61` (per `tools/zero-legacy/omega.pin`)

## Summary of Changes

1. Promoted the 4 shipped `open-humanity` (`5515f23`) magics (`OHCS01`, `OHCN01`, `OHTX01`, `OHRL01`) in [`registry/MAGIC_REGISTRY.tsv`](../../registry/MAGIC_REGISTRY.tsv) from `RESERVED` to `ACTIVE` and aligned their `spec_path` entries to `om/const_gate.om`, `om/firewall_core.om`, and `om/oh_relay_core.om`.
2. Updated `OMDI01` to `OMDI01-V2` (`200` bytes, `src/identity.om`, binding `weights_sha256`) and registered 6 additional `PRIVATE_PILOT` magics from `omega-mandate` (`0cfa144`): `OMVT01`, `OMDK01`, `OMSS01`, `OMDR02`, `OMREL01`, and `OMWDR01`.
3. Registered 2 `ACTIVE` magics from `omega-loom` (`ba40623`): `OMLOOM01` (`OMLOOM01_RELEASE_V1`) and `OM4D02` (`OM4D02-HYPEREDGE-V1`).
4. Left [`registry/MAGIC_COLLISIONS_PENDING.tsv`](../../registry/MAGIC_COLLISIONS_PENDING.tsv) intact (`OMCR01` `RESOLVED`; `omega-mandate` `OMPC01`/`OMBG01` renames remain tracked separately).

## Gate Results (`evidence/arch-20261212d/gates.log`)

| Gate | Command | Verdict | Exit |
|---|---|---|---:|
| `MAGIC-REGISTRY-STRICT` | `omega-inspector scan --strict tools/magic_registry_check.om` | `PASS` (`CLEAN`, `max_regs=8`, `reg_warn=0`) | `0` |
| `MAGIC-REGISTRY-POS` | `magic_registry_check registry/MAGIC_REGISTRY.tsv` | `PASS` (`rows=46`, 2-pass deterministic `6,044 B` SHA-256 `5eb741f1bd034ff2c7cc326abe03a39258ddc61a28a40ad7c0acf5ffeefa3cd1`) | `0` |
| `MAGIC-REGISTRY-NEG` | Planted duplicate magic (`rc=68`), duplicate domain tag (`rc=69`), malformed 6-column row (`rc=67`) | `PASS` (3/3 negative controls refused) | `0` |
| `ARCH-DOCTRINE` | `tests/gates/run.sh doctrine` | `PASS` | `0` |
| `ARCH-NAME-CHECK` | `tests/gates/run.sh name-check` | `PASS` | `0` |
| `ARCH-CAPABILITY-REGISTER` | `tests/gates/run.sh capreg` | `PASS` | `0` |
| `ARCH-CRUMB-TOOL-TEST` | `tests/gates/run.sh crumb-tool-test` | `PASS` | `0` |
| `ARCH-ZERO-LEGACY-CLOSURE` | `tests/gates/run.sh zero-legacy` | `PASS` | `0` |
| `ARCH-SCRIPT-TESTS` | `tests/gates/run.sh script-tests` | `PASS` (`parity 107 identical / 0 different`, 4 suites) | `0` |

## Scope & Honest `NOT_RUN` Boundaries

- `qualification-status` (requires sibling `../omega` checkout), macOS Darwin execution, and GPU runs are `NOT_RUN` for this registry alignment update.
- `omega-mandate` (`OMPC01 -> OMMC01`, `OMBG01 -> OMMB01`) private-repo renames remain deferred outside this registry sync.

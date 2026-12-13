# Verification Receipt: Global Magic Registry, ADR 0047 Addendum 2026-12-12c, and M0c Alignment

- **Date:** 2026-12-12
- **Repository:** `aien-architecture-mv` (`https://interplane.io/drakestapleton/aien-architecture-mv`)
- **Base commit:** `593edc69087d70450ae28befbe1185484cf21027` (`Addendum 2026-12-12b`)
- **Host environment:** NVIDIA DGX Spark (Linux AArch64)
- **Pinned compilers:** `omc` SHA-256 `6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173` (for `tools/magic_registry_check.om`), `AIEN_OMC` SHA-256 `734f0a39319fbfa930bcc62cb30dbf06d47d78e126372b74f5baf478e6126b61` (per `tools/zero-legacy/omega.pin`)

## Summary of Changes

1. Added canonical [`registry/MAGIC_REGISTRY.tsv`](../../registry/MAGIC_REGISTRY.tsv) (`33` unique ecosystem binary magics and domain-separation tags).
2. Added [`registry/MAGIC_COLLISIONS_PENDING.tsv`](../../registry/MAGIC_COLLISIONS_PENDING.tsv) tracking the `3` active sibling-blocked renames (`omega-halo` `OMCR01 -> OMHC01`, `omega-mandate` `OMPC01 -> OMMC01` and `OMBG01 -> OMMB01`).
3. Added Pure Seeded `OM-2` [`tools/magic_registry_check.om`](../../tools/magic_registry_check.om) (`6,044 B` deterministic binary `SHA-256 5eb741f1bd034ff2c7cc326abe03a39258ddc61a28a40ad7c0acf5ffeefa3cd1`, `omega-inspector scan --strict` `rc=0 CLEAN`, `max_regs=8`, `reg_warn=0`).
4. Added `Addendum 2026-12-12c` to [`docs/adr/0047-open-humanity-constitutional-layer.md`](../../docs/adr/0047-open-humanity-constitutional-layer.md) and [`CURRENT_EXECUTION_PLAN.md`](../../CURRENT_EXECUTION_PLAN.md), preserving `Addendum 2026-12-12b` verbatim while aligning to Immortal `OM_WAIST_V1.1`, First Issue `CONSTITUTION.md` (no Amendment I), `open-humanity` M1 to M3 Pure-OM-2 scope, `omega-evidentia` (`OMEV01`/`OMEC01`) + Lean 4 dual-verification, and cross-vendor `omega-mv` serving.

## Gate Results (`evidence/arch-20261212c/gates.log`)

| Gate | Command | Verdict | Exit |
|---|---|---|---:|
| `MAGIC-REGISTRY-STRICT` | `omega-inspector scan --strict tools/magic_registry_check.om` | `PASS` (`CLEAN`, `max_regs=8`, `reg_warn=0`) | `0` |
| `MAGIC-REGISTRY-POS` | `magic_registry_check registry/MAGIC_REGISTRY.tsv` | `PASS` (`rows=33`, 2-pass deterministic) | `0` |
| `MAGIC-REGISTRY-NEG` | Planted duplicate magic (`rc=68`), duplicate domain tag (`rc=69`), malformed row (`rc=67`) | `PASS` (3/3 negative controls refused) | `0` |
| `ARCH-DOCTRINE` | `tests/gates/run.sh doctrine` | `PASS` | `0` |
| `ARCH-NAME-CHECK` | `tests/gates/run.sh name-check` | `PASS` | `0` |
| `ARCH-CAPABILITY-REGISTER` | `tests/gates/run.sh capreg` | `PASS` | `0` |
| `ARCH-CRUMB-TOOL-TEST` | `tests/gates/run.sh crumb-tool-test` | `PASS` | `0` |
| `ARCH-ZERO-LEGACY-CLOSURE` | `tests/gates/run.sh zero-legacy` | `PASS` | `0` |
| `ARCH-SCRIPT-TESTS` | `tests/gates/run.sh script-tests` | `PASS` (`parity 107 identical / 0 different`, 4 suites) | `0` |

## Scope & Honest `NOT_RUN` Boundaries

- Referenced upstream Lean 4 proofs carry `sorry_count: 0`, `native_decide_count: 0`, `#print axioms: [propext, Classical.choice, Quot.sound]`, and `broken_model_controls: verified` (`neg_control_wrong_header_len_rejected` refuted plus Track A structural negative controls).
- `omega-halo` (`OMCR01 -> OMHC01`) and `omega-mandate` (`OMPC01 -> OMMC01`, `OMBG01 -> OMMB01`) renames are `DEFERRED_ACTIVE_SIBLING` until their active sibling working trees go idle.
- `qualification-status` (requires sibling `../omega` checkout), macOS Darwin execution, and GPU runs are `NOT_RUN` for this documentation and registry step.

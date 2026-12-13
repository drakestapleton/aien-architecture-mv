# Verification Receipt: MAGIC_REGISTRY.tsv Update (OMLMPRB1)

- **Date:** 2026-12-13 UTC
- **Repository:** `aien-architecture-mv`
- **Base commit:** `b01638d4b4dc7b09168f97e5e1baabf8eea5df42`
- **Pinned compiler:** `/home/drakestapleton/omega-mv/seed/out/omc` (`SHA-256 6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`)
- **Verified read-only source:** `omega-loom` `e1a58d1feee9be4ca35994f1d40ce3facdcaef63` (`fixtures/m1_cpu15m_probes.bin`, 1,290,760 bytes, `SHA-256 4c13c21f7599b2adc53a57753448adeab58620be23d4c55b2ce0d6c1cfe9feed`; `fixtures/m9_gb156m_probes.bin`, 1,311,192 bytes; `src/loom_core.om` `PRB01_MAG = 3549489961169079631`)

## Registered Magic Verified (57 -> 58 rows, 0 collisions)

| Magic | Domain Tag | Bytes | Owning Repo | Spec Path | Status |
|---|---|---|---|---|---|
| `OMLMPRB1` | `OMLMPRB1-PROBE-V1` | `variable` | `omega-loom` | `src/loom_core.om` | `ACTIVE` |

## Pure-OM-2 Gate & Negative Controls

Built `tools/magic_registry_check.om` with pinned `omc` (6044 bytes native AArch64 ELF):

- **Positive control (`registry/MAGIC_REGISTRY.tsv`):** `PASS magic_registry_check rows=58` (`rc=0`).
- **Negative control 1 (duplicate magic `OMLMPRB1`):** `FAIL magic_registry_check: duplicate magic detected` (`rc=68`).
- **Negative control 2 (duplicate domain tag `OMLMPRB1-PROBE-V1`):** `FAIL magic_registry_check: duplicate domain_tag detected` (`rc=69`).
- **Negative control 3 (malformed 2-column row):** `FAIL magic_registry_check: expected 7 non-empty tab-separated columns` (`rc=67`).
- **Static hazard scan:** `omega-inspector scan --strict tools/magic_registry_check.om` verdict `CLEAN` (`rc=0`).

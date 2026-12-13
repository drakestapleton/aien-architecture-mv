# Verification Receipt: MAGIC_REGISTRY.tsv Update (OMEV02 + omega-conductor)

- **Date:** 2026-12-13 UTC
- **Repository:** `aien-architecture-mv`
- **Registry commit verified:** `5bf38f7c1a86072817d77dcaa9df52f4f3602877`
- **Pinned compiler:** `/home/drakestapleton/omega-mv/seed/out/omc` (`SHA-256 6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173`)

## Registered Magics Verified (53 -> 57 rows, 0 collisions)

| Magic | Domain Tag | Bytes | Owning Repo | Spec Path | Status |
|---|---|---|---|---|---|
| `OMEV02` | `OMEV02-SLAB-V1` | `variable` | `omega-evidentia` | `specs/OMEV02_MERKLE_DAG_SPEC.md` | `ACTIVE` |
| `OMHINC01` | `OMHINC01-CACHE-V1` | `variable` | `omega-conductor` | `docs/evidence/m3_cache_format.md` | `ACTIVE` |
| `OMHDLT01` | `OMHDLT01-DELTA-V1` | `variable` | `omega-conductor` | `docs/evidence/m3_cache_format.md` | `ACTIVE` |
| `OMMLGT01` | `OMMLGT01-LOGIT-V1` | `variable` | `omega-conductor` | `docs/evidence/m3_cache_format.md` | `ACTIVE` |

Note: `OMLMPRB1` (`omega-loom`) is intentionally deferred while an active sibling session owns `omega-loom`.

## Pure-OM-2 Gate & Negative Controls

Built `tools/magic_registry_check.om` with pinned `omc` (`5,872 B` native AArch64 ELF):

- **Positive control (`registry/MAGIC_REGISTRY.tsv`):** `PASS magic_registry_check rows=57` (`rc=0`).
- **Negative control 1 (duplicate magic `OMHINC01`):** `FAIL magic_registry_check: duplicate magic detected` (`rc=68`).
- **Negative control 2 (duplicate domain tag `OMHINC01-CACHE-V1`):** `FAIL magic_registry_check: duplicate domain_tag detected` (`rc=69`).
- **Negative control 3 (malformed 2-column row):** `FAIL magic_registry_check: expected 7 non-empty tab-separated columns` (`rc=67`).
- **Static hazard scan:** `omega-inspector scan --strict tools/magic_registry_check.om` verdict `CLEAN` (`rc=0`).

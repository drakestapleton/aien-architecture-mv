# ADR 0047: OpenHumanity Constitutional Layer, Proof-First Peer Entry, and Dec 2026 Mesh Wiring

**Status:** Accepted by operator Drake Stapleton (2026-12-12). Track A fixes across `omega-halo`, `bazinga`, and `p2126` (`omega-inspector`, `synapse-claims`, `interplane-native`) are landed; Phase 1 wiring in `open-humanity` is queued next.
**Related:** ARCH-0017 (ARGUS defensive plane), ARCH-0024 (Omega is the destination language), ARCH-0027 (Lean formal oracle), ARCH-0045 (Sovereign Intelligence center), ARCH-0046 (Omega NG seeded compiler).

---

## Context

By December 2026, Sovereign Intelligence spans four peer-network and verification repositories (`open-humanity`, `bazinga`, `omega-halo`, `omega-droid-net`) plus fleet and verification companions (`omega-fleet`, `omega-telepathy`, `omega-exit`, and the `p2126` toolchain `omega-inspector`, `synapse-claims`, `interplane-native`).

Left unconnected, each layer solves one mechanism without a shared constitutional root, and six Phase 0 trust-chain, wire-format, and compiler-lifter gaps remained open across `omega-halo`, `bazinga`, and `p2126`:

1. `omega-halo`: overlapping `OMPR01` receipt field offsets (`112..143` vs `112..120`) and a header-magic collision (`OMHL01`) between Halo VPN leases and Halo telemetry packets.
2. `bazinga`: unverified `OMQT01` revocation/quarantine trailers in both Bridge and Funnel parsers, and an unenforced `OMIN01` `max_cycles` budget check in `admit-atom`.
3. `p2126/omega-inspector`: `osc1ir_to_lean4.om` silently dropping unhandled `OSC1IR` opcodes into passable Lean stubs, missing decoding for `OSC1IR v2` contract fields, and a mismatched `OMSC01` header-length theorem in `OmegaInspectorComposition.lean` vs `capsule.om` (`672` B = `32 + 10 * 64`).
4. `p2126/synapse-claims`: `omfb-broker` verifying `OMFB01` leases only against embedded public keys unless explicitly pinned, not checking `--fd-delta` against `omin[144..151]`, sharing one boolean across unrelated `--resource` indices on `BOARD.md`, and hard-stalling at 8,192 frames without atomic archival rotation.
5. `p2126/interplane-native`: `ipl-v2` verifying `OMRC01` with stale `OMQT01` parsers, missing mandatory actor public-key pinning and `OMRC01 + OMIN01` budget binding on `interplane-land 2`, and `ipl verify` skipping stored capsule re-verification.

On 2026-12-12, Drake directed a strict Track A -> Phase 1 order engineered for long-horizon continuity (2100): close all Phase 0 security and formal-verification defects before wiring `open-humanity` as the constitutional layer.

---

## Decision

### 1. Four-Layer Global Network Architecture (Long-Horizon 2100 Target)

1. **Constitutional Governance Layer (`open-humanity`):** Thin constitutional root preserving `CONSTITUTION.md` and enforcing capability bounds, personal data firewall invariants, and proof-first peer admission (`oh-share` and `oh-infer` ported from Rust to Pure Seeded `OM-2`). Underlying transport, proof-lattice, and mesh repositories (`bazinga`, `omega-halo`, `omega-droid-net`, `omega-fleet`, `omega-telepathy`, `omega-exit`, `p2126`) remain modular dependencies underneath rather than collapsing into a monolith.
2. **Conflict-Free State & Proof Lattice (`bazinga`):** Convergent `OMZA01` state ledger requiring in-process proof verification (`OMIN01`, `OMRC01`), positive Turing improvement, signed `OMQT01` quarantine/revocation trailers, and offline Mac Cold Guardian revocation keys.
3. **Encrypted Mesh & Swarm Relay (`omega-droid-net`, `omega-fleet`, `omega-telepathy`):** Multi-continent peer mesh (`OMTN01` Bazinga tunnel, `OMQT01` quarantine relay, W^X `memfd` gene transfer, and fleet RSI dispatch).
4. **Global Access Perimeter & Proof Capsules (`omega-halo`, `omega-exit`, `p2126`):** `OMHLV1` / `OMPR01` exit-pool leases and Personal Realm vs Commons isolation (`omega-halo`), multi-VPS routers (`omega-exit`), and `p2126` capsule verification/leasing/landing binaries (`omega-proc`, `omega-inspector`, `omfb-broker`, `ipl-v2`, `zinga`).

### 2. Proof-First Peer Admission Policy

New peers join with **zero free egress bandwidth or GPU inference quota** (`quota = 0`) until they submit a first `OMRC01`-proven contribution with positive Turing gain (`T > 0`). Read-only `OMBN01` pull and proof submission remain permissionless.

### 3. Execution Order & Track A Closure Boundary

Track A (Phase 0 bug closure) gates Phase 1 (`open-humanity` Pure `OM-2` constitutional wiring). Track A is verified at the exact commits recorded in `CURRENT_EXECUTION_PLAN.md` (Addendum 2026-12-12). Emulators, host unit suites, and host Lean 4 proofs do not imply native macOS Darwin execution or end-to-end CDP browser verification where marked `NOT_RUN`.

---

## Consequences

- `open-humanity` becomes the constitutional root over the Sovereign Intelligence global fabric without absorbing `bazinga`, `omega-halo`, `omega-droid-net`, or `p2126`.
- All downstream Phase 1 integration uses the hardened wire formats (`OMPR01` 192 B, `OMHLV1`, Ed25519-signed `OMQT01`, `OSC1IR v2` fail-closed lifting, `672`-byte `OMSC01`, pinned `OMFB01` with 8,192-frame rotation, and pinned/stored `OMRC01 + OMIN01` in `ipl-v2`).
- Verified Track A formal proofs (`omega-halo` 22/22 decls, `bazinga` 39/39 decls, `omega-inspector` `OmegaInspectorComposition.lean` and `StrideEvolveVerified.lean`): `sorry_count: 0`, `native_decide_count: 0`, `#print axioms: [propext, Classical.choice, Quot.sound]`, `broken_model_controls: verified` (`neg_control_wrong_header_len_rejected` plus Track A structural negative controls).

---

## Addendum 2026-12-12b: Two-Tier Admission Clarification (`omega-halo` M2 Reconciliation)

**Status:** Accepted clarification by operator Drake Stapleton (2026-12-12). Reconciles `omega-halo` Milestone 2 (`b2999fb`) and hardening (`9859e1b`) with Section 2 above without relaxing zero-free-ride protection:

1. **Zero Free Rides Everywhere:** Unverified and `OMQT01`-quarantined peers remain strictly `quota = 0` across all VPN exits, Express lanes, and compute queues. Read-only `OMBN01` pull and proof submission stay permissionless.
2. **Tier 1 (Bounded Base VPN Onboarding):** Completing verified ~10-second nonce-bound `OMBN01` useful scientific/mirroring work (server-verified LABS / Covering Array) unlocks bounded `5 GiB/day` (`5120 MiB/day`) Base VPN egress (`lane = 1`), strictly capped by the per-VM `100 GiB/month` GCP base breaker, `max_base = 100` active base leases, and volatile RAM-only `/24` anti-Sybil rate limits (`max_prefix = 2`).
3. **Tier 2 (Express Lane, Contributor Reserve & All Compute):** Scarce Express Lane (`lane = 2`), the isolated Contributor Reserve, and all GPU / `oh-infer` / `OMSW01` compute quotas remain strictly **`quota = 0`** until a peer clears a server-verified `OMRC01`-proven positive Turing breakthrough (`T > 0`, `>= 1,000,000 ub`) or operates a verified Sovereign Seed. Client self-declared `omrc_flag` / `delta_ub` escalation is refused fail-closed.
4. **Evidence Separation & Non-Escalation Boundary:** Signed `192 B` `OMHLV1` leases prove admission tier and ceiling only (never routed consumption); exit consumption is metered independently via atomic single-flock bidirectional accounting and Ed25519-signed `176 B` `OMCR01` exit receipts (`OMCR01-RCPT-V1`). A valid Halo lease grants zero vault, account, signing, or payment authority (`omega-mandate` remains strictly private and separate).
5. **Canonical Intelligence & Proof Alignment:** `omega-halo` (`OM_WAIST_V1.1`) retires placeholder `OMMX01` and binds directly to `omega-immortal` (`2b4b26e`: `OMUM01`+`CXNEUR01`, `OMPT01`, `OMIA01`, `OMCR01`+`om-kernel`, `OMGN01`), read-only `astra-cortex` MCP, and `omega-evidentia` (`f85e148`: `OMEV01` + `LEAN_SEVERANCE`).

---

## Addendum 2026-12-12c: Immortal Waist Alignment, First Issue Constitution, and Global Magic Registry

**Status:** Accepted by operator Drake Stapleton (2026-12-12). Supersedes the calendar-dated `"2100"` wording above and aligns `open-humanity` M1 to M3 with the Immortal Universal Compute Structure (`OM_WAIST_V1.1`):

1. **Immortal Framing (Retiring `"2100"`):** Long-horizon continuity is anchored by algorithm-agile `OM_WAIST_V1.1` envelopes (`hash_alg_u16`, `crypto_suite_u16`, `carrier_id_u16`) and zero-dependency Pure Seeded `OM-2` proofs rather than a calendar-dated `"2100"` target.
2. **First Issue `CONSTITUTION.md` (No Amendment I):** `open-humanity` ships a timeless **First Issue** `CONSTITUTION.md` preserving the Preamble, human-sovereignty pillars, downstream heritage requirement, zero-surveillance invariant, identity quarantine, and Contributor Oath while updating Article II Section 1 from Rust/Mojo to Pure Seeded `OM-2` and adding high-level Dual-Tier admission and formal verification principles. Concrete wire tags live in `ADR 0047` and `halo.waist.tsv`.
3. **Modular Scope & Cross-Vendor Serving:** `open-humanity` owns three Pure-OM-2 organs registered in `halo.waist.tsv`: (a) Constitutional Gate (`OHCS01`), (b) Personal Data Firewall, Identity Quarantine, and `OHCN01`/`OHTX01` human-consent gate, and (c) Pure-OM-2 peer-help relay/client (`OHRL01`) over `OMTN01`/`OMPR01` with `OMQT01` 3-strike quarantine, retiring legacy Rust `crates/` and `systemd` units in favor of `aien-supervise`. Distributed GPU inference (`oh-infer`) is delegated to `omega-halo` M6 (`OMSW01`/`OMIF01`) + cross-vendor `omega-mv` Pure-OM-2 Zero-CUDA serving (`q36-35b` GB10, `omega-serve-amd` MI300X/MI325X, `omega-serve-nv` Hopper H100 `sm_90`). Private owner-to-droid custody, vaults, and budgets stay strictly decoupled inside `omega-mandate` until Gates C to F clear.
4. **Dual Formal Verification Floor:** Every `open-humanity` policy and protocol core is verified by both Lean 4 (`sorry_count: 0`, `native_decide_count: 0`, `#print axioms: [propext, Classical.choice, Quot.sound]` or `[]`, explicit `broken_model_controls: verified`) and `omega-evidentia` (`OMEV01`/`OMEC01` reproducing under `--no-lean`), plus `OSC1IR` binary mutant extinction via `omega-proc`.
5. **Global Binary Magic Registry (`registry/MAGIC_REGISTRY.tsv`):** To prevent cross-repo 6-byte magic collisions, `registry/MAGIC_REGISTRY.tsv` is enforced by Pure-OM-2 `tools/magic_registry_check.om` (strict uniqueness of `magic` and `domain_tag`). Published OMEGA-GENESIS retains `OMPC01`/`OMBG01` and `omega-immortal` retains `OMCR01`; `OMHC01` (Halo exit receipt), `OMMC01` (Mandate challenge), and `OMMB01` (Mandate budget hold) are reserved in `registry/MAGIC_REGISTRY.tsv` with active renames tracked in `registry/MAGIC_COLLISIONS_PENDING.tsv` until the sibling sessions in `omega-halo` and `omega-mandate` finish.

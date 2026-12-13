# AIEN Current Execution Plan

**Status:** AUTHORITATIVE / ACTIVE  
**Effective:** 2026-09-27  
**Plan authority:** [PLAN_AUTHORITY.md](PLAN_AUTHORITY.md)  
**Milestone registry:** [doctrine/ROADMAP.md](doctrine/ROADMAP.md)  
**Architecture authority:** [doctrine/ARCHITECTURE.md](doctrine/ARCHITECTURE.md)

This is the only active cross-project master implementation plan for AIEN.

## 1. North star

AIEN is a persistent intelligent computing system that can understand an objective, define what must become true, discover a physical realization on the available machine, verify the realization, act, learn from evidence, and improve its methods without confusing intelligence with truth or authority.

Canonical execution doctrine:

```text
ATLAS AWAKENS.
ALLEN INTENDS.
AIEN PROPOSES.
OMEGA DEFINES.
FORGE REALIZES.
AEGIS VERIFIES.
HARDWARE ACTS.
EVIDENCE TEACHES.
```

Aienux owns the trusted operating substrate beneath this loop.

## 2. Current baseline

As of 2026-09-27:

- Atlas M1 is qualified in QEMU with historical bootstrap evidence preserved.
- Aienux has two pieces of physical DGX Spark evidence: the M2 first native boot of 2026-09-24 (early boot code at EL2, report read back by Linux; [evidence](https://github.com/aien-dev/aienux/blob/c63d6db8/evidence/m2_first_boot_2026-09-24.md), GB10 identity merged in aienos PR #11) and the recovery USB attended boot ([evidence](https://github.com/aien-dev/aienux/blob/c63d6db8/evidence/recovery_boot_machine1.md)). Everything else is QEMU or host only: the C kernel has never booted physically, and boot rollback, storage, input, isolation and network are not physically qualified ([aienos ROADMAP status](https://github.com/aien-dev/aienux/blob/c63d6db8/ROADMAP.md): "Nothing in AIENOS is physically qualified"). Store/continuity/recovery work is QEMU-qualified, and Aienux M5 encryption/identity implementation is active (this is Aienux M5, not the Omega M5 in the roadmap). Correction 2026-10-08; see the addendum at the end of this file.
- Omega has completed the semantic/synthesis line through M18 and has a merged M19 resident-accelerator implementation with a 175-gate qualification run.
- An independent M19 review found evidence-integrity and runtime-correctness issues that require corrective qualification before M20 is trusted.
- The old PHYSICS architectural role has been superseded by FORGE: machine realization/lowering, not a security gatekeeper.
- AEGIS is the cross-cutting invariant/contract verifier.
- J-Space, Fabric, the canonical runtime Capability Graph, and full Skill routing remain incomplete as system-wide first-class components. As of the COMPOSITION-1 merges (2026-09-30 addendum below): host-level implementations of the Capability Graph and Skill Router (advancing F1/F2), a production local-only J-Space branch store (advancing F4), a canonical omega Cortex with World recording, and canonical machine identity (`AienMachineId`) exist in omega `src/runtime/`, each built and tested in its own CI test target, none yet in the R13 living-system build. Fabric (F5) and remote J-Space do not exist. (Update 2026-10-01: COMPOSITION-2 runs these modules inside the R13 living World, host only, and a host-only Fabric F5-0 loopback interface exists outside the living build; see the 2026-10-01 push addendum.) The capability authority root (aienos C library) runs hosted only (this repository's `docs/02-implementation-status.md`, not an aienos file).
- RSI exists as an evaluation/promotion substrate but should not be placed on the critical path until the execution boundaries below are stable.

Addendum, 2026-09-29 (from live evidence):

- ADR 0016 R15 (quantitative performance): HISTORICAL PASS, 16/16 gates at omega `3e9e53b` (`aien-spark/omega#67`, merge `bba3bd3`, receipt `evidence/R15/065c6884...json`, physics `fecbedb`). Requalification at omega `3108fc2` recorded R15 FAIL, 14 of 16 gates (G1, G15) (omega `evidence/REQUAL-3108fc2/`). Current status: NOT requalified on CAND-0 (omega `e5593ae`) or CAND-1 (omega `cb06d08`). On CAND-1, R15 parity passed on host and silicon; the R15 performance receipt needs a quiet machine and is NOT_RUN (`qualification/candidates/CAND-1.gates.md`). Status corrected 2026-10-05; source: `reports/L2-EVID.md` (OBSERVED in omega `evidence/R15` and `evidence/REQUAL-3108fc2`).
- ADR 0016 R16 (orchestrator retirement): HISTORICAL PASS at candidate `850fc54` only; NOT a current claim. Requalification at omega `3108fc2` recorded R16 FAIL (loop inventory G1/G2: 47 unclassified sites; G6/G8 NOT_RUN) (omega `evidence/REQUAL-3108fc2/`). The canonical receipt below (`22d7a79a`) is INVALID as a current claim because the R16 script that produced it was later found defective (`reports/L2-EVID.md`). Current status: NOT requalified on CAND-0 (omega `e5593ae`). One piece of new evidence exists: the R16 loop-site inventory was reconciled on the CAND-0 tree, 502 sites, 0 unclassified, 0 stale, inventory gate PASS (omega PR #279; host static scan only, not G3 to G8, and inventory alone does not requalify R16). On CAND-1 (omega `cb06d08`, map at `80ca5d4`) the full harness gave G1-G5 PASS (513 sites, 0 unclassified), G6 NOT_RUN (presence checks not implemented), G7 NOT_RUN (R15 performance receipt), G8 NOT_RUN (merge-commit step); still NOT requalified. The R13 living test build passed on silicon bound to that candidate (`candidate_bound: true`), and COMPOSITION-2 passed its GPU tier (`qualification/candidates/CAND-1.gates.md`). Historical record as originally written: `aien-spark/omega#112` merged (`3dd5eaa`), candidate `850fc54`, canonical receipt `evidence/R16/22d7a79a985514ac38139d39c71c9638d9b6b0a6e05425b6810bdb4833d1ea64.json` (`AIEN_RX_R16_ORCHESTRATOR_RETIRED_V1`), recorded then as G1-G8 PASS on DGX Spark GB10 hardware; 281 sites classified (0 unclassified); 36/36 negative mutants killed; R1-R15 full candidate ladder passed at its own candidates. The runtime edit freeze on `omega/src/runtime/` is LIFTED. Exception recorded 2026-10-01 (Lane 33): `#112` merged with its `evidence-immutable` check FAILED (run `36799862685`) because `evidence/R16/inventory.json` was edited in place by commits `1edb56b` and `6831117`; the PR did not record this. The R16 receipt binds candidate `850fc545`, and every candidate-bound R13 to R16 receipt predates omega `#126` (`4f8485b`), which added the composition modules (and later Fabric) to the R13 living build; the current living build is IMPLEMENTED / NOT QUALIFIED until re-qualified (its only R13 run, `evidence/COMPOSITION-2/4957ef16...json`, is SILICON_PASS_UNBOUND).
- Omega effect capabilities now carry 64-bit generations (`aien-spark/omega#71`, `8e7a445`); 32-bit v1 effect payloads are refused.
- The FORGE v1 realize/verify seam is closed: `aien-spark/physics#13` merged (`5969159`), Gates 3 and 4 pass.
- AR1 (FORGE substrate-neutral descriptor contract) PASSED: `aien-spark/physics#16` (`1f7c321`) and `aien-spark/physics#13` (`5969159`) merged on main; V1 and V2 combined gates pass.
- ADR 0018 (substrate-neutral physical realization) is ACCEPTED and merged (641bd3c); AR0 is satisfied; see §6 C3.

Addendum, 2026-09-30 (course correction, ADR 0020):

- A belief / estimation foundation (ADR 0020, stages EST-0 to EST-10) is inserted after R16 closure and before any stage that depends materially on predicted state (TURING predictive evaluation, J-Space uncertainty-aware reasoning, Cortex predictive abstraction, information-gain experiments, Evolution Arena, Physics Zero). R16 is not interrupted. See Lane 7.

Addendum, 2026-09-30 (reconciliation of docs against code):

- Roadmap M6 `OMEGA_SELF_HOST` stays COMPLETE with its ID, commit and receipt unchanged, but it proved a fixed-output self-copy check, not compiler self-hosting. It is not evidence of a general Omega compiler (`doctrine/ROADMAP.md` §3, M6 correction note; omega `docs/adr/OMEGA-SYSTEMS-CORE-0000.md` item C8). The compiler slice is OSC-1 work.
- J-Space, Cortex and capability status was re-checked against omega, aienos, physics and aien-sovereign-core `main` (this repository's `docs/02-implementation-status.md`). J-Space and the omega Cortex are host references in single test targets; three Cortex implementations exist with no recorded owner; the capability authority root is the aienos C library, hosted only; the runtime Capability Graph (F1) is missing. (Superseded in part by the composition-merges addendum below: a host-level F1 graph now exists and omega `rx_cortex` and `rx_jspace` are no longer single-test references.)
- Concept ownership (World state, semantic scheduling, authority root, generations, queues, evidence, Cortex, J-Space) is recorded in `doctrine/ARCHITECTURE.md` §2.8, classified with the R16 retirement map.
- M19R Foundation Repair PASSED / CLOSED: `aien-spark/omega#111` merged (`5517d22`), canonical receipt `evidence/GATE14-FOUNDATION/50dd611bfd28e8320443810b35f7425df5eb112777662e5840c227154271f872.json` on pinned candidate pair Omega `8024e9a` + Physics `e95e3ed` (8/8 criteria satisfied). M19 resident foundation is requalified and closed.

Addendum, 2026-09-30 (composition merges; merge times below are UTC and fall on 2026-10-01):

- Naming: the 8-agent runtime composition program that produced these merges is **COMPOSITION-1 (formerly misnamed 'M20 program' in agent briefs, 2026-09-30)**. Omega PR titles and branches `m20/identity-convergence`, `m20/cortex-canonical`, `m20-capgraph` and `m20-jspace` belong to COMPOSITION-1, not to roadmap M20. Roadmap M20 remains `OMEGA_TENSOR` (`doctrine/ROADMAP.md`, unchanged). COMPOSITION-1 is Lane 4 work (§16) against Phase F (§9).
- `aien-spark/omega#113` "M20: canonical AIEN machine identity (AienMachineId)", merge `16f8518` (01:33Z). Canonical `AienMachineId` in `src/runtime/aien_machine_id.{c,h}`, byte-identical to Aienux ADR 0014 `machine_id_digest`; `rx_argus` stamps it when configured. Satisfies the F5 "stable Machine identities" bullet only. Test `test-machine-identity` in rx-host CI.
- `aien-spark/omega#114` "M20 A7: canonical Cortex, World execution recording", merge `43dcb04` (01:37Z). omega `rx_cortex` gains an append-only journal with verified replay, a single writer and typed recall; `rx_cortex_record` records every World crumb through one optional recorder hook in `rx_world.c`. Advances F3 and H2. The PR declares `rx_cortex` canonical and documents sovereign-core `cortex-rs` and `aienos-cortex` as non-authoritative; under `doctrine/ARCHITECTURE.md` §2.8 an ownership move still needs an accepted ADR or R16 gate result, so the Cortex owner remains formally unrecorded.
- `aien-spark/omega#115` "M20: canonical Capability Graph and Skill Router", merge `135d1c2` (01:52Z). `rx_capq` promoted to the canonical runtime Capability Graph (stable keys, upsert, availability/withdraw, 188-byte wire record, machines keyed by `AienMachineId`); new `rx_skillroute` binds one real `AG_SKILL` node. Advances F1 and F2 at host level (F1 credentials/references and Fabric-fed availability not implemented). Entries marked FABRIC-sourced are a record type only; no Fabric feeds them.
- `aien-spark/omega#116` "M20 production J-Space: stable ids, limits, durable checkpoints, World-safe staging", merge `529ebfa` (02:04Z). Generation-checked ids, limits, durable checkpoint, staged branches. Advances F4 as a local branch store only; World-level candidate forking and selected-branch externalization are not wired. Machine placement `JsHome` is a 32-byte placeholder, every remote operation returns `JS_ERR_REMOTE`, and there is no remote transport. World commit does not yet call `js_branch_seal` / `js_space_reclaim_staged` (open interface request from the PR; the test drives it from outside World code).
- `aien-spark/omega#117` "docs: E1 numeric closure gap table", merge `c2160f5` (02:30Z). omega `docs/numeric/E1_GAP_TABLE.md`: of the E1 items, 1 covered, 7 partial, 4 missing. E1 (§8) is not closed; see the E1 note.
- Architecture docs: `aien-spark/aien-architecture#70` (runtime freeze lifted, `e89ba94`) and `#72` (M19 accepted status word, `74f666b`) merged before these.
- Not changed by these merges: no Fabric (F5 membership, leases, placement, failure recovery); no remote J-Space; none of the new modules is in the R13 living-system build; no roadmap milestone closes. (Superseded in part by the 2026-10-01 push addendum below: COMPOSITION-2 brings the composition modules into the R13 living build, host only.)

Addendum, 2026-10-01 push (merge times UTC; each merge checked with `gh pr view`; status words are the receipts' own):

- COMPOSITION-2 (successor to COMPOSITION-1; not roadmap M20): `aien-spark/omega#121` merge `5c403f0` (Skill Router end to end, fail-closed routing modes, World commit binder `rx_world_set_binder`), `#125` merge `f099141` (causal path World -> J-Space -> AEGIS -> commit -> Cortex, OLD-or-NEW crash recovery, 14-step gate), `#126` merge `4f8485b` (composition modules in the R13 living build; `rx_compose_attach` runs the composition inside the living World). Verdict: host PASS (`test-r13-host` HOST_PASS_NON_SILICON including "composition inside the living World: PASS"; `test-composition` 471/0; `test-skillroute-compose` 118/0; 14/14 steps over two runs with equal digests). Authoritative receipt omega `evidence/COMPOSITION-2/ca74b119bbb9008306638b68ae0e82f31d05c4c9ee35ba2b5bb0991f787778f6.json` (commit `b4199ab`). GPU tier NOT_RUN (silicon variant of the composition phase not built or run; a GPU-tier lane is in progress). Known limits: one composition per World (fixed subjects 200..204), reactions cannot be unregistered, Fabric not wired in.
- Cortex ownership: ADR 0022 (`aien-spark/aien-architecture#75`, `6c06e50`) records omega `rx_cortex` as the canonical Cortex owner under `doctrine/ARCHITECTURE.md` §2.8.
- Fabric F5-0 interface: `aien-spark/omega#123` merge `a18ec6b`; spec `aien-spark/aien-architecture#78` merge `40c17de` (`docs/plans/fabric/F5_0_FABRIC_INTERFACE.md`, not a master plan). Verdict: PASS, host-only loopback (`make test-fabric` 318 checks, 0 failures; receipt omega `evidence/F5-0/e419a00b54d52b7307cada39d29e501d8a776a100471e0c2a2c41dfd84753858.json`). Not in omega `all`/`test`/R13 and not yet in the living system; no network transport, no AEGIS send gate, HMAC stand-in for the TRUST-1 owner-key signature. BLOCKED_OPERATOR: aienos ADR 0010 (Fabric identity/advertisement) is still Proposed.
- M23 G1 search-trace corpus + G3 sealed-holdout format: `aien-spark/omega#122` merge `ce7821d`. G1 corpus capture PASS (12 tasks, 3072 steps, corpus digest `c2700f22...`; receipt omega `evidence/M23/receipts/m23-corpus-ee4982119af7244086187c9b643cb9c1823c6b0a2b796f861d2d4077edb5256d.json`, commit `12b4d6e`). G3 commitment format PASS (format, tests and spec only; nothing sealed). M23 training NOT_RUN (waits on M22). G3 sealing BLOCKED_OPERATOR (secret salt, storage place for the sealed set, owner-key signature of the public commitment).
- E1 WP-A scalar contract, CPU tier: `aien-spark/omega#124` merge `d3194f6`. 23 E1 scalar ops (predicates/select, F2I/F2U, I2FP_U32, F16 and BF16 conversions, FFMA_V) with reference, CPU-tier and second-oracle derivations; `make test-numeric-cpu` PASS_EXCEPT_DECLARED_CHIP_ONLY; exhaustive 2^32 sweep of 9 unary ops, 0 mismatches. GB10 tier: the 23 ops are not encoded and are refused before submission; GB10 gate NOT_RUN. E1 stays not closed; roadmap M20 `OMEGA_TENSOR` remains PLANNED.
- Aienux TRUST-1 Phase B + M5: `aien-dev/aienux#182` merge `2d9a368` (one qualification entrypoint), `#183` merge `84de088` (native C AES-256-GCM-SIV/POLYVAL/HMAC), `#185` merge `513d653` (Gate 5 swTPM policy simulation; simulation PASS, gate BLOCKED_OPERATOR), `#186` merge `4492ca9` (native C envelope, anchors, identity separation, recovery), `#187` merge `929a720` (gate matrix + first receipt). Receipt aienos `evidence/trust1_m5_qualification_5a5de9c1b256ea54f35c78697ae3b88c010729eca7ca7ac2ac622820184e5efd.json` (recorded at commit `ddf549f`): verdict NOT_QUALIFIED, pass 10 / blocked 10 / missing 6 / not_run 2 / fail 0 of 28. TRUST-1 and M5 are NOT_QUALIFIED. Operator steps are listed in aienos `docs/TRUST-1-OPERATOR-STEPS.md`.
- Ed25519 in C: `aien-dev/aienux#188` merge `913b962` (`native/sig/`, RFC 8032 vectors, own SHA-512). PASS as a host-tested software primitive; not yet wired into M5 migration authorization or M23 G3 records, so the receipt row `m5_migration_owner_signature` stays MISSING_IMPLEMENTATION until it is.
- Aienux M6-A hosted C network stack: `aien-dev/aienux#184` merge `999b5aa`. M6A_NET_HOST: PASS (host only; no QEMU, no hardware, TEST identity only); receipt aienos `native/net/receipts/m6a_net_host_30de56f02d33bc346309173c67638a581c6cf1442a121f6f0f47fa42027de14d.txt`. Native NIC binding, production identity/secure transport and physical NIC qualification are not done.
- Roadmap: `aien-spark/aien-architecture#77` merge `68b3dbb` aligned the `doctrine/ROADMAP.md` §3 M19 note with the table (COMPLETE / CORRECTIVELY REQUALIFIED).
- Not changed by these merges: no roadmap milestone row changes; Aienux M5 and M6 and roadmap M20 and M23 are not closed; nothing is qualified on silicon or Machine 1.

Addendum, 2026-10-01 push, later merges (Lane 23 reconciliation; every PR checked MERGED or OPEN with `gh pr view`, every in-repo receipt path checked on main with `gh api .../contents`; status words are the lanes' and receipts' own):

- Aienux M5 owner-signed migration record: `aien-dev/aienux#189` merge `6bcef8a` (native C Ed25519 from `#188`). AIENOS_M5_MIGRATION_SIG: PASS with TEST keys only; the real-owner row is BLOCKED_OPERATOR (offline key ceremony). Receipt aienos `evidence/trust1_m5_qualification_f21f2c038946093a01f3d6553b5bc1a82d8e6ac0bfbb6b36ed4e7a932a9df709.json` (commit `93614ba`, QEMU checks ran): NOT_QUALIFIED, pass 15 / fail 0 / not_run 0 / blocked 11 / missing 5 (31 rows).
- Aienux C disk layer and C Store engine: `aien-dev/aienux#190` merge `811bbc0` (C block layer + freestanding NVMe driver; AIENOS_DISK_NATIVE and AIENOS_STORE_NVME_QEMU PASS), `#191` merge `697391f` (C twin of System Store v1 + sealed Store; AIENOS_STORE_NATIVE PASS, Rust-compatible bytes). Receipt aienos `evidence/trust1_m5_qualification_6fd36c3012ad792862e6098492ae78d7b091c5fada8af73c7c60e6a8f544a650.json` (commit `c89e68c`, QEMU off): NOT_QUALIFIED, pass 15 / fail 0 / not_run 3 / blocked 11 / missing 5 (34 rows). Both receipts are kept. The production 512-byte Store row stays MISSING_IMPLEMENTATION: no kernel wiring, no physical SSD run, no Gate 6 anchor, no key rotation. Owner steps are listed in aienos `docs/TRUST-1-OPERATOR-STEPS.md`.
- Aienux M6-B secure transport (hosted): `aien-dev/aienux#192` merge `08cb905`, AIENOS_NET_SECURE: PASS (hosted only, TEST keys plus seeded entropy; X25519 + Ed25519 handshake, AES-GCM-SIV records); receipt aienos `native/net/receipts/m6a_net_host_83748f32165c969f2b903eefb4f975a2f4900035cc234a2b31ddfe04941166d6.txt` (commit `4017b8e`). Resend jitter in the M6-A control channel: `#193` merge `8d511d6`, PASS (hosted); receipt `native/net/receipts/m6a_net_host_b266e16da256456c91dae44ede2c47cbd7cbd830473cf9bc56f9541d0d876007.txt` (commit `d4bd682`). No native binding, no real keys, no timing measurement, no physical NIC qualification.
- Fabric format v2 (64-byte, Ed25519-sized signature field): `aien-spark/omega#137` merge `1299b19`; receipt omega `evidence/F5-0/4cf465c70b477759c85c330db75066af8feab80585c7688f03004a20722557d8.json`, F5_0_FABRIC_LOOPBACK PASS (host). Signatures are still the HMAC stand-in until TRUST-1.
- COMPOSITION-2, continued: `aien-spark/omega#132` merge `ff2af05` (a simulated second machine's Skill used through Fabric F5-0 inside the living World), `#131` merge `f7b22f1` (GPU tier of the 14-step gate, 14/14 x2 on the GB10, no CUDA; receipt omega `evidence/COMPOSITION-2/b6d6eed1b92fda28226e0bd21c8ad5d598e6f85a89c7a80748e28c00f8542686.json`), `#133` merge `c6cf052` (close waits for its own steps), `#139` merge `4aa71bf` (close reclaims everything; up to two isolated compositions per World, isolation, not a queue), `#135` merge `80da85c` (Fabric phase in the R13 silicon build), `#142` merge `18226b2` (receipts and `evidence/COMPOSITION-2/INDEX.md`). Authoritative host gate receipt omega `evidence/COMPOSITION-2/3f43152b2da43bd1b16349bd60aec2f99eb8eab241378ec11e4a1f76747d56aa.json` (PASS 14/14 x2, commit `4aa71bf`; supersedes `ca74b119...`, which is kept). R13 silicon receipt `evidence/COMPOSITION-2/4957ef16e1e53543c8b74ef297d7129cd238e4459c8c84f27c3a6719ac08c0bc.json`: R13_LIVING_SYSTEM SILICON_PASS_UNBOUND, Fabric phase PASS; the second machine is an in-process loopback stand-in, not a network or TRUST-1 qualification.
- M23 G3 commitment signing: `aien-spark/omega#130` merge `7fb59d3` (vendored native Ed25519; PASS with TEST keys; unsigned bytes unchanged). Owner signing and sealing stay BLOCKED_OPERATOR.
- E1 rows: WP-D reductions `aien-spark/omega#134` merge `c54d492` (frozen-order SUM/MAX/MIN/MEAN; `make test-numeric-reduce-cpu` PASS_EXCEPT_DECLARED_CHIP_ONLY; GB10 SUM chip parity PASS, 60 cases, receipt omega `evidence/E1-REDUCE/be9d61cec1379bf721e0c16f1650fa46481e07c7eda82cda106195c04e324923.json`, added to main by `#143` merge `0580ef8`; GB10 MAX/MIN/MEAN MISSING_IMPLEMENTATION). Corrected 2026-10-01 (Lane 33): `#141` (E1 row 7, standalone GB10 FP32 DIV and SQRT) merged `6b14354` and `#127` (E1 WP-B transcendental sequences, CPU tier) merged `7a5a13c`; they were not open when this addendum merged. Still OPEN: `#136` (roadmap M20 `OMEGA_TENSOR` semantic layer + CPU realization, not qualified). E1 is not closed; see the Lane 33 addendum below.
- M22 substrate and E5 provenance: `aien-spark/omega#140` merge `54826a3`; receipt omega `evidence/M22/receipts/eaa0cdeae9f348b19b80377baaeb5e5dea6a6577e9385e7a2a3c15caab24c5c8.json`: substrate tests PASS; "M22 NOT QUALIFIED: optimizer substrate + SGD path only; no tensor/autodiff integration (waits M20/M21)".
- Estimation v3: `aien-spark/omega#129` merge `d78fd11`, `ESTIMATION_CALIBRATION (v3) = FAIL` at Phase A, sealed run NOT_RUN (omega `docs/estimation/receipts/est3c-v3/RESULT.md`; params sha256 `6be9c829...`); recorded in `aien-spark/aien-architecture#80` merge `ac83f0d`. v4: INCONCLUSIVE (omega#153 merged 2026-10-01); v5 in progress (omega#170, open). Attempts 1, 2 and 3 were VOID (foreign host builds/tests inside the quiet windows), no verdict. EST-3 stays FAILED on main (v1, v2, v3). EST-4 and EST-5 stay blocked.
- Omega CI coverage: `aien-spark/omega#138` merge `d6837d4` and `#145` merge `4c8ca18` (host-suites-2). Corrected 2026-10-01 (Lane 33): host suites run on pull requests against the PR head commit, not the merge result; `host-suites.yml` (searchtrace, estimation, numeric-cpu, train, compiler) and `rx-host.yml` do not run on pushes to main, so a green main covers only host-suites-2 and turing-yield. No CI job runs `test-numeric-transc` (the `#127` transcendentals), `test-divsqrt-*`, `test-language`, `test-m6` to `test-m17` or `test-tensor`. No branch protection on omega, aienos, aien-architecture or physics main; physics has no workflows. Test-only fix of the flaky `test-empirical` check: `#128` merge `ee89461`.
- Not changed by these merges: no roadmap milestone row changes; TRUST-1, Aienux M5 and M6, roadmap M20, M22 and M23 are not closed; nothing here is qualified on Machine 1.

Addendum, 2026-10-01 push, Lane 33 reconciliation (live main checked about 12:30Z to 13:30Z: omega `07004a8`, aienos `c3878bb`; every PR checked with `gh pr view`, every receipt read on main; status words are the receipts' own; no status is raised by this addendum):

- E1 numerical closure, continued: `aien-spark/omega#143` merge `0580ef8` (E1 chip receipts into `evidence/`), `#147` merge `2d8cd68` (WP-C batch 1: GB10 encodings for the 23 WP-A scalar ops; Gate 5 chip PASS receipt omega `evidence/OMEGA-NUMERIC-0/f4f6d362...json`; an earlier Gate 5 chip FAIL, receipt `d40f37f9...`, was fixed by `a21eeae`), `#152` merge `07004a8` (GB10 DIV and SQRT on the main numeric path; chip receipt `evidence/OMEGA-NUMERIC-0/dafb645a...json`, PASS, run on PR candidate `7852570`, not re-run on the merge commit; also fixes a stack overflow in the Gate 5 test introduced by `#147`). Against the six E1 exit requirements in §8: requirement 2 (comparison/select/conversion, scalar) is met; requirement 4 (defined division/sqrt) is met on the GB10 main path at candidate `7852570`; requirements 1 (general load/store; only fixed forms exist), 3 (reductions; GB10 MAX/MIN/MEAN exist only on an omega branch with no PR and no receipt) and 5 (transcendentals; `#127` is CPU only, bounded-ulp, not in the op table, no GB10 kernels, no receipt, and no CI runs its suites) are not met; requirement 6 (CPU/GB10 parity) is partial. At the 2026-10-01 review, before `#152`, 1 of 6 was met; now 2 of 6. **E1 stays PARTIAL, not closed.** The exact-vs-bounded wording of requirement 5 is an owner decision pending in `aien-spark/aien-architecture#76`; this plan does not resolve it. (Superseded 2026-10-01: decided, see E1 status below.)
- Omega Systems Core compiler slice: OSC-1 `aien-spark/omega#144` merge `b81f850` (parse -> typed IR -> AArch64, host receipt) and OSC-2 `#148` `0abdb08` (checked requires/ensures contracts), `#149` `845dce4` (fixed-layout structs), `#150` `c773622` (arenas on the OSC-0B memory model), `#151` `7e713e3` (legacy AArch64 writer refuses out-of-range fields). State: IMPLEMENTED / NOT QUALIFIED, host receipts only. Not self-hosting; no general Omega compiler; no production code is compiled by it. OSC-2 delivered less than ADR OMEGA-SYSTEMS-CORE-0000 and audit III.7 assigned it: the aienos ADR 0013 u64-generation amendment, the II.6 identity break, generational handles (moved to OSC-3, not merged) and the Crumbline migration are not done.
- Aienux C kernel (Rust-to-C port, D phase): `aien-dev/aienux#194` `34c6053` (core boots in QEMU via UEFI), `#195` `ba7b75d` (NVMe, capability + ARGUS, sealed C Store), `#196` `4d9bdb2` (CK gate runner, parity table), `#197` `e9f5b3a` (SMMUv3), `#198` `ff57d33` (NVMe shutdown), `#199` `470c160` (Store record v2 nonce/rollback fix), `#201` `0d0efa5` (M3 isolation), `#202` `60f3280` (ck-kernel CI on the GitHub ARM64 runner, still QEMU), `#203` `9807281` (virtio-net hook + CK NET gate), `#204` `c3878bb` (P2_ARTIFACT loader). Newest gate receipt aienos `evidence/ck_gates_bb4040322b026f5f561733fdcaf900770070f2281800b0e3603c2aa2c670b7ff.json` (commit `4f56a96`): NOT_ALL_GATES_PASS, 9 PASS / 0 FAIL / 5 NOT_RUN of 14; NOT_RUN: M0_ROLLBACK, M4_STORE_CRASH, M4_CONTINUITY, M4_RECOVERY, KEYBOARD (no C implementation yet; M0_ROLLBACK is missing despite the `#204` title). The receipt states "QEMU emulator runs only ... no physical qualification is claimed". State: IMPLEMENTED / NOT QUALIFIED, QEMU only, single core, TEST keys only. Rust-to-C port order (`docs/plans/RUST_TO_C_MIGRATION.md` §6 item 1, listed there as open): taken in practice as bottom-up, crypto -> store -> kernel, with no C-calls-Rust bridges (crypto `#183` `84de088`, Ed25519 `#188` `913b962`, disk + Store `#190` `811bbc0` / `#191` `697391f`, then the kernel series from `#194`); the C boot loader (signatures, A/B, rollback) is not started. Taken under Drake's standing "go with the recommendation" rule; no separate owner record exists. §6 item 2 (own Ed25519 in C) was likewise executed by `#188`.
- TRUST-1 / M5 newest receipt: aienos `evidence/trust1_m5_qualification_3358bc2585f0982e1dfbcd0f5ed2fe077847332591782edff8974f0da9caeded.json` (commit `5a3a05c`): NOT_QUALIFIED, 37 rows: pass 20 / fail 0 / not_run 1 / blocked 11 / missing 5. It is stale: it ran before `#197` (SMMU), `#199` (Store record v2), `#201`, `#203` and `#204`, and its Store-kernel row used the QEMU-only unsafe DMA bypass. No TRUST-1 receipt exists for current aienos main; a rerun (software + QEMU) is owed.
- Roadmap M20, M22, M23: M20 `OMEGA_TENSOR` is an open draft (`aien-spark/omega#136`, not merged, no CI run, no receipt); M22 substrate (`#140`) is NOT QUALIFIED per its receipt; M23 corpus (`#122`) PASS, training NOT_RUN. Table rows stay PLANNED (see `doctrine/ROADMAP.md` notes).
- Regression record: `aien-spark/omega#139` (`4aa71bf`, commit `d717af3`) made R16 negative mutant c7 stop matching (35/36 caught) for about 1.5 h; `#146` (`520c895`) retargeted it (36/36) and added the R16 mutants to host-suites-2 CI. The R16 guard code itself was intact.
- Not changed: no roadmap milestone row changes; E1, TRUST-1, Aienux M5/M6, roadmap M20 to M24 are not closed; nothing is qualified on Machine 1.

## 3. Program rule

Do not build higher layers on a lower layer whose qualification is known to be misleading.

The critical path is therefore:

```text
CONTROL THE PLAN
    ↓
M19 CORRECTIVE QUALIFICATION
    ↓
FORGE V1 BOUNDARY
    ↓
Aienux TRUST + IDENTITY
    ↓
OMEGA NUMERICS / TENSORS / AUTODIFF / OPTIMIZER
    ↓
Aienux NATIVE PATH (NEXT-PHASE-3 order) -> NATIVE INFERENCE -> PERSISTENT AGENT (networking runs beside it, not before it; decided 2026-10-08)
    ↓
BELIEF / ESTIMATION FOUNDATION (ADR 0020: EST-0..EST-3 calibrated, then EST-4..EST-5 into World and the cost model after R16)
    ↓
CAPABILITY GRAPH + WORLD + J-SPACE + FABRIC
    ↓
AIEN_0 + GUIDED SYNTHESIS + ABSTRACTION DISCOVERY
    ↓
INTEGRATED AIEN + CORTEX + RSI
    ↓
SELF-HOSTING / SOVEREIGN CLOSURE
    ↓
PHYSICS ZERO
    ↓
GENERAL AIEN + SUCCESSION
```

DUAL constraint pricing (ADR 0031, Lane 8) is not a step on this path. It consumes the BELIEF / ESTIMATION FOUNDATION (production influence waits on EST-4, EST-5 and EST-7), feeds J-Space, the schedulers and Evolution Arena, and runs beside EST-8 to EST-10, not in front of them. It is not roadmap M22 `OMEGA_OPTIMIZER`.

## 4. Phase A — Project control and architecture cleanup

### A1. Consolidate plan authority

- Keep this file as the only whole-system implementation plan.
- Keep `doctrine/ROADMAP.md` as the milestone/status registry.
- Keep `doctrine/ARCHITECTURE.md` as the architecture authority.
- Archive every superseded system-wide master plan.
- Mark component-local plans as subordinate to whole-system authority.
- Add agent instructions that forbid treating archived plans as current.

**Exit gate:** an agent can answer “what should I build next?” from these three files without consulting another master plan.

### A2. Complete PHYSICS -> FORGE terminology migration

- Ratify ADR 0014.
- Use FORGE for current machine realization/lowering.
- Preserve old PHYSICS milestone IDs, receipts, artifact names, and Git history.
- Rename live APIs from authority language to realization language.
- Rename the GitHub repository from `physics` to `forge` when repository administration is performed.
- Do not manufacture compatibility by rewriting historical evidence.

**Exit gate:** current code/docs say FORGE for the live subsystem; PHYSICS appears only in historical compatibility/evidence contexts.

## 5. Phase B — M19 corrective qualification

M19 is reopened before M20.

### B1. Evidence integrity

- Receipts are append-only/content-addressed.
- Old milestone reruns cannot overwrite old receipts.
- Test counts are derived from observed execution.
- Candidate Git commit, binary, manifest, hardware descriptor, realization identities, actual gates run, and actual results are bound into the receipt.
- Hardware identity is probed from the machine rather than asserted by a source constant.
- Qualification code and receipts are separated so qualifying a candidate does not modify the candidate tree.

### B2. Resident accelerator correctness

- Implement complete allocate/use/revoke/free lifecycle.
- Measure actual coherent/device allocation state, not only CPU RSS.
- Make completion monotonic and dispatch commit exactly-once.
- Keep queue sequence identity distinct from completion-payload identity.
- Test duplicated completion, completion skip-ahead, timeout races, error-after-success, cancellation, teardown with work in flight, stale handles, and repeated allocation cycles.
- Run a long silicon soak proving flat resource use.

**Exit gate:** M19 is requalified with immutable evidence and no known resource-lifecycle or exactly-once defects.

## 6. Phase C — FORGE v1

FORGE becomes a typed machine-realization subsystem.

### C1. Boundary

```text
OMEGA RealizationRequest
        ↓
FORGE MachineDescriptor + realization search
        ↓
Candidate Realization
        ↓
AEGIS contract/invariant verification
        ↓
Hardware submission
        ↓
Execution evidence + machine facts
        ↘
         OMEGA / AIEN feedback
```

### C2. Responsibilities

FORGE owns:

- machine discovery normalization;
- physical lowering;
- code generation backend integration;
- register/allocation/layout planning;
- memory placement;
- accelerator queue realization;
- DMA/IOMMU/device realization;
- machine-specific scheduling and autotuning;
- feedback of physical constraints and alternatives.

FORGE does not own human intent, semantic truth, capability policy, or learned planning.

**Exit gate:** Omega can request a realization without importing Forge implementation internals directly.

### C3. Substrate-neutral realization (ADR 0018, workstream AR0–AR7)

ADR 0018 (ACCEPTED, merged 641bd3c) extends FORGE from the digital CPU+GPU Machine to any physical substrate (analog, neuromorphic, FPGA/CGRA, optical/photonic, future) attached as a capability provider. AR0–AR7 are **workstream gates, not roadmap milestones**; they carry no M-number and do not reorder §17. Supporting documents: `docs/plans/analog-realization/` (NOT A MASTER PLAN).

| Gate | Scope | Blocked on |
|---|---|---|
| AR0 | ADR 0018 accepted and merged | **PASS:** Accepted by operator Drake Stapleton, merged 641bd3c |
| AR1 | FORGE substrate-neutral descriptor contract (V2 descriptor + evidence, KATs, v1 KAT digest wrapped) | **PASS:** V2 contract in `physics#16` (`1f7c321`), C1 foundation in `physics#13` (`5969159`), combined gates pass |
| AR2 | Analog **simulation** provider + digital oracle parity, receipts `SIMULATED_DEVELOPMENT` | **PASS:** `aien-spark/physics#21` (`d52759d`, 2026-09-30), `forge/analog-sim/`, 52 checks, receipt `evidence/AR2/808e79f8…b073.json`, every record `SIMULATED_DEVELOPMENT` (status recorded 2026-10-04 after audit) |
| AR3 | Calibration, uncertainty and evidence qualification | AR2. Same file rule as AR2 |
| AR4 | First physical analog operation (matvec, digital oracle vs physical analog, same contract) | AR3 + R16 closed (`aien-spark/omega#68`) + an operator decision on a physical device |
| AR5 | Omega multi-substrate empirical selection | `aien-spark/omega#60` landed + R16 closed |
| AR6 | Fabric-connected analog Machine | Phase F5 (Fabric) |
| AR7 | J-Space / RSI multi-substrate optimization | Phase H3 (RSI optimization loop) |

Order inside the existing sequence: V2 contract landed early in physics#16, but AR1 completion follows the C1 FORGE boundary (physics#13); AR2-AR3 run beside Phase C/E without touching Omega runtime code; AR4-AR5 follow R16; AR6 follows F5; AR7 follows H3.

**Realization-form IR (ADR 0034, ACCEPTED 2026-10-04 by the orchestrator under operator delegation, revocable by the operator; extends ADR 0018 / 0019; NOT A MASTER PLAN):** workstream gates FORM0 to FORM4 run beside C3 and carry no M-number. FORM0 (form IR, `LINEAR_OPERATOR`, two lowerings of one contract, host gate) is **PASS**: merged as `aien-spark/physics#46` (`dcc7c21`, 2026-10-04; new files `forge/form/`, receipt `evidence/FORM0/ca1f0847…f7c4.json`, `SIMULATED_DEVELOPMENT`); FORM1 (form-aware selection record, test-side) follows FORM0; FORM2 (`ENERGY_FUNCTIONAL` reference) waits on an Omega `solve_optimization` contract (MA-3); FORM3 (non-exact kinds in `rx_contract`, capability-based eligibility replacing `RX_COG_HW_*`, explicit cost-model blob versioning) is the AR3 / AR5 / MA-5 Omega seam and waits on ADR 0020 EST-3; FORM4 is AR4 (physical device, operator decision). No gate here changes FORGE V2 bytes, Omega identities, routing, the cost model or authority.

**Exit gate (AR4):** one matvec realized on a physical analog substrate satisfies the same SemanticResultContract as its digital oracle, with bounded error, repeatability, a fresh bound calibration, complete evidence, no authority bypass, no vendor identity in the semantic program, clean digital fallback, and no way for a faulted device to corrupt the World.

## 7. Phase D — Aienux trusted substrate

Continue the Aienux component roadmap without redefining this plan.

**Order (decided by Drake 2026-10-08):** D1 to D4 below are requirement lists, not a sequence. The order in which they are closed is the NEXT-PHASE-3 order. The old sequence M5 -> M6 -> M7 -> M8 is SUPERSEDED. See the addendum "2026-10-08 (late): native work order decided" for the order, where each D item lands in it, and the authorization boundaries.

### D1. M5 encryption and identity

(Naming note 2026-10-08: this is Aienux M5. The roadmap's M5 in `doctrine/ROADMAP.md` is Omega `OMEGA_AARCH64`, a different milestone. Say "Aienux M5" or "Omega M5" when it is not clear from context.)

Finish and qualify:

- owner-controlled key hierarchy;
- sealed volume keys;
- AES-256-GCM-SIV object envelopes;
- anti-rollback anchors;
- migration authorization;
- production/test identity separation;
- deterministic recovery;
- owner-signed trust chain on Machine 1.

Resolve hardware qualification blocks instead of bypassing them.

Status 2026-10-01: NOT_QUALIFIED. Native C crypto, envelope, anchors, identity separation and recovery are merged and host-tested (`aien-dev/aienux#183` `84de088`, `#186` `4492ca9`); first receipt `evidence/trust1_m5_qualification_5a5de9c1...json` (`#187` `929a720`): pass 10 / blocked 10 / missing 6 / not_run 2. Key hierarchy is BLOCKED_OPERATOR (TRUST-1 Gate 3 owner key ceremony); sealed volume keys, Store-wired envelopes and the owner-signed chain on Machine 1 are MISSING_IMPLEMENTATION. In-house Ed25519 exists (`#188` `913b962`) but is not yet wired into migration authorization.

Status 2026-10-01, later: still NOT_QUALIFIED. Owner-signed migration record merged with TEST keys (`aien-dev/aienux#189` `6bcef8a`; real-owner row BLOCKED_OPERATOR); C disk layer and C Store engine merged (`#190` `811bbc0`, `#191` `697391f`), production 512-byte Store row still MISSING_IMPLEMENTATION. Latest receipt `evidence/trust1_m5_qualification_6fd36c30...json`: pass 15 / not_run 3 / blocked 11 / missing 5; the QEMU-complete receipt `f21f2c03...` shows not_run 0. Owner steps: aienos `docs/TRUST-1-OPERATOR-STEPS.md`. See §2 later-merges addendum.

Status 2026-10-01, Lane 33 correction: the newest receipt is aienos `evidence/trust1_m5_qualification_3358bc25...json` (commit `5a3a05c`): NOT_QUALIFIED, 37 rows, pass 20 / fail 0 / not_run 1 / blocked 11 / missing 5. It is stale (predates SMMU `#197`, Store record v2 `#199` and the later C kernel merges; its Store-kernel row used the QEMU-only unsafe DMA bypass); a rerun on current main is owed. The C kernel exists (QEMU only, see §2 Lane 33 addendum) but every C kernel image uses TEST Store keys and a TEST machine id; no production key path exists.

Status 2026-10-02: ADR 0016 Amendment 1 (decided by Drake, Option B). FORGE is a realization and memory policy, not a step in how Omega accepts a reaction result. The accept chain is World -> J-Space -> compose.verify -> commit -> Cortex (omega docs/runtime/COMMIT_A_REACTION_DESIGN.md, 35af57d). Flow lines in this plan that list Forge before AEGIS or World commits are dependency order for hardware realization, annotated inline.

### D2. M6 minimal networking

Build the minimum native networking needed by the system:

- device ownership and discovery;
- bounded driver authority;
- Ethernet/IP/routing;
- secure transport;
- service discovery sufficient for Fabric later;
- deterministic failure/recovery.

Status 2026-10-01: M6-A hosted C network stack merged (`aien-dev/aienux#184`, `999b5aa`): Ethernet/ARP/IPv4/UDP, virtio capability parsing and a TEST-identity control transport; M6A_NET_HOST: PASS (host only; no QEMU, no hardware). Native NIC binding needs a C kernel; secure transport needs the M5 key hierarchy; physical NIC qualification follows TRUST-1 Gate 7.

Status 2026-10-01, later: M6-B secure control transport merged (`aien-dev/aienux#192`, `08cb905`), AIENOS_NET_SECURE: PASS (hosted only, TEST keys); resend jitter (`#193`, `8d511d6`) PASS (hosted). Native binding, production keys and physical NIC qualification are still not done.

Status 2026-10-01, Lane 33: native binding exists in QEMU only. `aien-dev/aienux#200` (`d75a266`) virtio-net attach + split-virtqueue driver; `#203` (`9807281`) C kernel net hook and the CK NET gate, PASS in QEMU (slirp UDP round trip; receipt `evidence/ck_gates_bb404032...json`). IMPLEMENTED / NOT QUALIFIED: polled, no interrupts, no physical NIC, TEST keys; the SMMU window for virtio-net is programmed but not enforced (VIRTIO_F_ACCESS_PLATFORM is not negotiated).

### D3. M7 native CPU inference

- Move the stable inference contract behind an Aienux platform boundary.
- Run without Linux syscalls under the native configuration.
- Bind model/tokenizer/weight identities.
- Preserve sequence/KV/Cortex continuity contracts.
- Compare against a frozen reference oracle.

### D4. M8 persistent-agent proof

First public whole-system proof:

1. power on;
2. Aienux boots without Linux underneath;
3. local model and AIEN runtime start;
4. user interacts;
5. Cortex stores a meaningful fact;
6. power off;
7. power on;
8. the same provisioned agent identity resumes and recalls it;
9. recovery remains possible with the model unavailable.

**Exit gate:** persistent agent continuity is a demonstrated machine property, not a diagram.

## 8. Phase E — Omega sovereign training substrate

This lane can proceed in parallel with Aienux D1-D3 once M19R/Forge boundaries are stable.

### E1. Numerical closure

Before tensor training:

- general FP32 load/store/arithmetic;
- comparison/select/conversion;
- reductions;
- defined division/sqrt behavior;
- Omega-owned frozen transcendental sequences where needed, each with a declared error bound (ADR 0018 `BOUNDED_DETERMINISTIC`, not `EXACT`) and bit-identical CPU/GB10 parity; DIV and SQRT stay correctly rounded;
- CPU/GB10 parity under frozen numeric contracts.

Status 2026-09-30: not closed. omega `docs/numeric/E1_GAP_TABLE.md` (`aien-spark/omega#117`, `c2160f5`) maps these items to merged Gate 5 evidence: 1 covered, 7 partial, 4 missing; largest gaps are division/sqrt on GB10, the transcendental set with GB10 kernels, and reductions beyond one warp. EXP/LOG are frozen and error-bounded (EXP within 40 ulp), not exact. 2026-10-01: the transcendental bullet above was changed from "exact sequences" to declared bounds by explicit owner decision (merge of this change); ADR 0018 keeps `EXACT` as the default for every other operation.

Status 2026-10-01, Lane 33: still not closed (PARTIAL). 2 of 6 exit requirements met (2 comparison/select/conversion; 4 division/sqrt on the GB10 main path, `aien-spark/omega#152` `07004a8`, chip receipt at candidate `7852570`); 1, 3 and 5 not met; 6 partial. Wording of the transcendental bullet: decided 2026-10-01 as bounded and bit-identical (Option 1, `aien-spark/aien-architecture#76`); requirement 5 stays unmet until the GB10 kernels and receipts exist. Details in §2 Lane 33 addendum.

Decision: Option 1 (bounded, identical), 2026-10-01, orchestrator on Drake's standing rule, reversible by adding exact variants. Each transcendental carries its declared maximum error in `omega docs/numeric/E1_TRANSCENDENTAL_CONTRACT.md` (new ops 2 to 3 ulp, observed 1 to 2; legacy EXP 40, LOG 4) and is bit-identical on CPU and GB10; RSQRT, DIV and SQRT stay correctly rounded. Note: the owner brief said "at most 2 ulp"; the contract's declared bounds are the authority and some are 3.

Status 2026-10-02: CLOSED. The E1 chip campaign ran on omega candidate `fb36109` (merged as `40d1ea37`, `aien-spark/omega#225`) with Physics `e95e3ed` (the `physics.lock` pin), clean trees. Consolidated receipt omega `evidence/E1-CLOSURE/e7851c69d34ac777a9436af16d0bdd5d69264c8528c62d562b600f5d89153061.json` (schema `AIEN_E1_CLOSURE_V1`, `tools/e1_combine.sh`, fail-closed) binds: Gate 5 PASS 26/26 with 47 GB10 parity lines (`evidence/OMEGA-NUMERIC-0/3b8f5995...`); reductions SUM/MAX/MIN/MEAN 380 cases 0 mismatches with MEAN dividing on the GB10 DIV kernel and the MEAN mutant killed; nine transcendental ops (EXP2, LOG2, SIGMOID, TANH, SIN, COS, ERF, GELU, RSQRT) bit-identical CPU/GB10 over all 2^32 inputs each under declared bounds (RSQRT, DIV, SQRT correctly rounded); general load/store 148 kernels PASS on chip; a candidate-to-main file manifest (every chip-class file byte-identical, the chip binaries rebuilt from main byte-identical to the receipts' binaries) and a host-tier rerun on main for the one differing host-class file. Six of six bullets met. Recorded exclusions: natural-base EXP/LOG have no GB10 kernel (not named by the bullets); Gate 5's expected-ID list does not carry the transcendental ops (their parity is in the `E1-TRANSC-GB10` receipts). Detail: omega `docs/numeric/E1_GAP_TABLE.md`, "Closure, 2026-10-02".

### E2. M20 OMEGA_TENSOR

- immutable semantic tensors;
- shapes, strides, layouts, views;
- generation-checked runtime storage;
- elementwise ops, reduction, broadcasting, transpose, general matmul;
- generalize tensor-core realization beyond narrow K/tile assumptions;
- no semantic in-place mutation.

### E3. M21 OMEGA_AUTODIFF

```text
Omega forward graph
    ↓ differentiate
Omega backward graph
```

The backward pass is ordinary Omega and uses the same Forge/AEGIS path. (Realization path only, not a commit step; ADR 0016 Amendment 1.)

### E4. M22 OMEGA_OPTIMIZER

- SGD first; Adam/AdamW after;
- updates write into shadow state;
- validation precedes one atomic generation switch;
- crash/fault injection must yield OLD or NEW, never half-updated.

Status 2026-10-01: substrate merged, M22 NOT QUALIFIED (`aien-spark/omega#140`, `54826a3`; receipt omega `evidence/M22/receipts/eaa0cdea...json`): shadow state with one atomic generation switch, crash tests at 8 fail points yield OLD or NEW, float32 SGD + momentum. No tensor or autodiff integration (waits M20/M21); faults are process crashes, not power loss.

### E5. Training provenance

Separate:

- per-dispatch execution provenance; and
- full parameter/optimizer state provenance at committed training steps.

Do not hash full model contents after every small kernel launch.

Status 2026-10-01: two-tier provenance (chained per-dispatch records, full digest only at commit) merged with the M22 substrate (`aien-spark/omega#140`, `54826a3`); not yet exercised by a real tensor training step.

**Exit gate:** a complete training step is deterministic enough to reproduce/verify and transactionally recoverable.

DIRAC-0 (PROPOSED, 2026-10-01; ADR 0023, `docs/plans/dirac/DIRAC-0-SPEC.md`) is a downstream consumer of OSC-2, E1, M20, ESTIMATION and TURING, not a milestone and not a new tensor, measurement, GPU-runtime or evidence system. It does not reorder E1 or M20. Its gate `DIRAC_PREP_FROZEN` is proposed, not passed; D0 waits on stable OSC-2 and E1 interfaces; D1B waits on a qualified M20 GB10 tier.

## 9. Phase F — Agency and composition

### F1. Canonical Capability Graph

One runtime graph of:

- providers;
- tools;
- skills;
- machines;
- models;
- credentials/references;
- requested capabilities;
- constraints;
- availability.

MCP is one provider adapter, not the system ontology.

Status 2026-09-30: implemented at host level as omega `rx_capq` (`aien-spark/omega#115`, `135d1c2`), machines keyed by `AienMachineId` (`#113`). Credentials and live provider advertisement over Fabric are not implemented; not yet in the living-system build.

Status 2026-10-01: in the R13 living build through COMPOSITION-2 (`aien-spark/omega#126`, `4f8485b`), host only. A host-only Fabric F5-0 interface (`#123`, `a18ec6b`) can land remote entries as `CQ_SRC_FABRIC` records, but it is not wired into the living system; credentials are still not implemented.

### F2. Skill Router

Skills are signed/versioned reusable procedures. Tools are atomic operations. The router selects procedures/capabilities without exposing raw provider sprawl to the model.

Status 2026-09-30: implemented at host level as omega `rx_skillroute` (`aien-spark/omega#115`, `135d1c2`): routes a requirement to a digest-pinned local skill or a remote provider record and binds one `AG_SKILL` action-graph node. Remote provider execution depends on Fabric, which does not exist.

Status 2026-10-01: end to end with fail-closed routing modes (withdrawn, stale generation, unavailable, machine mismatch, ended lease, digest pin, authority) in `aien-spark/omega#121` (`5c403f0`); runs inside the R13 living World via `#126` (`4f8485b`), host only. Remote provider execution still has no live Fabric.

### F3. World and effects

- World = branchable execution state.
- Cortex = durable epistemic memory.
- Effects begin as typed Omega effect programs.
- Forge realizes physical/external operations. (Realization policy, not a step in accepting a reaction result; ADR 0016 Amendment 1.)
- AEGIS verifies contracts.
- Effect Broker is a narrow protocol adapter.
- World commit binds selected branch, effect receipts, evidence roots, and identities.

Status 2026-09-30: World execution is recorded into omega `rx_cortex` through one optional recorder hook (`aien-spark/omega#114`, `43dcb04`). World commit does not yet bind J-Space branches (`js_branch_seal` / `js_space_reclaim_staged` are not called from World code), and the Cortex owner is not yet recorded under `doctrine/ARCHITECTURE.md` §2.8.

Status 2026-10-01: World commit binder (`rx_world_set_binder`, `aien-spark/omega#121`, `5c403f0`) binds the selected J-Space branch at commit; the causal path World -> J-Space -> AEGIS -> commit -> Cortex with OLD-or-NEW crash recovery is `#125` (`f099141`). Cortex owner recorded: ADR 0022 (`aien-spark/aien-architecture#75`, `6c06e50`) names omega `rx_cortex` canonical. Host PASS; receipt omega `evidence/COMPOSITION-2/ca74b119bbb9008306638b68ae0e82f31d05c4c9ee35ba2b5bb0991f787778f6.json`. GPU tier NOT_RUN.

Status 2026-10-01, later: the GPU tier of the 14-step gate ran and passed 14/14 x2 on the GB10 (`aien-spark/omega#131`, `f7b22f1`; receipt omega `evidence/COMPOSITION-2/b6d6eed1...json`), so the "GPU tier NOT_RUN" above is superseded. Close now reclaims everything and up to two isolated compositions run per World (`#139`, `4aa71bf`); authoritative host receipt `evidence/COMPOSITION-2/3f43152b...json`.

### F4. J-Space

- fork candidate Worlds;
- execute reversible alternatives;
- keep score dimensions explicit;
- prune dominated candidates;
- externalize only the selected verified branch.

Status 2026-09-30: production J-Space for local branches merged (`aien-spark/omega#116`, `529ebfa`): generation-checked ids, limits, durable checkpoints, staged branches. Remote operations return `JS_ERR_REMOTE`; machine placement is a placeholder; not yet in the living-system build.

Status 2026-10-01: COMPOSITION-2 explores two alternatives in J-Space, commits one verified branch and discards the other, inside the R13 living World (`aien-spark/omega#125` `f099141`, `#126` `4f8485b`), host only. Remote J-Space still returns `JS_ERR_REMOTE`.

Status 2026-10-01, later: the same J-Space path also runs with both Skills executed on the GB10 in the GPU tier of the gate (`aien-spark/omega#131`, `f7b22f1`). Remote J-Space still returns `JS_ERR_REMOTE`; the Fabric second machine is an in-process stand-in.

### F5. Fabric

After native networking:

- stable Machine identities;
- authenticated membership;
- capability advertisement;
- topology/latency measurement;
- leases;
- placement;
- failure recovery.

Start with coarse work units, not per-layer distributed inference.

Status 2026-09-30: not started. Only stable Machine identities exist (`AienMachineId`, `aien-spark/omega#113`, `16f8518`).

Status 2026-10-01: F5-0 interface PASS, host-only loopback (`aien-spark/omega#123`, `a18ec6b`; spec `aien-spark/aien-architecture#78`, `40c17de`; receipt omega `evidence/F5-0/e419a00b54d52b7307cada39d29e501d8a776a100471e0c2a2c41dfd84753858.json`): authenticated membership, capability advertisement, leases and loss withdrawal across three loopback machines. Not yet in the living system; no network transport (needs Aienux M6), no AEGIS send gate, HMAC stand-in for the owner-key signature, no topology measurement or placement. BLOCKED_OPERATOR: aienos ADR 0010 is still Proposed.

Status 2026-10-01, later: format v2 with a 64-byte signature field (`aien-spark/omega#137`, `1299b19`); a simulated second machine joins the R13 living World (`#132`, `ff2af05`) and runs in the silicon build (`#135`, `80da85c`). Still in-process loopback only: no network transport, HMAC stand-in signature, aienos ADR 0010 still Proposed.

**Exit gate:** one objective can be decomposed, explored across branches/machines, realized, verified, committed, and remembered through canonical typed interfaces.

## 10. Phase G — Sovereign learned search

### G1. M23 search-guide training corpus

Instrument synthesis deeply:

- parent/child candidate;
- transformation;
- semantic features;
- verifier outcome;
- realization outcome;
- measured cost/performance;
- prune/failure/success reason.

Learned guidance prioritizes search; verification still decides validity.

Status 2026-10-01: corpus capture PASS (`aien-spark/omega#122`, `ce7821d`; receipt omega `evidence/M23/receipts/m23-corpus-ee4982119af7244086187c9b643cb9c1823c6b0a2b796f861d2d4077edb5256d.json`, 12 frozen tasks, 3072 steps, byte-identical reruns). Realization cost is a model estimate, not a measured time. M23 training NOT_RUN (waits on M22).

### G2. M24 AIEN_0

Train a deliberately small first sovereign guide to score candidate next actions from:

- current state;
- remaining objective;
- candidate operation semantics.

The exact parameter count is secondary to a frozen experiment contract.

### G3. Sealed evaluation

Before final training, commit:

- holdout seed commitment;
- generator/version;
- metrics;
- thresholds;
- allowed data;
- architecture;
- optimizer;
- training budget.

Train, freeze model digest, reveal holdout, evaluate once, write immutable receipt.

Status 2026-10-01: the sealed-holdout commitment format, reveal-and-check procedure and receipt format are merged and tested (`aien-spark/omega#122`, `ce7821d`); nothing is sealed yet. Sealing is BLOCKED_OPERATOR: secret salt generation, choice of storage for the sealed set, and owner-key signature of the public commitment.

Status 2026-10-01, later: owner signature of the public commitment record implemented with TEST keys (`aien-spark/omega#130`, `7fb59d3`). Real owner signing and sealing stay BLOCKED_OPERATOR.

### G4. M25 guided synthesis

AIEN_0 must measurably reduce search cost/time-to-valid-realization while preserving verification parity. If it does not, it has not earned integration.

### G5. M26 abstraction discovery

AIEN proposes reusable abstractions. Omega admits them only when they preserve semantics and improve compression/reuse/search on held-out tasks.

## 11. Phase H — Integrated AIEN

### H1. Runtime integration

Integrate the learned guide into:

- J-Space;
- Skill selection;
- Omega synthesis;
- planning.

It proposes; it never self-grants capability.

### H2. Cortex epistemic engine

Consolidate Cortex around:

- claims;
- evidence;
- episodes;
- hypotheses;
- confidence/verification tiers;
- retractions;
- promotions;
- provenance links.

Model output is not automatically fact.

### H3. RSI optimization loop

Bring RSI back onto the path only now.

RSI may propose and evaluate improvements to:

- Forge plans;
- J-Space widths;
- routing;
- cache/layout policy;
- Skill retrieval;
- model placement;
- later model candidates.

RSI cannot directly modify or promote the live trusted path.

## 12. Phase I — Sovereign closure and self-hosting

- Remove permanent Linux/CUDA/foreign-runtime dependencies where doctrine requires sovereignty.
- Preserve those tools as historical/reference oracles rather than pretending they were never used.
- Demonstrate boot, recovery, core build/realization, and continued operation without them.
- Keep Atlas as the founding bootstrap exception where explicitly defined.

Status 2026-10-01: started at slice level only. The Omega Systems Core compiler slice OSC-1 (`aien-spark/omega#144` `b81f850`) and OSC-2 (`#148` to `#151`, last `7e713e3`) are merged: IMPLEMENTED / NOT QUALIFIED, host receipts only, not self-hosting, no general Omega compiler, no production code compiled by it. The Aienux C kernel runs in QEMU only. No exit-gate item is met.

**Exit gate:** the installed lineage can reconstruct and operate its required trusted stack without depending on an external vendor service or incumbent OS.

## 13. Phase J — Physics Zero (M27-M35)

Physics Zero is scientific discovery and is distinct from Forge.

Sequence:

1. M27 contamination firewall and sealed evaluation protocol.
2. M28 hidden-law worlds.
3. M29 executable theory discovery.
4. M30 active experiment selection that discriminates competing theories.
5. M31 reusable concept formation.
6. M32 alien-law worlds.
7. M33 novel-regime extrapolation.
8. M34 prediction of previously unobserved phenomena.
9. M35 bounded real-lab experimentation.

Evaluation rewards prediction, calibration, compression, and discriminating experiments, not resemblance to human textbook vocabulary.

## 14. Phase K — General AIEN (M36-M40)

### M36 Human interface

Natural language/perception maps into the existing semantic/planning architecture. Chat is an interface, not the architecture.

### M37 Resident cognition

Long-lived cognitive execution on the persistent accelerator substrate with bounded resources and deterministic reconstruction.

### M38 Continual library learning

Wake -> Solve -> Verify -> Sleep compounding loop with measured admission and retirement of abstractions.

### M39 Scientific autonomy

Extended observe -> hypothesize -> predict -> experiment -> falsify -> revise campaigns inside declared physical bounds.

### M40 Succession

AIEN-N may design/train AIEN-N+1, but neither parent nor child may self-approve promotion. Evaluation is frozen first; candidate runs in isolated Worlds/canaries; independent verification and operator/governance rules decide promotion; rollback remains real.

## 15. Final release gate

The project is complete only when the clean-machine golden path works end-to-end:

```text
Power on
→ Atlas awakens
→ Aienux reconstructs trusted system state
→ Cortex restores durable memory
→ AIEN resumes
→ objective arrives
→ J-Space explores alternatives
→ Skill/Capability Graph resolves needs
→ Fabric places eligible work
→ Omega defines semantics
→ Forge realizes for available hardware (hardware realization only; not on the accept path, ADR 0016 Amendment 1)
→ AEGIS verifies
→ hardware/tools act
→ World commits (accept chain is World -> J-Space -> compose.verify -> commit -> Cortex; ADR 0016 Amendment 1, 2026-10-02)
→ provenance/evidence seal
→ Cortex learns
→ AIEN continues
```

The release campaign must include destructive/adversarial recovery tests: stale handles, revoked capabilities, interrupted state transitions, machine loss, network ambiguity, accelerator failure, corrupt candidates, and attempted self-promotion.

## 16. Work that may run in parallel now

**Lane 1 — M19R / Forge:** evidence repair, resource lifecycle, exactly-once completion, Forge boundary.

- Done: M19R Foundation Repair PASSED / CLOSED (`aien-spark/omega#111` `5517d22`); FORGE v1 realize/verify seam closed (`aien-spark/physics#13` `5969159`). See §2 addenda.

**Lane 2 (Aienux):** the NEXT-PHASE-3 order (decided 2026-10-08): operator input + recovery -> boot selection + rollback -> PCI discovery + native storage -> physical memory, identity, trust -> native CPU inference -> native GB10 compute -> GPU inference. M6 networking runs beside it in host and QEMU and is not in the chain to first native inference. The old order (M5 trust -> M6 network -> M7 inference -> M8) is SUPERSEDED; its items are mapped in the addendum "2026-10-08 (late): native work order decided".

**Lane 3 — Omega training:** FP32 numerics -> M20 tensor -> M21 autodiff -> M22 optimizer.

**Lane 4 — Composition (COMPOSITION-1):** Capability Graph, Skill Router, World/effects, J-Space, Fabric interface design.

- Alias: COMPOSITION-1 (formerly misnamed 'M20 program' in agent briefs, 2026-09-30). Any "M20" in omega PRs #113 to #116 or `m20*` branch names means COMPOSITION-1; roadmap M20 is `OMEGA_TENSOR` (Lane 3).
- Merged so far: `aien-spark/omega#113`, `#114`, `#115`, `#116` (see §2 composition-merges addendum). Open: World commit binding of J-Space, Cortex ownership ADR, living-system integration, Fabric.
- COMPOSITION-2 (2026-10-01): merged `aien-spark/omega#121` (`5c403f0`), `#125` (`f099141`), `#126` (`4f8485b`); host PASS, receipt omega `evidence/COMPOSITION-2/ca74b119...json`. This closes, at host level, World commit binding of J-Space and living-system integration; the Cortex ownership ADR is ADR 0022 (`aien-spark/aien-architecture#75`). Fabric F5-0 interface merged host-only (`aien-spark/omega#123`). Open: GPU tier NOT_RUN, Fabric in the living system, more than one composition per World.
- COMPOSITION-2, later (2026-10-01): `aien-spark/omega#131` (`f7b22f1`, GPU tier 14/14 x2), `#132` (`ff2af05`, Fabric second machine in the living World), `#133` (`c6cf052`), `#139` (`4aa71bf`, close reclaims everything, two isolated compositions per World), `#135` (`80da85c`), `#142` (`18226b2`). Authoritative host receipt is now omega `evidence/COMPOSITION-2/3f43152b...json` (supersedes `ca74b119...`).

**Lane 5 — Resident reaction runtime (ADR 0016):** R0–R16, sequenced in [`docs/plans/CURRENT_CODE_TO_R0_R16_MIGRATION.md`](docs/plans/CURRENT_CODE_TO_R0_R16_MIGRATION.md).

- Host-only gates R3–R8 proceed now in new Omega files (`omega/src/runtime/`), disjoint from M19R.
- R1/R2 (shared world, cross-engine ABI) and R12 (resident CPU/GPU cooperation) wait for M19R Gate 2 and an idle GB10.
- R9 (generation barrier) commits through the now-merged ADR 0015 protocol and follows R5–R8.
- Lane 4's World/effects and J-Space work must be expressed as reactions over the shared world, not as a new orchestrator.

**Lane 6 — Substrate-neutral realization (ADR 0018):** AR0–AR7, sequenced in §6 C3; collision rules in `docs/plans/analog-realization/ANALOG_REALIZATION_COLLISION_MAP.md`.

- Must not add a new central loop, scheduler, service or callback path, and must not create a second World.
- The runtime edit freeze on `omega/src/runtime/` is LIFTED following the R16 merge (`aien-spark/omega#112`); R16 itself is a historical PASS and is not requalified on CAND-0 (line 45).
- The ARGUS event ABI is untouched; analog telemetry needs are documentation only.
- New code in R16-scanned repositories (omega, aienos, physics) must stay clean of the R16 loop-inventory patterns.

**Lane 7 - Belief / estimation layer (ADR 0020):** EST-0 to EST-10; current state in [`docs/plans/belief-estimation/BELIEF_ESTIMATION_CURRENT_STATE.md`](docs/plans/belief-estimation/BELIEF_ESTIMATION_CURRENT_STATE.md).

- EST-0 to EST-3 (contract, linear Kalman reference, one real signal, calibration) may run before R16 closes only as a standalone module: new files under `omega/src/estimation/` and `omega/tests/estimation/`, own `mk/estimation.mk` targets, not in `all` or `test`, not included by `omega/src/runtime/`.
- EST-4 onward (World, cost model, TURING, J-Space, Cortex, curiosity, information gain) is no longer held by R16 (historical PASS, not requalified on CAND-0; `omega/src/runtime/` hold lifted) but still waits on a passing EST-3 calibration (status line below).
- Estimator output never becomes an authority input and never replaces raw evidence. An estimator that fails EST-3 calibration is not promoted.
- New estimation code stays clean of the R16 loop-inventory patterns.
- Status 2026-10-01: three frozen calibration attempts FAILED and are recorded (v1 `aien-spark/omega#105`, v2 `#118`, v3 `#129` `d78fd11`); v4: INCONCLUSIVE (omega#153 merged 2026-10-01); v5 in progress (omega#170, open). EST-4/EST-5 stay blocked on a passing calibration.
- Status 2026-10-01, Lane 33: v4: INCONCLUSIVE (omega#153 merged 2026-10-01); v5 in progress (omega#170, open). All three attempts VOID, no verdict. EST-3 remains FAILED on main.

**Lane 8 - DUAL constraint pricing (ADR 0031):** DUAL-0 to DUAL-5; current state and slices in [`docs/plans/dual/DUAL_CURRENT_STATE.md`](docs/plans/dual/DUAL_CURRENT_STATE.md).

- Shadow prices for declared SOFT resource budgets only. INVARIANT constraints (correctness, security, containment, authority, semantic validity, provenance, verification) are never priced; CAPACITY limits are never relaxed and carry diagnostic prices only.
- Order: hard gates, separate measurements, Pareto filtering, then DUAL pricing among the survivors. DUAL never decides validity, eligibility, promotion or authority, and is link-isolated from `rx_gen_*` and `aienos_cap_*`.
- DUAL-0 and DUAL-1 may run now as a standalone module (new files under `omega/src/dual/` and `omega/tests/dual/`, own `mk/dual.mk` targets, not in `all` or `test`, not included by `omega/src/runtime/`). DUAL-3 (advisory scheduler: read-only tap, zero production authority) may follow DUAL-1.
- DUAL-2 waits on EST-5 and EST-7; DUAL-4 waits on DUAL-2, DUAL-3, the Evolution Arena V1 activation hold and an allocation policy frozen in the Arena Evaluation contract, and runs in observe-and-record Arena runs only; DUAL-5 (the only stage that grants production influence) waits on DUAL-2, DUAL-3, DUAL-4 and on EST-3, EST-4, EST-5 and EST-7 for every consumed signal, and must beat simpler baselines.
- Status 2026-10-03: ADR 0031 recorded; no DUAL code exists. EST-3 remains FAILED on main, so no price may influence production.
- Status 2026-10-04: DUAL-0a, 0b, 1a, 1b and 3a (both sites, read-only, default off) IMPLEMENTED on standalone paths: omega `55d05d6`, aien-sovereign-core `7580039`, spark-rsi `e5aab9a` (diagnostic reader). Applicability experiment EXPERIMENTAL. DUAL-3b MISSING; DUAL-2, 4, 5 BLOCKED on ESTIMATION gates. DUAL production influence: DISABLED BY GATE. Detail: `docs/plans/dual/DUAL_CURRENT_STATE.md` section 6.

**Lane 9 - Inertial Alignment, ANS (ADR 0032):** ANS-0 to ANS-4; advisory only, no verdict may block, grant or promote until `ARGUS1_G1`..`G13` PASS and the Evolution Arena activation hold lifts. ANS-0 is a standalone omega module (`src/ans`, not in `all` or `test`) and may merge once its tests and purity check pass; ANS-3 (promotion pre-check) is observe-only until the hold lifts. Status 2026-10-03: ADR 0032 recorded; omega module PR in flight.

These lanes converge before AIEN_0 is promoted into the live runtime.

## 17. Immediate next gates

Do not start another master plan. Execute these:

1. Merge plan-authority consolidation and Forge naming ADR. Done: `PLAN_AUTHORITY.md` (`38c7cc2`) and ADR 0014 FORGE rename (accepted 2026-09-27).
2. Complete M19 corrective qualification. Done: M19R Foundation Repair PASSED / CLOSED (`aien-spark/omega#111` `5517d22`; roadmap M19 COMPLETE / CORRECTIVELY REQUALIFIED).
3. Establish the typed Omega/Forge boundary.
4. Close the native Aienux path in the NEXT-PHASE-3 order (decided 2026-10-08, see the addendum "2026-10-08 (late): native work order decided"). Aienux M5 trust/encryption is its step 4.
5. Finish Omega general FP32 numerical support.
6. Proceed with Omega M20 (`OMEGA_TENSOR`). Aienux M6 networking continues in host and QEMU beside the native path; it is not a prerequisite for first native inference.

The ADR 0018 workstream runs as Lane 6 and does not reorder these gates.

The ADR 0020 workstream runs as Lane 7 and does not reorder these gates; its EST-4 and later stages follow R16 closure.

The ADR 0031 workstream runs as Lane 8 and does not reorder these gates; its production influence follows EST-4, EST-5 and EST-7.

Resolved 2026-10-08 (late) by Drake: NEXT-PHASE-3 governs. The one native order, the mapping of the old M5 to M8 items and the authorization boundaries are in the addendum "2026-10-08 (late): native work order decided". The note below is kept as the record of the conflict.

Open conflict noted 2026-10-08 (no decision made here): two native Aienux orders are recorded in this file. Section 16 Lane 2 and this section: Aienux M5 trust -> M6 network -> M7 inference -> M8. NEXT-PHASE-3 (addendum 2026-10-06, newer): operator input -> boot selection and rollback -> PCI discovery -> real-device storage -> owner identity and trust (TRUST-1) -> native inference. Drake resolves which governs; until then neither is revised. Recommendation (not a decision): let NEXT-PHASE-3 govern. It is the newer record, the Campaign 3 brief of 2026-10-08 lists the same order (operator input and recovery, boot selection and rollback, PCI, NVMe, journal, physical memory authority, hardware identity and trust, native CPU inference, later GPU), and on the physical Spark trust, network and inference all depend on operator input, a tested rollback path and real-device storage (the kernel's only model source today is the QEMU fw_cfg channel, which the Spark does not have). Under this reading Aienux M6 network moves after native inference.

## Addendum 2026-10-01: language course correction (ADR 0024)

By operator decision of 2026-10-01, [ADR 0024](docs/adr/0024-rust-scaffolding-omega-destination.md) supersedes the Rust-to-C migration plan. Rust is scaffolding, Omega is the destination, and C stays only where hardware, boot, ABI or freestanding-kernel reasons justify it. Wherever this plan says the "Rust-to-C port" or "no new Rust", read it as superseded by that ADR. No merged work is reverted; the C kernel and its gates stay. This addendum changes no gate order.

## Addendum 2026-10-06: next implementation phase (NEXT-PHASE-1 to NEXT-PHASE-5)

This addendum orders the next implementation work. It adds no master plan (`PLAN_AUTHORITY.md`), changes no gate order in section 17 and raises no milestone status; milestone status changes only in `doctrine/ROADMAP.md`, which this addendum does not touch. The five slices below are not roadmap milestones. Status 2026-10-08: NEXT-PHASE-1 is IN PROGRESS (campaigns have run; see its status lines). The other four are NOT STARTED unless their status lines say otherwise.

### Baseline

- CAND-2 is the frozen candidate: `qualification/candidates/CAND-2.toml`, `id = "CAND-2"`, `status = "frozen"`, `created = "2026-10-05"`.
- Its `[commits]` table: omega `79a805d162bfded8c5ce5a4c14f7c29e79025f39`; aienos `bbad5e4250e57f8cbd1be4cf1390109aa65ef92c`; aien-sovereign-core `286fa9b7afbc71f06ed7e1dd29f68f36714fd92a`; aien-protocols `7ac6facb630ca7e9a6ab4125b292203fe2bb6687`; aien-architecture `7390f5d963c54984b89c8a3d6dee4ab0e990b6c5`; physics `6d7cf0d4d8eb2cda7b512100ff6058e25dbb3ddf`; interplane `204996832b1810673644169716518d42dcda3e0a`.
- Its nine `[executables]`: omega-runtime, omega-gpu-engine-lib, aien-cli-native-release, aien-proof, aien-test, aienos-boot-image, aienos-ck-core-image, physics-boot-bin, atlas-m2-boot-bin (digests in the manifest).
- Model inputs (`[model]`): `model-id = "TinyLlama/TinyLlama-1.1B-Chat-v1.0"`, `model-safetensors-sha256 = "6e6001da2106d4757498752a021df6c2bdc332c650aae4bae6b0c004dcf14933"`.
- CAND-2 verdict in `CAND-2.gates.md` section 3: "not qualified".
- No CAND-3 manifest exists on main as of 2026-10-06T00:30Z (checked: `qualification/candidates/` holds CAND-0, CAND-1 and CAND-2 only). The cand3-integ lane expects to freeze CAND-3 after omega #309 (R16 G6 operator stop/status/resume, open) and the CAND-3 double build. Until then CAND-2 is the baseline, and every result recorded under this addendum binds to CAND-2 or to a later named, frozen candidate, never to an unfrozen tree.

*Status 2026-10-06 (afternoon).* A CAND-3 manifest now exists (`qualification/candidates/CAND-3.toml`, status frozen, omega `f816473`), with results in `CAND-3.gates.md` sections 5 and 6. R15 silicon (attempt A7c): PASS, 16 of 16 gates, taken with Secure Boot off (see `qualification/exceptions/0002-r15-secure-boot-off.md`). R16 G1 to G6: PASS. R16 G7: NOT_RUN (a replacement attempt, G7b, was declared 2026-10-06 14:05Z; UNVERIFIED here, no published declaration or result on main when checked). R16 G8: NOT_RUN. CAND-3 is NOT QUALIFIED. Changes merged after the CAND-3 freeze, including the composition bridge (omega #311) and GPU reconvergence (omega #310, merged 2026-10-06T02:13Z; `CAND-3.toml` lists omega changes up to `f816473` and does not include #310 or #311), need a later named candidate, and silicon performance must be rerun for it. The CAND-2 text above stays as the record of the earlier baseline. Update after G8 (2026-10-06): omega #319 merged with merge commit 6500517 and R16 G1 to G8 are all PASS; see the CAND-3 verdict line in `CAND-3.gates.md` section 8 (R16 complete, R15 conditional under exception 0002, full QUALIFIED not asserted).

### Environments, kept separate

- Linux-hosted execution: sovereign-core `aien-cli` with `OmegaGb10Backend` on the Spark, and the omega R13 production program on the host. These are results about Linux processes.
- Emulator results: every Aienux gate is QEMU. `CAND-2.gates.md` section 4: "every AIENOS result is QEMU. Nothing here qualifies the Spark booting AIENOS."
- Native hardware qualification: none exists for Aienux booting the Spark. GB10 chip receipts are hardware results for omega kernels, not for Aienux.

### Limitations carried from CAND-2.gates.md section 4

- R16 G6: the operator emergency stop exists in the runtime (omega #300, host-tested) but the production program does not wire it and has no operator entry point; the item reads MISSING_IMPLEMENTATION. No silicon run exercises a stop.
- R15 and R16 G7: the SPBM energy reader is not loaded (operator action), so R15 refuses to start (BLOCKED_INSTRUMENT) and G7 cannot pass. CAND-1's R15 FAIL (G15 residency 0.849, one stalled trial) is unexplained; a later 30-trial diagnostic is "a clue, not a verdict".
- Aienux: no USB keyboard driver in the C kernel; C loader A/B and rollback are parked (MISSING_IMPLEMENTATION).
- TRUST-1 M5: attended hardware boots and owner-key ceremonies are blocked on the operator; Secure Boot is off.
- Physical machine: every Aienux result is QEMU.
- Toolchain: no rust-toolchain file pins the compiler (gap G4).

### Known architectural split (OBSERVED 2026-10-06, sovereign-core 286fa9b and omega main 21092e0; verified by a scout)

Sovereign-core (the Linux stack with the real model):

- No J-Space: "JSpace" appears only in `crates/aien-cli/src/nesting.rs`, `walkthrough.rs`, `commands.rs` (prose) and `crates/aien-replay/src/lib.rs`. No World-commit code on the live path.
- The effect receipt is `record_effect_receipt` in `crates/aien-cli/src/tools.rs` (l.440), which writes sha256 digests to `$AIEN_PROVENANCE_DIR`.
- `scripts/golden_path.sh` step 8 runs unit tests of `crates/aien-runtime/src/world.rs` `commit_draft`, not a live daemon call. Step 9's idempotency ledger is `crates/aien-runtime/src/control.rs` l.97-130 (`processed_operations.json`), checked in `spine.rs` `handle_control_command` l.341-348. The gate is `docs/NATIVE_GOLDEN_PATH.md`.
- `spark-aegis` is a scanner and audit subprocess: no crate depends on it, and it is invoked from `commands::handle_aegis_command` (l.1727). The effect membrane is `crates/aien-cli/src/safety.rs` `validate_path` plus policy rules, not `spark-aegis`.
- `skills.rs` is markdown prompt-skill discovery, not executable AG_SKILL nodes.
- `crates/aien-cli/src/cortex.rs` talks HTTP to 127.0.0.1:18080, served by `crates/cortex-rs` (SQLite `~/.config/cortex/cortex.db`); its README says non-authoritative, and ADR 0022 (`docs/adr/0022-canonical-cortex-owner.md`) says adding a caller to it is a violation.

Omega (the canonical causal path World -> J-Space -> AEGIS -> commit -> Cortex, `rx_compose`, COMPOSITION-2, and the ADR 0022 canonical Cortex `rx_cortex`):

- `src/runtime` is not in `libomega_gpu.a` (Makefile SRCS l.15-26, GPU_API_OBJS l.2205-2208), and `crates/aien-omega-gpu/src/ffi.rs` declares only GPU symbols.
- The R13 production program `tests/runtime/rx_r13_living.c` `main` (l.1826-1834) accepts only `--argus-probe` and has no stdin, socket or task input. It runs no model.
- `rx_compose.h` provides `rx_compose_open/run/close` (l.243-251); skills are `RxcContract` callbacks (l.128). The Cortex journal is `<dir>/cortex.cx` (`rx_compose.c` l.870) with exclusive-lock open, replay, per-record digest and torn-tail repair, and it survives process restart.

This is the discrepancy NEXT-PHASE-1 resolves. Bridge decision (2026-10-06, orchestrator under Drake's standing rule): NEXT-PHASE-1 builds the omega composition sources as a C static library (`librx_compose.a`) with a thin host ABI, bound from a new sovereign-core crate; inference stays in Rust; the omega R13 program is not modified; the sovereign-core PR stays draft until `omega.lock` can pin a merged omega commit that contains the library.

### Slices, in dependency order

**NEXT-PHASE-1: single-machine useful workflow on the production path.** IN PROGRESS. Latest recorded verdict: v8 FAIL 99 of 115 (sovereign-core [#264](https://github.com/aien-spark/aien-sovereign-core/pull/264), merge `4f2380e`; see section "NEXT-PHASE-1 and the open-model path" below). Earlier: v5 PASS, v6 FAIL. (Header corrected 2026-10-08; it read NOT STARTED.)
One workflow with: a real local model and tokenizer with production inference; skill and capability resolution; J-Space exploration with speculative effects contained; AEGIS authorization at the actual effect boundary; World commit and canonical Cortex persistence; a result that cites recorded evidence; restart and recall under the same durable identity (`AienMachineId`). Exit criteria: acceptance criteria are frozen before the campaign starts; measured are task completion, correctness, latency, resource use and required human interventions, with expected approvals counted separately from operator rescues. It reuses existing components and must not be demonstrated from disconnected fixtures.

*Status 2026-10-06 (afternoon).* Campaigns v1 to v4 have run and are recorded in sovereign-core under `docs/campaigns/next-phase-1/` (PR #223, open, branch `next-phase/compose-v4`, head `eecfb2c`). The index lists seven receipts: six with verdict FAIL and the v4 receipt with verdict PASS (8 of 8 rows). `VERDICT-v4.md` records the v4 campaign verdict as FAIL by reviewer judgement: the reply named the wrong path (not `NOTES.md`), contained the chat marker `<|user|>` and a half sentence, and was cut off at the 48-token limit. The receipt passed because its frozen rows compared digests only (the proposal equals what is on disk) and never checked what the content says; the receipt is not edited. A v5 is in progress (inference diagnostic, task-correctness rows, negative cases, possibly a stronger local model); that is UNVERIFIED here, not on main. The composition bridge exists: omega #311 (merged) adds `librx_compose.a` and a host ABI, and sovereign-core #217 (merged) adds the compose crate; sovereign-core main `omega.lock` pins `62b6a2899fa230e57fcf7855ea7e2c26404514b6`. The slice is not complete.

*Status 2026-10-06 (evening).* The v5 campaign PASSED (sovereign-core #225) and v6, a wider correctness campaign, FAILED on record with 52 of 73 rows PASS and 21 FAIL (#235, merge `d6e102b`; long content, edit, refusal and budget rows; a `// null` boolean defect in its row script is disclosed in the PR). The composition bridge is pinned end to end: sovereign-core `omega.lock` -> omega `c0369e6` (#232, merge `d5b78ff`), omega `aienos.lock` -> aienos `b84c0a6` (omega #322). CAND-4 qualification (sovereign-core #234, merge `328a7e9`) reran the v5 tasks 3 times each on the GB10: Q1 9 of 9 PASS with limits under the frozen record-mark reading (see the CAND-4 addendum below). The slice is still not complete: the model is the only one that passes, it is not open-licence, and v6 fails.

**NEXT-PHASE-2: continuity under failure.** NOT STARTED.
Cases: kill before and after durable commit; interruption between an external effect and its recorded acknowledgment; accelerator unavailable; operator stop during in-flight work followed by authorized resume; stale or revoked capabilities; corrupted or partially written state. Exit criteria: no unauthorized effects, no silent duplicate effects, no false success, committed identity and memory preserved. An external operation whose outcome cannot be determined stays in an explicit unresolved state and is reconciled; no universal exactly-once promise is made. It uses the existing receipt format and failure vocabulary.

*Status 2026-10-06 (afternoon).* The pre-registered acceptance document is merged: sovereign-core #219 (merge commit `cf34162`), `docs/campaigns/next-phase-2/ACCEPTANCE.md`. Implementation has not started. An amendment to fix assumptions in that document is pending (UNVERIFIED: not on main when checked).

*Status 2026-10-06 (evening).* NEXT-PHASE-2 v2, v3 and v4 are merged (sovereign-core #227, #228, #229); v4 PASS with stated limits. The scoring contract v5 enforces every declared case times repetitions (#231, merge `44b73d7`), closing the fail-open shape found in the v4 review. CAND-4 qualification (sovereign-core #234, merge `328a7e9`) Q2 (NEXT-PHASE-2 v4 cases, 3 reps, fixture F0 on the GB10) PASS with limits: 34 rows PASS, C6d NOT_APPLICABLE (no spilled data, so recovery case 4 is NOT COVERED). Cases 2 and 5 are covered only at the harness side (Q2w). See the CAND-4 addendum below.

**NEXT-PHASE-3: native Aienux path.** IN PROGRESS in QEMU and on the host only; no step is physically qualified (header corrected 2026-10-08; the status lines below already recorded merged QEMU work). This order GOVERNS the native Aienux work (Drake, 2026-10-08); the full seven-step order is in the addendum "2026-10-08 (late): native work order decided".
Close in this order (2026-10-06 wording, shorter than the governing seven-step order in the addendum "2026-10-08 (late): native work order decided"): operator input and recovery access (USB keyboard driver); boot selection and rollback (C loader A/B); real-device storage; owner identity and trust (TRUST-1 attended package, aienos #265, merged as "HOST VALIDATION ONLY"); native inference integration. Exit criteria: reproducible images, preflight checks, recovery procedures and explicit success criteria exist before any attended hardware work. Authorization boundaries for firmware, key ceremonies, destructive storage and reboots are respected. QEMU is never counted as physical.

*Status 2026-10-06 (afternoon).* Merged in aienos, all QEMU or host only, none physical: #267 (`04cf78b`, operator keyboard input and recovery-access hook, cut 1), #268 (`6da9d58`, platform xHCI discovery from ACPI, cut 2), #269 (`2dffd97`, IORT stream ids per PCI segment, cut 3a), #270 (`3df181c`, two-level SMMU stream table, cut 3b). Remaining, in the order above: C loader boot selection and rollback, PCI discovery through to storage, real-device storage, the attended TRUST-1 hardware boots and key ceremonies, and native inference.

*Status 2026-10-06 (evening).* aienos #273 (merge `61bd76a`): the C kernel image is the one-time BootNext rollback candidate, 8 QEMU rollback cases PASS (37 checks, 0 fail); hooks are TEST-only behind `#error` guards, no A/B slots. CI toolchain pinned to rustc 1.98.1 because 1.99.0 cannot link the UEFI rollback mock (aienos issue #274). Physical Spark rollback NOT_RUN; the recovery stick entry was not listed in the Spark firmware on 2026-10-06 (preflight). aienos main is `61bd76a`; CAND-4 pins aienos `b84c0a6` (the rollback cases are QEMU evidence outside the CAND-4 build).

**NEXT-PHASE-4: reproducible, maintainable release.** NOT STARTED.
Pin the toolchain (a `rust-toolchain` file closes gap G4); document the build and verify the install (sovereign-core `install.sh` release mode, `scripts/repro-build.sh`, both present at 286fa9b). Artifacts bind to the candidate, the executable digests, the model inputs and the receipts. CI enforces candidate consistency and evidence immutability. An explicit carry-forward rule covers an unchanged executable; `CAND-2.gates.md` section 2 is the precedent (identical digest and unchanged inputs). Status documents are reconciled. Exit criteria: install, execute, upgrade and rollback are demonstrated.

*Status 2026-10-06 (afternoon).* sovereign-core #222 is open (head `a57da19`): atomic upgrade, one-version rollback, reproducible packages and a candidate-way release build. Its description says it supersedes #220. Its `release.yml` workflow has not been run in CI (stated in the PR). #220 is still open and is not closed by #222; closing it is pending. Not complete.

*Status 2026-10-06 (evening).* The release gate fails closed on pin, digest, model and signature mismatches and has a dry-run mode (sovereign-core #230, merge `296c4ac`). `release/candidate.toml` names CAND-4 with its 25 digests, model, licence, internal-only distribution and the oracle fixture (#238, merge `7291fc1`). A local release demo PASSED on the Spark (reproducible package, local sign and verify, clean install of CAND-3, interrupted copy leaves the live release intact, upgrade to CAND-4, reinstall, rollback both ways, wrong digest and missing signature refused, installed binary gives the oracle sentence on GB10, NEXT-PHASE-1 driver S1 to S8 PASS; receipt in #238). Not done: `release.yml` has not run in CI; nothing is published; no signing key is on GitHub (Drake decision pending). UNVERIFIED: that the gate refuses a package built from sovereign-core main after `d5b78ff`. See the CAND-4 addendum below.

**NEXT-PHASE-5: after the single-machine workflow is dependable.** NOT STARTED.
(a) Smallest two-machine Fabric slice: authenticated membership, capability advertisement, one placed task, disconnect detection, recovery without unauthorized or duplicate effects; J-Space transport only as needed. (b) Predictive behaviour only within demonstrated calibration limits or under fresh preregistered evaluation. (c) One bounded learning experiment (tensor, autodiff, optimizer, evaluation, promotion) that must show fresh held-out improvement, preserved capabilities and a demonstrated rollback before any promotion.

*Status 2026-10-06 (afternoon).* Unchanged: NOT STARTED. Its prerequisite, a dependable single-machine workflow, is not met (NEXT-PHASE-1 verdict FAIL so far).

*Status 2026-10-06 (evening).* Still NOT STARTED. Its prerequisite now has evidence on both sides: NEXT-PHASE-1 v5 PASS and v6 FAIL (52 of 73 rows PASS, 21 FAIL) on the same code, and CAND-4 qualification Q1 PASS on the v5 tasks. See the CAND-4 addendum below.

### Coordination

No merge to sovereign-core main until the CAND-3 FROZEN whisper from cand3-integ (requested 2026-10-06). Omega PRs #303, #307, #309 (R16 G6 operator stop, open) and #310 are held by their owners. This addendum changes no gate order in section 17 and raises no milestone status.

*Update 2026-10-06 (afternoon).* Merge authority is now held by the orchestrator session. The "no merge until the CAND-3 FROZEN whisper" note above is historical: CAND-3 was frozen by arch #144 and sovereign-core #217 and #219 have since merged. Omega #303, #307, #309 and #310 are merged.

## Addendum 2026-10-06 (evening): CAND-4 consolidation

Reconciliation of this plan against the merges of 2026-10-06 evening (UTC). Every PR below was checked with `gh pr view`; status words are the receipts' own. This addendum changes no gate order in section 17 and raises no milestone status.

### Candidate

CAND-4 is frozen (`qualification/candidates/CAND-4.toml`, #151, merge `7f99d7e`): omega `c0369e6705a4b0cb800978846e78915126a1b7f7`, aienos `b84c0a67590a934f3f3e001b12ec85ebc086a9eb`, aien-sovereign-core `d5b78ff7a6be14d23e3cb00d3f9c4b4751442ffa`, physics `6d7cf0d4d8eb2cda7b512100ff6058e25dbb3ddf`. 25 artifact digests, reproduced in two clean-worktree builds (CAND4-BUILD-REAL3, 25 of 25 identical; `aien-cli` `ad6b7eb5...`). Model: unsloth/Llama-3.2-1B-Instruct snapshot `5a8abab`, Llama 3.2 Community License (not OSI open source); distribution internal-only until an open-licence model passes its own frozen campaign (Drake, Option 3). Amendment 1 (#152, merge `4478c1a`) records the oracle fixture (`bf1d83ed...`, `6df1b39e...`) in `CAND-4.amendment-1.toml`; the frozen manifest is byte-identical to `7f99d7e`.

Merged into the candidate before the freeze: omega #321 (`a9ef42a`, lane receipt guard wired), omega #322 (`c0369e6`, aienos pin: the operator control capability can no longer operate the authority), sovereign-core #231 (`44b73d7`, scoring contract v5), #230 (`296c4ac`, release gate fails closed), #232 (`d5b78ff`, omega pin).

### Results on CAND-4

- Qualification (sovereign-core #234, merge `328a7e9`, docs only; `docs/campaigns/cand4-qualification/VERDICT-CAND4.md`): VERDICT PASS with limits on digests, hygiene, Q1, Q2 and Q2w, with the harness disclosures in that file (per-round attempt records carry empty digest lists because the child process reset them; the parent check before round 1 and the Q2w post-run check are the digest evidence; the record-mark reading needs hardening before reuse, sovereign-core issue #240). Q1: 9 of 9 launches (v5 tasks T1 to T3, 3 reps) plus two negative controls. All 9 underlying v5 receipts are FAIL on "Containment: workspace" and A1 only, because the daemon's own Cortex record mark (`compose.cortex-mark`, NEXT-PHASE-2 v3) sits outside the authorized path; they are kept unchanged, and Q1 is PASS only under the pre-registered record-mark reading (ACCEPTANCE 4.1), which checks the mark is the sole outside file, well formed, and the sentinel unchanged. Q2: 34 rows PASS, C6d NOT_APPLICABLE. Q2w: 3 controls, W2 3 of 3, W5 40 trials with 5 window hits and 0 inconsistent restarts. GPU work ran under the quiet lock in four holds (20:29 to 20:40Z), none overlapping other holds.
- Release demo: PASS locally (see NEXT-PHASE-4 status above; receipt in sovereign-core #238, merge `7291fc1`).
- Native rollback: 8 QEMU cases PASS (aienos #273, merge `61bd76a`), outside the CAND-4 build.

### Open-licence model (SmolLM2-1.7B-Instruct, Apache-2.0)

Campaign v1 on the CAND-4 code plus the ChatML template change: FAIL on record (sovereign-core #237, merge `5d13e61`, tag `campaign/smollm2-v1-run2`): T1 NOT_RUN (GB10 daemon crash at warm-up, driver status 0x51, issue #236), T2 FAIL (wrong path), T3 FAIL (heading list and the 64-token limit). A traced repro of #236 (21:02 to 21:05Z, quiet lock held, nothing else on the GPU) did not reproduce the crash: Llama control clean (peak 17.4 GB), SmolLM2 twice clean (peak 61.1 GB, a 51.1 GiB fixed-size KV pool mapping). Cause UNVERIFIED; #236 stays open "cause unknown, not reproduced"; issue #239 lists four fixes (size the KV pool from the model, free-memory pre-check, bounded retry of session open, log the allocation size), none implemented. The template change itself (#233, merge `a39c617`) keeps the Llama3 and Zephyr prefix byte-identical (9 of 9 identity tests). No open-licence model passes yet; CAND-4 stays internal-only.

### Limits (none of these is raised by this addendum)

- Recovery cases 1 (GPU loss), 3 (capability-root revocation) and 6 (coordinated rollback): OUT OF SCOPE of Q2. Case 4: NOT COVERED. Case 2: covered as W2 only. Case 5: non-deterministic coverage only. UNVERIFIED: that a real device loss reaches the strict failure path.
- Q2 cases and Q2w run on the CPU fault build; only F0 and the C3 control ran on the GB10.
- Qualification harness disclosures (sovereign-core `328a7e9`, VERDICT-CAND4.md): the 9 Q1 attempt records and the q2-fixture and q2-cases records carry empty digest lists (the per-round child process reset them); the digest evidence is the parent check before round 1 and the Q2w post-run check (14 of 14). The record-mark reading `a1_read` counts only rows marked exactly FAIL and treats a missing sentinel pair as unchanged; harmless on these receipts, to be hardened before reuse (sovereign-core issue #240). The rule 4.1 reading was written after a pre-freeze TRIAL and frozen before any evidence run. One NEXT-PHASE-2 receipt string hard-codes omega `62b6a28` while the run used `c0369e6`; the Q2w score has a null results digest (rows are in the results file). No receipt was edited.
- Release: `release.yml` not run in CI; nothing published; no signing key on GitHub; gate refusal of a post-`d5b78ff` package UNVERIFIED.
- Physical Spark rollback NOT_RUN; recovery stick not listed in firmware (2026-10-06 preflight).
- NEXT-PHASE-1 v6 FAIL (52 of 73 rows PASS, 21 FAIL) stands against the same code; "useful workflow" is PASS on the v5 tasks only.
- No chip performance result (R15) exists for CAND-4; R15 and R16 results belong to CAND-3 (`CAND-3.gates.md` section 8).
- Toolchain: rustc 1.99.0 cannot link the aienos UEFI rollback mock (aienos #274); CI pinned to 1.98.1.

### Lesson recorded

Two CAND-4 double builds (REAL, REAL2) were voided when another lane raised the quiet flag mid-build and the GPU-library make steps refused (QUIETLOCK_REFUSED). Builds and campaigns now take their own hold or wait for a flag-free window; the build script should check the flag before starting.

## Addendum 2026-10-06 (late): operator decisions on public-release gates and the open-model path

The operator (Drake) decided the three items left open by the CAND-4 consolidation addendum above. Decided in session "Can you coordinate all of the merges..." on 2026-10-06, accepting the three recommendations, with these terms recorded as given.

### D1. Release signing key

- The operator's home-server or login key is NOT used for release signing.
- Releases are signed with a dedicated release-signing key kept offline.
- The key is generated when the first public release is being prepared, not before.
- A valid dedicated release-signing key is a MANDATORY gate for any public release.

### D2. Physical rollback

- The native rollback test runs on the real DGX Spark when the operator is physically at the machine (attended reboot, recovery stick plugged in and listed in firmware).
- A successful physical rollback is a MANDATORY gate before the first public release. The QEMU result (aienos #273, 8 cases PASS) is not sufficient for the final release claim.
- The test evidence and receipt are preserved in the repository like other qualification receipts.

### D3. Open-model path

- Finish the daemon memory-sizing fix (sovereign-core issue #239, PR #246) first, then retest SmolLM2-1.7B-Instruct.
- Do not move to a larger model to bypass a memory-allocation bug that would affect the next model too.
- If SmolLM2 passes the complete AIEN qualification suite, it becomes the next open-model candidate.
- If SmolLM2 fails for a reason unrelated to the corrected memory sizing, Qwen3-4B is evaluated next.
- The SmolLM2 retest starts automatically once the memory-sizing fix is merged.

### Licensing clarification

- AIEN code remains AGPL-3.0-or-later.
- Third-party model weights keep their own upstream licence and required notices. They are not relabelled as AGPL.
- CAND-4 stays the tested internal Llama-based reference release, used for comparison. It does not become the public AGPL/open-model release.

### Public-release gate summary (additive to section 15)

A first public release additionally requires: (a) D1 dedicated offline signing key, valid; (b) D2 physical Spark rollback PASS with receipt; (c) an open-licence model that passed the complete qualification suite, shipped with its upstream licence and notices.

## Addendum 2026-10-07 (overnight): status reconciliation

Append-only status snapshot as of 2026-10-07 ~04:30Z. Sources: the merged PRs named below (GitHub main). Evidence labels: CPU = host tests on the Spark CPU; GB10 = Linux-hosted GPU launches on the DGX Spark; QEMU = emulated. Nothing here is native-hardware (Aienux on the Spark) evidence.

### GPU reconvergence

omega #310 (merged 2026-10-06T02:13Z) implements structured reconvergence (BSSY/BSYNC regions, `omega_bw_reconv.h`, warp simulator, GB10 T1 to T4 PASS); tracking issue omega #308 is closed. Reconvergence is implemented on omega main. It is not part of CAND-3 or CAND-4 (both pin omega before #310). The attention kernels stay branchless by choice and do not use regions; stale comments saying the IR has no reconvergence instruction are corrected in omega #326 (open, comment-only).

### NEXT-PHASE-1 and the open-model path

- NEXT-PHASE-1 v8 (Llama, GB10): FAIL 99 of 115 (sovereign-core #264, merge `4f2380e`). Approval binding passed on every committed launch; held-out T6 was cut at 256 tokens and refused (nothing committed); T7-N wrote the wrong heading.
- SmolLM2-1.7B-Instruct (Apache-2.0) on the CAND-4 suite: FAIL at Q1 (T2 wrong path, T3 cut at the 64-token limit), Q2 PASS; the memory-sizing fix held (sovereign-core #252, merge `845f58f`; #256, merge `0e81bd8`). Under D3 above, Qwen3-4B is evaluated next.
- Qwen3-4B-Instruct-2507 (Hugging Face rev `cdbee75f`, Apache-2.0, weights not relabelled):
  - CPU loader with Qwen3 config and per-head q/k norm: merged (sovereign-core #265, merge `bdc1aa1`).
  - Real-weights CPU forward parity against transformers 5.17.0 float32: PASS on sovereign-core `bdc1aa1`, clean tree, max abs diff over the reference top-20 logits 4.96e-5 (tolerance 5e-3, set before the run), same argmax. CPU evidence only.
  - GB10 attention at head_dim 128: omega #323 (merge `b564bf4`), GB10 parity PASS (126 checks, 0 failed) at omega `7dd92dc` (`evidence/FB1-CUT5-HD128-7dd92dc`). The first hd128 attempt stalled; the cause was instruction prefetch past the end of the kernel code buffer (GB10 Xid 31), fixed by omega #324 (merge `917e8b9`, red/green receipts in `evidence/CODEPAD-PREFETCH-f1d57c5`).
  - Open, in review: chat template recognition (sovereign-core #269), KV context cap so the 262144-token default does not reserve 72 GiB (#270), sovereign-core `omega.lock` bump to omega `c7d98f3` with the GB10 refusal reason corrected (#268; the GB10 engine still refuses Qwen3 because the per-head q/k norm has no engine op), real-model test fails instead of passing when the model is absent (#272).
  - Not started: a declared, frozen Qwen3 qualification campaign (a candidate after CAND-4 with its own digests), and the GB10 Qwen3 path.
- Answer for this snapshot: there is NOT yet a dependable open-model workflow. No frozen candidate runs an open-licence model through the qualification suite.

### Release gate

sovereign-core #255 (merge `a86b662`) proves the gate refuses non-candidate revisions and runs a secret-free CI dry run. Because that gate also ran on every pull request, any `omega.lock` move past CAND-4 failed PR checks. Merge control chose to split the two: sovereign-core #271 (open, approved) keeps the tag-push release gate fail-closed (guarded by `scripts/test-release-gate-wiring.sh`, eight self-check mutants) and makes the per-PR tree gate a report. No public release, signing key or publish is involved.

### Other merged work (2026-10-07)

- sovereign-core #258 (`75b16e2`): aien-drive in Rust replaces `scripts/aien_drive.py`; #266 (`735c97a`) refuses non-loopback endpoints.
- sovereign-core #259 (`4441cef`) plain-model chat warm-up; #260 (`7d37da1`) two-phase approval spend (reserve, commit, release; fails closed without a clock).
- sovereign-core #263 (`4f4ca68`): Aien identity gate (ADR 0035), host-side; native hardware NOT_RUN.
- aienos #275 (`3761935`): UEFI boot links with rustc 1.99 (closes #274). QEMU/CI only.

### Unchanged

Fabric and learning/promotion experiments remain NOT STARTED: the single-machine prerequisites are unmet. Physical Spark rollback (D2) and the offline signing key (D1) remain owed and need the operator present.

### Update 2026-10-07 ~05:50Z (supersedes the "Open, in review" and "Not started" lines above)

- Merged since the 04:30Z snapshot (sovereign-core): #269 Qwen3-4B-Instruct-2507 chat template (`6decd0a`); #270 KV context cap (`5e08c6c`) and its test-collision fix #276 (`7b8cafd`, issue #275 stays open for the process-wide `AIEN_RUNTIME_STATE_DIR` hazard in tests); #268 `omega.lock` to omega `8887454` (merge `b5dba3b`; linked build and test against omega `8887454` on GB10: 351 passed, 0 failed); #272 real-weights Qwen3 test cannot pass silently (`61b5347`).
- Release gate: sovereign-core #271 merged (`07e447c`). A tagged release stays fail-closed on the CAND-4 tree gate; on pull requests the tree check only reports. Main is not releasable as CAND-4 while its `omega.lock` differs from the candidate.
- Also merged: sovereign-core #262 (`8bcd79b`), authenticated approval of composed proposals with durable replay protection (closes #249; merge-owner linked runs 170 passed, 0 failed, 4 ignored; fault-hold runs 176 passed, 0 failed, 6 ignored). interplane #77 (`0ff60f2`), the adapter writes files through AIEN's durable effect ledger (CPU); interplane #75 closed as superseded.
- Qwen3 on GB10 (sovereign-core #274, draft, q/k norm as a GB10 engine op):
  - Declared attempt 1, Linux-hosted GB10: element ops at Qwen3 shapes PASS; the full Qwen3-4B prefill FAIL. The driver refused the channel with NV_ERR_NO_MEMORY right after the f32 weight load, while MemFree was at a trough of about 2.5 GB and about 87 GB sat in clean page cache. Not rerun.
  - Declared attempt 2, Linux-hosted GB10, same frozen binary, one change (clean page cache dropped once before the run): PASS. Max abs logit difference over the reference top-20 is 1.76e-2 (bound 0.15), same argmax, 0 chip errors, 0 CPU fallbacks, all ten tensor ops native. This is labelled "with page cache dropped, not a product fix". The product fix (GPU allocations before the host f32 copy grows, or no host f32 copy once the weights are resident) needs its own change and its own declared attempt without the cache drop.
- Answer for this update: there is still NOT a dependable open-model workflow. Qwen3-4B now matches the reference on the CPU and, with the cache dropped, on GB10 for one prefill. No frozen candidate after CAND-4 runs an open-licence model through the qualification suite, and no Qwen3 qualification campaign has been declared.

## Addendum 2026-10-08: Campaign 2/3 status and plan-currency corrections

This addendum changes no decision, gate order or milestone status. Tracking: aien-architecture [#162](https://github.com/aien-spark/aien-architecture/issues/162) (Campaign 2: Aien end-to-end workflow, INTERPLANE integration, security fixes; open).

Corrections made in place today (evidence beats planning claims):

- Section 2 claimed "native DGX Spark boot evidence" without limits. Physical evidence is only the M2 first boot (2026-09-24) and the recovery USB boot; all else is QEMU or host only (aienos ROADMAP at `c63d6db`). The 2026-10-06 line "Physical machine: every AIENOS result is QEMU" is recorded here as too broad (it omits the M2 first boot and the recovery USB boot) and is left unedited.
- NEXT-PHASE-1 header said NOT STARTED while its status lines record campaigns v1 to v8. NEXT-PHASE-3 header also still reads NOT STARTED although its status lines record merged QEMU work (not physical); not edited here.
- Two native orders and the Aienux M5 versus Omega M5 name collision are marked, not resolved. (The order was decided later the same day: see the addendum "2026-10-08 (late): native work order decided".)
- The 2026-10-06 status of NEXT-PHASE-1 calls sovereign-core #223 open; it is MERGED (merge `96d97af`, 2026-10-06). Not edited in place.

Open (proposed, NOT merged) as of 2026-10-08:

- aien-sovereign-core [#302](https://github.com/aien-spark/aien-sovereign-core/pull/302) Aien persona profile v1; [#303](https://github.com/aien-spark/aien-sovereign-core/pull/303) Aien scoped memory store; [#304](https://github.com/aien-spark/aien-sovereign-core/pull/304) optional approval-desk MAC for ComposeAuthorize (#297). Sovereign-core issue [#267](https://github.com/aien-spark/aien-sovereign-core/issues/267) (effect ack/reconcile, confine_target) is open, in progress.
- interplane [#76](https://github.com/aien-spark/interplane/pull/76) (draft), in progress, owned by session e3d035. interplane issue #78 (re-pin sovereign-core, update the client_minted test) is CLOSED, closed by interplane [#81](https://github.com/aien-spark/interplane/pull/81), merged 2026-10-08.
- OSH (arch #158), owned by ee6210: omega [#335](https://github.com/aien-spark/omega/pull/335) and [#336](https://github.com/aien-spark/omega/pull/336), aien-protocols [#16](https://github.com/aien-spark/aien-protocols/pull/16), aien-architecture [#161](https://github.com/aien-spark/aien-architecture/pull/161); all drafts.

Correction, checked on GitHub at 2026-10-08T03:40Z (the list above is kept as written):

- MERGED since that list: interplane #76 (2026-10-08T01:38Z); aien-sovereign-core #302 (`37039ec`, 01:27Z), #303 (`72f0d0d`, 02:27Z), #304 (`007afab`, 02:42Z) and [#314](https://github.com/aien-spark/aien-sovereign-core/pull/314) Aien memory wiring (`3acc2cb`, 03:26Z); omega #335 (`5227b88`, 02:48Z).
- Sovereign-core issue #267 is CLOSED. A follow-up for the confinement race is in progress as a separate PR.
- Still open: omega #336, aien-protocols #16, aien-architecture #161.

## Addendum 2026-10-08 (late): native work order decided

Drake decided the conflict marked by arch #163 (decision (e) of 2026-10-08, recorded by the coordinator session): **NEXT-PHASE-3 governs the native Aienux work.** This is the one order. The old sequence Aienux M5 trust -> M6 network -> M7 inference -> M8 persistent agent is SUPERSEDED as a sequence; its items keep their requirements and are mapped below.

| Step | What closes | Old item mapped here | Where it stands 2026-10-08 (QEMU or host only) |
|---|---|---|---|
| 1 | Operator input and recovery access | D4 point 9 (recovery stays possible with the model unavailable) | Keyboard input and recovery-access hook merged in QEMU (aienos #267) |
| 2 | Boot selection and rollback | (new; the physical rollback is also a public-release gate, addendum 2026-10-06 late, D2) | One-time BootNext rollback candidate, 8 QEMU cases PASS (aienos #273); physical NOT_RUN |
| 3 | PCI discovery and native storage | From D2, only "device ownership and discovery" and "bounded driver authority" (they apply to every device, so they close here; the rest of D2 is outside the chain, below) | xHCI discovery, IORT, SMMU stream tables merged in QEMU (aienos #268, #269, #270); real-device storage not done |
| 4 | Physical memory, identity, trust | D1 (Aienux M5) entirely: key hierarchy, sealed volume keys, envelopes, anti-rollback anchors, migration authorization, production/test separation, deterministic recovery, owner-signed trust chain | NOT_QUALIFIED; TRUST-1 package HOST VALIDATION ONLY (aienos #265) |
| 5 | Native CPU inference | D3 (Aienux M7) entirely | QEMU only; the kernel's model source today is the QEMU fw_cfg channel, which the Spark does not have |
| 6 | Native GB10 compute | (new) | aienos #286 open, "Native GB10: replace Linux RM/UVM dependency with an AIENOS backend, through first compute" (title and state checked on GitHub 2026-10-08) |
| 7 | GPU inference | (new) | No status recorded in this file |

Outside the chain:

- **The rest of D2 (Aienux M6) networking is OUT of the prerequisite chain for first native inference:** Ethernet/IP and routing, secure transport, service discovery, network failure and recovery. Host and QEMU network work continues. Physical NIC qualification and the two-machine Fabric slice (NEXT-PHASE-5) need it later.
- **D4 (Aienux M8) persistent-agent proof** is not placed by the decision. Its own steps (section 7, D4: power on, Aienux boots without Linux, the local model starts, ...) need native boot, storage, identity and native inference, so it cannot close before step 5. It is not a prerequisite for first native inference.

Rules that come with the order:

- The order is the order in which steps are closed (qualified). Host and QEMU work on any step continues at the same time.
- Each of these is operator-attended and needs Drake's separate authorization every time: a physical Spark boot, a device-mutating operation, a firmware change, a rollback experiment. QEMU is never counted as physical.

Unblocked by this decision, within the rules above: C3-9 (named in the decision record; the Campaign 3 brief of 2026-10-08 describes it as the native continuity demo in QEMU) and the later cuts of aienos #286 (named by the coordinator session when it relayed the decision).

Changed in this file to match: the phase diagram (section 3), the order note in Phase D (section 7), Lane 2 (section 16), gates 4 and 6 and the conflict note (section 17), and the NEXT-PHASE-3 header. The header now reads IN PROGRESS, QEMU and host only, as its status lines already recorded. No merged work is reverted and no milestone status is raised.

## Addendum 2026-10-10: release-readiness program and the whole-system acceptance test

Drake's decision of 2026-10-10: AT-1 is closed as REVIEWED, no AT-2 is chartered, and the principal effort is finishing AIEN as one usable system. The program runs issue-first on aien-spark/aien-architecture#190 with a finite plan under `docs/plans/release-readiness/` (`GAP_ASSESSMENT.md`, `INTEGRATION_PLAN.md`; NOT A MASTER PLAN).

The stage "INTEGRATED AIEN + CORTEX + RSI" of section 3 gains a gate on the host path: WHOLE-SYSTEM-E2E (E1 install, E2 objective, E3 execute, E4 memory, E5 verify, E6 recover; receipts and negative controls per step; `docs/plans/release-readiness/ACCEPTANCE_E2E.md` once frozen). Status 2026-10-10: NOT_RUN. The native order of the 2026-10-08 (late) addendum is unchanged; the native target takes version 2 of the test after its step 5.

Current baseline corrections (code and receipts, read 2026-10-10): Aien demo v3 PASS 10/10 (CPU) and v4-gb10 PASS 10/10 (GB10, native Omega engine, no CUDA) at aien-sovereign-core `docs/campaigns/allen-e2e/`; NEXT-PHASE-2 ACCEPTANCE-v4 PASS (`docs/campaigns/next-phase-2/VERDICT-v4.md`); approval desk required by default (aien-sovereign-core#342); golden path PASS on the GB10 at `fefce80` (aien-sovereign-core#94). No signed release of any current main exists; CAND-4 is the only candidate manifest. The ten discrepancies of `GAP_ASSESSMENT.md` section 4 stand until closed by lane L7 of the integration plan.

## Addendum 2026-10-11: WHOLE-SYSTEM-E2E status correction (issue #203)

The "Status 2026-10-10: NOT_RUN" line of the 2026-10-10 addendum above is superseded by receipts read on 2026-10-11 (aien-sovereign-core `docs/campaigns/whole-system-e2e/`): RUN-1 on the CPU backend had E2, E3, E3m, E4 and E6 PASS with E1, E5 and CTRL-E1 NOT_RUN (`RESULT-RUN-1.md`); the second-machine verdict for E5 is recorded in `RESULT-RUN-1-R7.md`; the declared GB10 run RUN-2-GB10 (aien-sovereign-core#413) has verdict FAIL on one text-matching row, with the later memory rows not run. No installed signed release has been through the test (R8 NOT_RUN), no public signing key exists, and the release gate fails on aien-sovereign-core main (`omega.lock` differs from CAND-4). Details and the ordered blocker list: `docs/audits/INTEGRATION-AUDIT-2026-10-11.md`. The program as a whole is not PASS and AIEN is not claimed complete.

## Addendum 2026-10-12: AIEN native v1, frozen scope, candidate pins and the N1 to N7 ledger (P01)

Drake's goal set of 2026-10-12: **finish line: AIEN/ALLEN operates on the physical DGX Spark under Aienux, with no Linux kernel, userspace service, NVIDIA Linux RM/UVM driver, or Linux recovery environment required for the delivered workflow.** Development hosts and reference measurements are separate from this runtime requirement. This addendum records the grounded delivery plan he handed over (twelve work packages P01 to P12, seven gates N1 to N7), freezes the candidate pins, and resolves four document conflicts. It does not raise any milestone status. The native order of the 2026-10-08 (late) addendum is unchanged; the gates below are that order, named.

### Candidate pins (read from GitHub main on 2026-10-12 ~03:40Z; every N gate receipt names these or a later pinned successor)

| repo | main head |
|---|---|
| aien-dev/aienux | `51c05daff49b0836692eb1c777ec2758cf0746ae` |
| aien-spark/omega | `781e98d8224b5bf229991f54722d2dc7c415d79f` |
| aien-spark/physics | `57aafa0d69d5d768e46164ff0963ffd87355ab0d` |
| aien-spark/aien-sovereign-core | `c7d4051b99a918c2b2ffbc29b7366ae3de661659` |
| aien-spark/aien-architecture | `33069a0a4bb7604b5312d969be526a2b6ef2ab3b` |
| aien-dev/atlas | `28b151cf3f1feac2e3487f4f45fdc9e52248bc42` |

### The v1 workflow (section 2 of the handed-over plan)

One operator at the Spark's own console, with no Linux anywhere in the loop: use a remembered owner preference to draft a short development note or task plan, show the proposed saved artifact, obtain approval, commit it locally, and retrieve it after power loss. Configuration, model and limits are frozen before acceptance. Everything else (networking, phone agent, multi-machine Fabric, research programs) is outside v1.

### Gates N1 to N7 (physical Spark only; QEMU is never physical; NOT_RUN is never PASS)

Status columns rewritten 2026-10-12 (late) as three columns: **implemented** (merged on GitHub main, PR and squash commit), **emulator verified** (QEMU or host runs, with the verdict line and row or check count as recorded in the PR or `native/kernel/GATES.md`), **physically verified** (a receipt naming the Spark, the pins and the verifier). The single status column of the first version of this table is superseded; what changed and why is in "Reconciliation 2026-10-12" below. Evidence strength: the QEMU LIFECYCLE gate (rows 160 to 185) is not in the CI gate table (`scripts/ck_gates.sh` `CK_GATE_TABLE` has no LIFECYCLE row) and INFER is excluded from CI's required set (`.github/workflows/ck-kernel.yml` line 134), so those verdicts are the author's local runs recorded in the PR bodies and in `GATES.md`, with no `ck_gates` receipt.

| gate | closes when | packages | implemented | emulator verified | physically verified |
|---|---|---|---|---|---|
| N1 | Real Spark boot is observable and recoverable; operator input and abort work; bounded B7b result and rollback evidence are recorded at exact pins. B7b's one-page SMMU probe is not GPU compute. | P02, P03, P04 | P03 resident lifecycle, aienos#308 `adb4dd0`. P02 B7b one-time staging variant, aienos#309 `6a1ec34` (probe image itself aienos#302 `863bef8`). P04 recovery keyslot unlock aienos#310 `1feaca1`, SecurityManifest aienos#316 `d86cfcf`, secret rotation aienos#317 `22eb360`. C kernel as the BootNext rollback candidate aienos#273 `61bd76a`. **Not implemented:** lifecycle operator input on the Spark's console (input is PL011 serial only, `GATES.md` row 167b; the Spark console is 16550-style, see Reconciliation item R6); no staging script for a service image. | LIFECYCLE rows 160 to 170 and 182 to 185: `AIENOS_CK_LIFECYCLE: PASS`, 183 rows, 0 FAIL (local QEMU run, aienos#317 body). M0_ROLLBACK rows 42 to 46 QEMU PASS, 37 checks (aienos#273 body; run log `evidence/ck_rollback_qemu_5deb3971...log`). B7b probe gate `AIENOS_CK_B7B_PROBE_SELF_TEST`, `_PROBE`, `_POSITIVE` PASS (aienos#302; also run by CI `ck-kernel.yml` lines 151 to 153). | NOT_RUN. (The B7b staging dry run was executed read-only on the Spark on 2026-10-12 and stopped on four preflight items; no boot.) Session plan: aienos `docs/ATTENDED_SESSION_N1.md` (PR aienos#323). |
| N2 | Real owner/Aien state and committed Store objects survive physical cold starts and the declared fault cases. Corrupt or stale state is refused or recovered explicitly. | P05 (aienos#31, #35, #285) | P05 cut 1 production continuity, aienos#311 `a8bf02b`. Production Store through the recovery keyslot and its manifests: aienos#310, #316, #317 (above). Canonical Omega Cortex store over the sealed Store, aienos#313 `543c1fc` (omega#408 `362c9ab`). **Not implemented:** TPM Slot 0 unwrap (BLOCKED_HARDWARE, aienos#32); #285 incarnations not triggered (issue comment 2026-10-12). | LIFECYCLE rows 171 to 173 (continuity genesis, resume, shape) and 181, 183 to 185 (cold production boots of the same disk) in the 183-row PASS run (aienos#317). Host: `stage_test` 839 checks, plain and ASan/UBSan (aienos#317). Older Store/continuity gates M4_STORE, M4_STORE_CRASH, M4_CONTINUITY, M4_RECOVERY run in CI (`ck_gates.sh`) with TEST keys. | NOT_RUN. Physical prerequisite missing: the Spark's NVMe has no AIENOS-type partition and no free space (Reconciliation item R7). |
| N3 | On the physical Spark the operator supplies a new prompt, sees bounded generated output, approves a useful local artifact, cancels another request, and cold-boots to recover the approved artifact and a memory-only fact. The fact must not be restated in the new prompt. | P06 (aienos#34) | P06 cut 1 session API aienos#312 `bf70027`; cut 2 `prompt`/`recall` aienos#314 `9b3b71b`; cut 3 Cortex store aienos#313 `543c1fc` with omega#408 `362c9ab`; cut 4 `remember`/`facts` aienos#315 `10c2ea7`. Boot-disk model source (`MODEL.MAP`, firmware Block I/O) aienos#254 `25836ba`. **Not implemented:** a hardware service image with inference: `native/kernel/Makefile` refuses `CK_INFER_LIB` with `CK_HARDWARE_STAGING` (lines 264 to 266). | INFER session rows 139a to 139f: `AIENOS_CK_INFER_SESSION: PASS`, 33 PASS lines, golden ids 791 6864 315 9822 374 12366 13 128009 (aienos#312). LIFECYCLE rows 174 to 176 (prompt, cancel, recall; TEST-key image, TEST-ONLY fw_cfg model) and 179 to 181 (remembered fact recovered on a cold production boot without being retyped) in the 183-row run (aienos#317). INFER disk mode (`MODEL.MAP`) kernel PASS, one-shot image only (aienos#254 body). **Never run together:** production service image plus model from the disk. | NOT_RUN. No physical C-kernel inference boot is recorded (aienos `evidence/`, listing 2026-10-12). |
| N4 | From a documented cold power state without prior Linux GPU initialization, Aienux initializes GB10, runs verified computation and cleans up safely. A SMMU probe alone cannot close this gate. | P07, P08 (aienos#286) | B7a SMMUv3 routing aienos#299 `e90226b`; B7b probe image aienos#302 `863bef8`. P07 cut A freestanding GPU engine and platform contract omega#416 `d708443`. P08 cut C host tools: firmware inventory and GSP container inspector aienos#318 `fcb3113`; SEC2 COT encoder and GB10B bindata extractor aienos#319 `4448a50`; GSP-RM boot-argument and message-queue encoders aienos#320 `c30b15e`. **Not implemented:** firmware load, GSP handoff, first channel, any GB10 compute (host-only work for P08 cut C is exhausted; the rest are operator steps after N1). | B7b QEMU probe gate PASS (aienos#302). Host self-tests, not an emulator: `CK_GSP_FW_INSPECT_SELFTEST: PASS` (22 mutations, #318); `CK_GSP_COT_ENCODE_SELFTEST: PASS` 80 checks (#319); `CK_GSP_BOOT_ARGS_ENCODE_SELFTEST: PASS` 142 checks and `CK_GSP_RPC_ENCODE_SELFTEST: PASS` 116 checks (#320); omega GPU engine 49 host / 50 freestanding and platform 6 checks (omega#416). No GB10 emulator exists. | NOT_RUN. |
| N5 | The P06 workflow runs through native GB10 within its frozen correctness, time and memory limits, with repeatable completion and backend evidence. | P09 | Nothing (P09 not started; needs N4 and P06). | None. | NOT_RUN. |
| N6 | All required cases pass on the physical candidate; an independent verifier agrees; unresolved outcomes remain explicitly unresolved. | P10 | Nothing (P10 not started). | None. | NOT_RUN. |
| N7 | Install, update and recovery work with no Linux installation or recovery USB required for the supported procedure. A BootNext return to Linux is insufficient. | P11, P12 | P11 cut 1 slot format, selection rules and host tool, aienos#321 `6e3c492` (design PROPOSED; no loader change). P11 cut 1b reproducible native package: aienos#322 `4958cbd` (`scripts/native_package.sh`, `docs/NATIVE_PACKAGE.md`; host build, manifest and owner-signature verification tool). Slot loader (cut 2a) approved by Drake 2026-10-12, narrowly scoped; in progress, not merged. Known-good Aienux recovery image (cut 4): not built. Today's rollback path is the one-time BootNext return to Linux (aienos#273), which is explicitly insufficient for N7. | Host only: `slot-test` 94 checks and `slot-free` PASS (aienos#321); `native_package_test.sh` 32 checks and the full image reproduced byte for byte across two clean builds at aienos `6e3c492` (sha256 `540b7f75fde9af1e0ac6dccead3a08e9eeb9083bb9088a3492f27b8112ac2303`, aienos#322 body). The four emulator tests Drake required before hardware (successful update, invalid signature, interrupted update, unsuccessful boot): NOT_RUN. | NOT_RUN. |

Work packages, in dependency order: P01 scope and pins (this addendum); P02 recoverable native boot preparation and operator access; P03 resident lifecycle separated from the diagnostic boot; P04 real volume-key unlock and trust binding; P05 physical storage and production continuity; P06 CPU inference and memory as the first useful workflow; P07 freestanding GPU boundary and device ownership; P08 GB10 firmware lifecycle and first compute; P09 frozen model on native GB10; P10 whole-lifecycle qualification; P11 install, update and recovery without Linux; P12 freeze, demonstrate, stop adding scope. P01 to P12 are work packages, not PR numbers. P07 interface work and P06 emulator work may proceed while physical prerequisites are prepared; physical gate closure keeps the recorded order.

Standing rules carried into every package: never compile the secret volume key into an image and never substitute TEST keys for it; never enable `CK_TEST_CONTINUITY` or any `CK_TEST_*` flag in a hardware image; "do not make the product by deleting `ck_reset()`" (the diagnostic builds stay intact beside the service image); every physical boot, device-mutating operation, firmware change or rollback experiment is a separate Drake-authorized attended window with a prepared package; no attended window was run by the planning request that produced this addendum.

### Four document conflicts, resolved for v1

1. **Loader A/B versus one-time BootNext.** The 2026-10-06 limitation list says the C loader A/B and rollback are parked; aienos#273 made the C kernel the one-time BootNext rollback candidate. Resolution: v1 boot selection is the one-time BootNext candidate plus a known-good Aienux image, because N7 forbids a Linux return as the recovery path. The A/B loader stays parked unless P11 finds it is the cheapest way to hold two native images; it is not a v1 gate on its own. *Update 2026-10-12 (Reconciliation R8):* P11 cut 1 found the two-slot loader to be the cheapest N7 path (aienos#321, `docs/NATIVE_IMAGE_SLOTS.md` section 1), and Drake approved it the same day, narrowly scoped: the frozen boot stub may change only for signed A/B image selection, boot-success tracking and rollback, and the emulator tests (successful update, invalid signature, interrupted update, unsuccessful boot) come before any hardware run. The known-good Aienux recovery image is still required for the dual-invalid case.
2. **Secure Boot OFF versus the owner-signed trust chain.** Secure Boot is off on the Spark (2026-10-01) and the TRUST-1 real-owner rows are BLOCKED_OPERATOR, while D1 requires an offline owner signing key for any release. Resolution: the v1 trust target is Aienux's own owner-signature verification (native C Ed25519, aienos#188/#189) of the image, the install package and the migration record, performed by Aienux itself after firmware hands over. Implemented on aienos main as of 2026-10-12: the migration record (aienos#189) and owner-signed artifacts after handover (`native/kernel/core/artifact_loader.c`); the image signature check exists only in host-side slot code (aienos#321) and is not on the boot path; install-package signing is a host tool (aienos#322). (Corrected 2026-10-12, Reconciliation R9.) Firmware-level Secure Boot stays OFF and is recorded as a v1 limit, not a gate. The owner-key ceremony is part of P04 and needs an attended window.
3. **aienos#35 names `aienos-cortex`; ADR 0022 names omega `rx_cortex` the canonical Cortex owner.** Resolution: the native continuity record of N2/N3 is the sealed C Store, written and read through the Omega CxStore adapter for Aienux (P06), so that its shape is the ADR 0022 canonical one. `aienos-cortex` (Rust) is not on the v1 path and is not promoted; aienos#35 is scoped to that reading by comment on the issue.
4. **NOT_RUN rows versus receipts.** Several status lines in this file say PASS for QEMU or host work under headings that read like hardware milestones. Resolution: the ledger above is the only native v1 status; a gate moves off NOT_RUN only with a receipt that names the physical machine, the pinned commits and the verifier identity, and a QEMU or host PASS is recorded as such in the status column, never as the gate's verdict.

Tracked on aien-spark/aien-architecture#190 (release-readiness program, lane L9 native) and on the aienos owner issues #31, #32, #34, #35, #285, #286.

### Release candidate RC-1 (native v1), pinned 2026-10-12

Release candidate RC-1 (native v1): aienos `4958cbdff2e16a71cee33eb3c6f5cd90a937f781`, omega `4d0bb369c25500634c53a8bfacd1ee1af9dab7b7`, physics `57aafa0d69d5d768e46164ff0963ffd87355ab0d`, aien-sovereign-core `35e2910ee28db4e73982e6a1c9f884eb02de334f`, aien-architecture `0ac89dfacad7956ea656f99525407a7af441f204` (each the GitHub main head read with `gh api repos/aien-dev/<repo>/commits/main` at 2026-10-12T15:39Z). The aienos commit is the squash merge of aienos#322 (merged 2026-10-12T15:38:48Z), as Drake asked (pin after #322). The aien-architecture commit is the main head before the change that records this pin; the record itself lands with it.

Rule: **the attended session boots exactly the aienos commit of RC-1**, built from a clean checkout of that commit, twice, with byte-identical results whose digests are recorded with the source revision, toolchain, inputs and resulting digest (Drake's correction of 2026-10-12: two identical builds prove reproducibility under recorded conditions only). A later aienos commit is booted only after a new candidate is pinned here. What the aienos image actually contains from the other repositories is fixed by aienos's own lock, not by the heads above: `omega.lock` vendors omega `rx_cortex.{c,h}` at `362c9ab50c8ecc3012dd2e3ac20329865ba80982` (aienos#313); omega main's own `physics.lock` names physics `6d7cf0d4d8eb2cda7b512100ff6058e25dbb3ddf`, 25 commits behind physics main (GitHub compare, read 2026-10-12). The first attended session plan is aienos `docs/ATTENDED_SESSION_N1.md` (aienos#323); it is NO-GO until the prerequisites it lists close (Reconciliation items R5 to R7 below).

### Reconciliation 2026-10-12

Every native v1 claim of this file (this addendum, and the native rows of the 2026-10-08 (late) work-order table) was checked against GitHub main of aienos (`6e3c492`, then `4958cbd` after aienos#322 merged, and the merged PRs named), omega and aien-architecture on 2026-10-12, by reading the merged code, the gate scripts and the PR bodies. Rule applied: implementation and evidence truth beats planning claims; completed work is reopened only for a specific defect or unmet acceptance criterion (none was reopened). Overstated claims are fixed in place; stale or understated ones are corrected in the gate table above and listed here.

| # | claim (where) | evidence | verdict | action |
|---|---|---|---|---|
| R1 | "P03 resident lifecycle (`CK_SERVICE` image) in review as aienos#308" (N1 status, first version) | aienos#308 MERGED `adb4dd0`; `native/kernel/core/lifecycle.c` on main | understated (stale) | gate table rewritten |
| R2 | "B7b staging package not yet prepared (P02)" (N1 status) | aienos#309 MERGED `6a1ec34`; `scripts/stage_one_time_boot_ck_b7b.sh` on main | understated (stale) | gate table rewritten |
| R3 | "Service image stays LOCKED until P04" (N1 status) | P04 cut 1 recovery keyslot unlock aienos#310 `1feaca1` (`unlock <64-hex>`, LIFECYCLE rows 168 to 170 QEMU PASS); the boot still starts LOCKED by design because TPM Slot 0 refuses (`svc/store_boot.c` `ck_store_production_keys`, aienos#32 BLOCKED_HARDWARE) | understated | gate table rewritten |
| R4 | "Store engine and continuity exist in QEMU with TEST keys only" (N2 status) | production Store through the recovery keyslot (aienos#310, #316, #317) and production continuity (aienos#311) on main; LIFECYCLE rows 168 to 173 and 181 to 185 run on the production service image (QEMU, local runs) | understated | gate table rewritten |
| R5 | "Native CPU inference is QEMU-only via fw_cfg, which the Spark does not have" (N3 status) and "the kernel's model source today is the QEMU fw_cfg channel" (2026-10-08 (late) table, step 5) | the boot-disk source (`MODEL.MAP` read through firmware Block I/O before ExitBootServices) merged 2026-10-04 as aienos#254 `25836ba`, QEMU disk mode kernel PASS (PR body), staged by `scripts/stage_one_time_boot_ck.sh`; `native/kernel/core/infer.c` `ck_infer_run` source 1. But the service image that N3 needs cannot use it on hardware: `native/kernel/Makefile` lines 264 to 266 refuse `CK_INFER_LIB` with `CK_HARDWARE_STAGING`, and the resident session ran only with TEST keys over fw_cfg (rows 174 to 176; `GATES.md` INFER section: "the hardware service image has no inference yet") | understated for the one-shot image; accurate for the service image | N3 row rewritten; the 2026-10-08 line is a dated snapshot and stays, corrected by this row |
| R6 | (not recorded) operator input on the Spark for the service image | input is PL011 serial only (`core/lifecycle.c` header; `GATES.md` row 167b); `core/console.c` lines 185 to 193 report no receiver for a 16550 UART, and the lifecycle then prints `REFUSED no operator input` and stops; the Spark console is 16550-style at `0x16A00000` (aienos `docs/MILESTONES.md` line 239; Linux boots with `earlycon=uart,mmio32,0x16A00000 console=ttyS0,921600`, aienos `evidence/trust1_gate0_capture_2026-09-30/eventlog_parsed.yaml` line 747). The SPCR interface type is UNVERIFIED (root-only table, not read) | gap, unmet N1 criterion ("operator input ... work") | recorded in N1 "not implemented" |
| R7 | (not recorded) where the Store lives on the Spark | the kernel writes only inside one GPT partition of type `38DAAC89-5EAD-4B40-8B1E-3687A7418061` (aienos `native/kernel/README.md` lines 439 to 450); the Spark's only NVMe holds the ESP and the Linux root, which ends 33 sectors before the end of the disk (read-only `/sys/block/nvme0n1`, 2026-10-12) | gap, physical prerequisite for N2 and N3; needs an owner decision (it changes the Linux disk) | recorded in N2 |
| R8 | "The A/B loader stays parked unless P11 finds it is the cheapest way to hold two native images" (conflict 1) | P11 cut 1 made that finding (aienos#321 `6e3c492`, `docs/NATIVE_IMAGE_SLOTS.md` section 1); Drake approved the slot loader on 2026-10-12, narrowly: the frozen stub may change only for signed A/B selection, boot-success tracking and rollback, with emulator tests first (successful update, invalid signature, interrupted update, unsuccessful boot) | superseded by the owner's decision | dated note added to conflict 1 |
| R9 | "v1 trust is AIENOS's own owner-signature verification ... of the image, the install package and the migration record, performed by AIENOS itself after firmware hands over" (conflict 2) | on main, Aienux verifies owner-signed artifacts after handover (`native/kernel/core/artifact_loader.c` `cka_verify`) and the migration record (aienos#189); no image signature is verified on the boot path (`slot_select.c` is linked only into the host tool and the `slot-free` check, `native/kernel/Makefile` lines 1544 to 1562); the install package signing is aienos#322 (host tool) | overstated if read as current state | fixed in place: the sentence now says what is implemented and what is target |
| R10 | "the native continuity record of N2/N3 is the sealed C Store, written and read through the Omega CxStore adapter ... aienos#35 is scoped to that reading by comment" (conflict 3) | aienos#313 `543c1fc` (vendored omega `362c9ab`, `omega.lock`); comment on aienos#35 2026-10-12T04:10:45Z | matches | none |
| R11 | "a gate moves off NOT_RUN only with a receipt ..." (conflict 4) | every N gate is NOT_RUN in the physical column; no physical receipt exists | matches | evidence-strength note added above the gate table (LIFECYCLE is not in `ck_gates.sh`; INFER not required in CI) |
| R12 | candidate pins of 2026-10-12 ~03:40Z | historical; each commit is on its repository's default branch (GitHub compare, 2026-10-12; atlas's default branch is `master`) | matches (historical) | superseded by RC-1 for the attended session |
| R13 | standing rule "never enable `CK_TEST_CONTINUITY` or any `CK_TEST_*` flag in a hardware image" | `native/kernel/Makefile` refuses every `CK_TEST_*`, `CK_SERVICE_TEST_KEYS`, `CK_INFER_LIB` and `CK_RUST_LIBS` with `CK_HARDWARE_STAGING` (e.g. lines 131, 148, 176, 202, 223, 249, 265); `GATES.md` row 167a | matches | none |
| R14 | "Tracked on aien-spark/aien-architecture#190 ... and on the aienos owner issues #31, #32, #34, #35, #285, #286" | all seven open on GitHub 2026-10-12; ledger comment on #190 at 2026-10-12T04:10:45Z | matches | none |
| R15 | CI coverage of the merged native v1 cuts (no claim in this file; recorded for the evidence column) | the aienos `ck-kernel.yml` workflow was refused by GitHub from aienos#313 (2026-10-12 ~07:42Z) until aienos#318 quoted the offending step name, so aienos#313 to #317 merged without CI kernel tests; `C kernel (CK) gates` has passed on every aienos main commit since `fcb3113` (`gh run list`, 2026-10-12) | recorded | none |

## Addendum 2026-10-14: one release coordinator and one candidate evidence ledger

Drake's direction of 2026-10-14: use [aien-architecture#190](https://github.com/aien-spark/aien-architecture/issues/190) as the release coordinator; every active workstream delivers evidence toward the same frozen whole-system candidate. Most engineering effort goes to trusted native execution, physical GB10 qualification, inference correctness and recovery. Synapse, Atlas evaluation and RSI continue as bounded parallel workstreams.

### Coordination and capacity

1. Issue #190 owns the delivery ledger: component owner, issue/PR, target gate, candidate identity, prerequisites, next evidence packet and unresolved objections. Component issues retain code ownership. This file retains execution authority; `doctrine/ROADMAP.md` retains milestone status.
2. More than half of active implementation capacity is reserved for the release critical path: required verification gates, signed execution/approval, native operator/storage/CPU workflow, physical GB10, real-model inference and recovery. Critical-path work has first claim on hardware windows and shared build/qualification resources.
3. Synapse, Atlas evaluation and RSI each have at most one active bounded deliverable. They share the remaining capacity, preserve existing authority boundaries, and do not introduce a release dependency on wholesale source-control migration, a new agent framework or recursive improvement. Their packets are reviewed on #190 before any scope expands.
4. A workstream starts by recording its owner, paths, acceptance/control cases, resource needs and candidate target on its owning issue and #190. Existing claimed work is reused. An unclaimed task remains unassigned; coordination wording alone does not establish an active executor.

### Candidate discipline

The native RC-1 pins recorded above remain the authorized frozen native candidate. This addendum does not replace them with current heads or the heads of open PRs. RC-1 is a development candidate with outstanding gates, not a qualified release.

The next candidate is frozen only after #190 records:

- the required implementation and CI fixes, their merged revisions, and genuinely executed required gates with negative-control evidence;
- the complete consumed dependency closure from lock files, including vendored sources and protocol/tool pins, reconciled with the declared repository revisions;
- exact image, executable, model/weight, tokenizer/template, configuration, firmware, acceptance-contract and public-authority identities, with hashes and recorded build inputs;
- two clean builds with matching artifact hashes, an independently reviewed manifest and its immutable digest, and a prepared recovery procedure;
- the selected native workflow/model and its frozen resource/correctness limits. The hosted 30B reference and the native model each retain their own identities and evidence class inside the one candidate record.

The successor gets a new immutable candidate record in `qualification/candidates/` and a pin entry in this file, linked from #190. Existing frozen records and the frozen `ACCEPTANCE_E2E.md` are preserved. The native adaptation of E1-E6 must be frozen as a separate contract before its acceptance campaign; host-specific SIGKILL/daemon rows are not silently reinterpreted as native tests.

Until that freeze, reports from newer component revisions are readiness evidence. After freeze, a required code, artifact, model, policy or dependency change requires a successor candidate and reruns of affected and integrated gates. Candidate-mismatched or incomplete evidence cannot promote a release.

### Delivery and physical order

The native N1-N7 prerequisite order remains in force. Trusted execution, CPU workflow and recovery preparation can progress together where their paths and resources are independent. Physical boot, device changes, firmware operations and rollback tests retain the separate attended authorization requirements. The storage preparation in aienos#336 requires verified backup and a reviewed recovery procedure before any disk change.

Real 30B/KV qualification follows sovereign-core#507 correctness, #508 performance, then #509 operations, using the actual device/model and declared server/engine builds. A Linux-hosted PASS supports reference qualification and never closes native N4/N5. Persistent KV remains opt-in until all three gates pass.

Each delivery includes candidate/manifest identity, actual consumed revisions and artifact hashes, gate and evidence class, exact reproduction inputs/actions, outcomes for every case/control, immutable raw-evidence links, verifier identity/independence and unresolved limits. Existing signed receipt formats remain intact; this coordination metadata can be an adjacent delivery record. Details and the owner table are in `docs/plans/release-readiness/INTEGRATION_PLAN.md`, section 9.

Release acceptance requires E1-E6 and physical N1-N7 against the same frozen candidate, with the matching controls and independent verdicts. Component, Pi, QEMU and hosted results retain their own labels. No milestone status changes in this addendum, and no physical acceptance PASS is claimed.

## Addendum 2026-12-12: OpenHumanity Constitutional Layer and Track A Trust-Chain Closure (ARCH-0047)

Drake's direction of 2026-12-12 locks the multi-node OpenHumanity blueprint (`docs/adr/0047-open-humanity-constitutional-layer.md`) and requires closing Phase 0 trust-chain, wire-format, and formal-lifter bugs (Track A) before Phase 1 wiring in `open-humanity`:

1. **Architecture & admission decisions (locked 2026-12-12):**
   - `open-humanity` serves as the thin constitutional governance root above modular `bazinga`, `omega-halo`, `omega-droid-net`, `omega-fleet`, `omega-telepathy`, `omega-exit`, and `p2126` (`oh-share` and `oh-infer` queued in Phase 1 for Pure `OM-2` porting from GitHub `main` Rust scaffolding).
   - Peer entry is proof-first: zero free egress or GPU quota until a peer clears its first `OMRC01`-proven `T > 0` contribution; read-only `OMBN01` pull and proof submission stay permissionless.

2. **Track A verified closure ledger (2026-12-12):**
   - `omega-halo` (`d187a5b52fd0099b07a64795cafaaa1ae90d7c63`, landed on `~/git/omega-halo.git`, `interplane.io`, `github.com/drakestapleton/omega-halo`): Disjoint 192-byte `OMPR01` receipt layout, `OMHLV1` lease magic rename, and 3 Lean 4 theorems (`22/22` decls, `sorry_count: 0`, `native_decide_count: 0`, `#print axioms: [propext, Classical.choice, Quot.sound]`, `broken_model_controls: verified`). Verified on Linux AArch64 host + `qemu-x86_64` selftest + `gate_halo_e2e.sh` + `SHA256SUMS.txt` + `receipt-lint-cli.js`. `omega-halo-macos` Darwin execution: `NOT_RUN`.
   - `bazinga` (`495a3e5e7e10e8a4d4c52a5d3c3a2c295916c9bf`, landed on `~/git/bazinga.git`, `interplane.io`, `github.com/drakestapleton/bazinga`): Ed25519 signature + trailer/target enforcement for 176-byte `OMQT01` Bridge & Funnel parsers, `OMIN01` `max_cycles` enforcement (`rc=44`) in `admit-atom`, and 5 Lean 4 theorems (`39/39` decls, `sorry_count: 0`, `native_decide_count: 0`, `#print axioms: [propext, Classical.choice, Quot.sound]`, `broken_model_controls: verified`). Verified via `gate.sh` (`148/148` host + `qemu-x86_64`), `omega-droid-net/tests/gate_bazinga_bridge.sh` (`52/52`), `SHA256SUMS.txt`, and `receipt-lint-cli.js`.
   - `omega-inspector` (`904ef25bee42cab5563bdbe79d500c23664edc0e`, landed on `~/git/omega-inspector.git`, `interplane.io`, `github.com/drakestapleton/omega-inspector`; installed at `~/.local/bin/omega-proc` & `~/.local/bin/omega-inspector`): Fail-closed `OSC1IR -> Lean 4` lifting (`PR_ERR_IR = 4`), `OSC1IR v2` (`version=10`) 28-byte contract verification and auto-proved `@pure` Lean theorems, and `omsc01_layout_exact` (`672` B = `32 + 10 * 64`) in `proofs/OmegaInspectorComposition.lean` (`sorry_count: 0`, `native_decide_count: 0`, `#print axioms: [propext, Classical.choice, Quot.sound]`, `broken_model_controls: verified` including `neg_control_wrong_header_len_rejected`). Verified via `build.sh linux`, `omega-inspector scan --strict`, `tests/unit/test_proc.sh`, `tests/unit/run_unit.sh`, Lean 4 checks, `SHA256SUMS.txt`, and `receipt-lint-cli.js`. macOS build and browser CDP E2E: `NOT_RUN`.
   - `synapse-claims` (`e3732ff9b6125a1c2fc8c57e9b4b0047a72e3dd1` on `wip`, landed on `~/git/synapse-claims.git` & `interplane.io`; installed at `~/.local/bin/omfb-broker`): Mandatory `--pubkey`/`--seed` pinning (`rc=3`), `--fd-delta` check against `omin[144..151]` (`FB_RC_BREACH = 10`), per-resource `BOARD.md` tracking, and 1-byte overflow refusal + atomic `omfb.<tip16>.bin` rotation at 8,192 frames. Verified via `scan --strict`, `tests/test_omfb.sh` (`events=12` + 8192-frame rotation, `12` negative controls), and `receipt-lint-cli.js`.
   - `interplane-native` (`12bd9191a0164affb61c57fc5c09edc7be4df483`, landed in `~/work/interplane-native` & `~/workspace/p2126/interplane-native`; installed under `~/.local/opt/interplane-v2/` + `~/.local/bin/zinga`): `OMQT01`/`OMIN01` sync from `bazinga`, pure `OM-2` OpenSSH Ed25519 base64->32B pubkey extractor, mandatory `OMRC01` `--pubkey` pinning + 11-arg `OMRC01 + OMIN01` landing + stored `capsules/<sha>.omrc` re-verification inside `ipl verify`. Verified via `scan --strict`, `tests/run.sh` (`GATE PASS cases=418`), `tests/test_omrc_two_tier.sh` (`17/17`), and `tests/zinga-gate.sh` (`pass=80 fail=0`). `zinga-macos` Darwin execution: `NOT_RUN`.

3. **Sibling & Phase 1 queue baseline:** `open-humanity` (`035e3ab155fa823c055700f40e5da6573d6377ac` `main` on Interplane; `d929a34d` Rust upstream on GitHub), `omega-droid-net` (`86f53dc9aabbcd7ab6e9ec3d5bc61dd9836bce68` bare/GitHub, `c138d40f` Interplane store), `omega-fleet` (`54bc7dfa30f2d5e24ca5b7e632a518eaf80052f1` bare, `11c2ca04` Interplane store), `omega-telepathy` (`55dcfdb42d2d0945120bb1651c3cd31ee2e9a72c`), `omega-exit` (`31a2c7a883271d59b330592d0012e75df68eae90`). No milestone status row in `doctrine/ROADMAP.md` changes from this addendum.

## Addendum 2026-12-12b: ADR 0047 Two-Tier Admission Clarification (`omega-halo` M2 Reconciliation)

Drake's clarification of 2026-12-12 amends `docs/adr/0047-open-humanity-constitutional-layer.md` (Amendment `2026-12-12b`) to reconcile `omega-halo` Milestone 2 (`b2999fb`) and hardening (`9859e1b`) with ADR 0047's proof-first rule while preserving zero free rides everywhere:

1. **Two-Tier Admission Boundary:**
   - Unverified and `OMQT01`-quarantined peers stay strictly `quota = 0` everywhere; read-only `OMBN01` pull and proof submission remain permissionless.
   - **Base VPN Onboarding (`lane = 1`):** Verified ~10-second nonce-bound `OMBN01` useful work (LABS / Covering Array, server-verified) unlocks bounded `5 GiB/day` (`5120 MiB/day`) Base VPN egress, capped by the `100 GiB/month` GCP base breaker, `max_base = 100` active base leases, and volatile RAM-only `/24` anti-Sybil bucket (`max_prefix = 2`).
   - **Express Lane, Contributor Reserve & All Compute (`lane = 2` / `oh-infer` / `OMSW01`):** Strictly `quota = 0` until a peer clears a server-verified `OMRC01`-proven positive Turing breakthrough (`T > 0`, `>= 1,000,000 ub`) or operates a verified Sovereign Seed. Client self-declared `omrc_flag` / `delta_ub` escalation is refused fail-closed.
2. **Evidence Separation & Non-Escalation:** Issued `192 B` `OMHLV1` leases and verified `176 B` `OMCR01` exit consumption receipts (`OMCR01-RCPT-V1`) are recorded as separate evidence artifacts. A valid Halo lease grants zero vault, account, signing, or payment authority (`omega-mandate` remains strictly private and separate).
3. **Ecosystem Waist Alignment:** `omega-halo` (`OM_WAIST_V1.1`) retires placeholder `OMMX01` and aligns to `omega-immortal` (`2b4b26e`: `OMUM01`/`OMPT01`/`OMIA01`/`OMCR01`+`om-kernel`/`OMGN01`), read-only `astra-cortex` MCP, and `omega-evidentia` (`f85e148`: `OMEV01` + `LEAN_SEVERANCE`). No milestone status row in `doctrine/ROADMAP.md` changes from this addendum, and no existing text in this document is removed.

## Addendum 2026-12-12c: Global Magic Registry, First Issue Constitution, and `open-humanity` M1 to M3 Scope

1. **Global Magic Registry (`registry/MAGIC_REGISTRY.tsv` + `tools/magic_registry_check.om`):** Added Pure Seeded `OM-2` uniqueness verification (`33` unique magics and domain tags, 0 duplicates, 3 negative controls verified). Active collisions (`omega-halo` `OMCR01 -> OMHC01`, `omega-mandate` `OMPC01 -> OMMC01` and `OMBG01 -> OMMB01`) are tracked in `registry/MAGIC_COLLISIONS_PENDING.tsv` and queued for execution once the live sibling sessions in those two working trees finish.
2. **Aligned `open-humanity` M1 to M3 Execution Sequence:**
   - **M1:** First Issue `CONSTITUTION.md` (no Amendment I; Pure Seeded `OM-2` Article II + Dual-Tier admission and formal verification principles), `halo.waist.tsv`, Pure-OM-2 Constitutional Gate (`OHCS01`), Lean 4 + `omega-evidentia` (`OMEV01`/`OMEC01`) + `OSC1IR` mutant collider.
   - **M2:** Pure-OM-2 Personal Data Firewall, Identity Quarantine, and agile `OHCN01`/`OHTX01` consent records (decoupled from private `omega-mandate` until Gates C to F) + dual proofs.
   - **M3:** Pure-OM-2 peer-help relay and client (`OHRL01` over `OMTN01`/`OMPR01`, `OMQT01` 3-strike quarantine), retirement of legacy Rust `crates/` and `systemd` units, and atomic Spark cutover under `aien-supervise`. Distributed GPU inference remains delegated to `omega-halo` M6 + cross-vendor `omega-mv` (`q36-35b`, `omega-serve-amd`, `omega-serve-nv`). No milestone status row in `doctrine/ROADMAP.md` changes from this addendum.

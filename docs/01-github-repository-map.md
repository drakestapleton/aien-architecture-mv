# GitHub Repository Map

Snapshot-oriented map of the AIEN GitHub ecosystem, checked against `gh repo list aien-dev` on 2026-10-01. Code remains authoritative. "Archived" means the GitHub repository is read-only. Whether each archived component now lives as a crate in `aien-sovereign-core` is UNVERIFIED here (confirmed only for `spark-crumbs`, per docs/CRUMB_PROTOCOL.md).

## Core program repositories

| Repository | Visibility | Role |
|---|---|---|
| `aien-dev/aienux` | public | Aienux, the kernel of AienOS (pre-alpha), not the whole operating system. |
| `aien-dev/AienOS-nv` | public | GitHub description: "AienOS: my sovereign operating system for AI on hardware I own. Part of Sovereign Intelligence (aien-dev/sovereign-intelligence)." README: "This repository describes AienOS and links its parts. It publishes no releases." AienOS is the operating-system layer of Sovereign Intelligence (SI) ([ADR 0045](https://github.com/aien-dev/aien-architecture-mv/blob/f13c623/docs/adr/0045-aienix-retired-sovereign-intelligence-center.md)). |
| `aien-dev/aienix` | public | Retired. It is no longer the core tree or the newcomer entry point. [sovereign-intelligence](https://github.com/aien-dev/sovereign-intelligence) is the integration, release and install center, and the place where the signed Spark test runs. The whole system is Sovereign Intelligence (SI); AienOS is only the operating-system layer ([ADR 0045](adr/0045-aienix-retired-sovereign-intelligence-center.md)). |
| `aien-spark/omega` | public | Omega, the C reaction runtime and compiler. |
| `aien-spark/physics` | public | FORGE machine realization plus historical Atlas/PHYSICS boot evidence. The subsystem was renamed FORGE by [ADR 0014](adr/0014-rename-machine-physics-to-forge.md), which keeps the existing `aien-spark/physics` repository name and history. The GitHub description is empty. |
| `aien-dev/atlas` | public | Atlas, the bare-metal boot layer. The GitHub description is empty. |
| `aien-spark/aien-protocols` | public | Protocol authority (see below). |
| `aien-spark/aien-architecture` | public | This repository. |
| `aien-dev/aien-sealed` | private | Name only. Holds evaluator-only material; never given to a candidate under test. |

Other live public repositories: `aien-dev/aien-edge`, `aien-dev/aienos.com`, `aien-spark/drakestapleton.com` (merged into https://www.aienos.com/engineer/ on 2026-10-26; now serves only redirect stubs), `aien-spark/aien-dev` (profile), `aien-dev/.github`, `aien-spark/aegis-runtime`, `aien-spark/spark-rsi`, `aien-spark/benchmarks`, `aien-spark/open-humanity`.

## Canonical composition root

### `aien-spark/aien-sovereign-core`
https://github.com/aien-spark/aien-sovereign-core

Primary composition repository. Current workspace includes runtime, inference ABI/runtime, KV cache, scheduler, platform, Cortex mirror, AEGIS mirror, adapters, cockpit, supervisor, debugger, harness, dream, inquisitor, harvester, mail, and related crates.

Key target paths:

```text
crates/aien-runtime
crates/aien-inference-abi
crates/aien-inference-runtime
crates/aien-kv-cache
crates/aien-scheduler
crates/aien-platform
crates/aien-platform-linux
crates/cortex-rs
crates/spark-aegis
crates/spark-debugger
crates/spark-harness
crates/spark-inquisitor
crates/spark-mail-rs
```

## Protocol authority

### `aien-spark/aien-protocols`
https://github.com/aien-spark/aien-protocols

Canonical cross-process/cross-repo types:

- protocol types,
- agent state ABI,
- inference protocol/client,
- action/event protocol,
- evaluation protocol,
- provenance,
- probes.

Target architectural rule: typed boundaries should converge here or into narrowly scoped protocol crates in the sovereign core.

## Policy / safety

### `aien-spark/aegis-runtime`
https://github.com/aien-spark/aegis-runtime

Current home of:

- pre-dispatch enforcement,
- workspace capability,
- skill registry,
- vault resolver,
- probe-policy machinery.

Target: AEGIS owns authorization; Capability Graph owns discovery/routing.

## Memory

### `aien-dev/cortex-rs` (ARCHIVED, read-only)
https://github.com/aien-dev/cortex-rs

Durable memory and knowledge engine.

Current schema includes:

- spaces,
- entities,
- claims,
- sessions,
- events,
- summaries,
- memory candidates,
- candidate evidence,
- promotion receipts,
- claim evidence,
- security/evidence records.

## Recursive self-improvement

### `aien-spark/spark-rsi`
https://github.com/aien-spark/spark-rsi

Candidate proposal, evaluation, judge, canary, rollback, and promotion.

## Benchmarks

### `aien-spark/benchmarks`
https://github.com/aien-spark/benchmarks

Canonical performance/provenance benchmark work should be linked from this repo rather than copied into architecture docs.

Prime Drag Race suite: lives in `aien-spark/benchmarks` under `prime-drag-race/` (contract, runner, receipts). The native GB10 implementation is in `aien-spark/omega` under `bench/prime_race/` (PR #303). Speed is measured against the machine's physical limit, and correctness against my own reference; there is no outside entry. Environment measured so far: Linux-hosted GB10, not Aienux.

## Local composition

### `aien-dev/aien-local-stack` (ARCHIVED, read-only)
https://github.com/aien-dev/aien-local-stack

Useful integration proof combining protocol crates, AEGIS, and sovereign-core components.

## Existing MCP compatibility fixtures

### `aien-dev/spark-debugger` (ARCHIVED, read-only)
https://github.com/aien-dev/spark-debugger

Contains a hand-written Rust stdio JSON-RPC MCP server.

### `aien-dev/aien-harness` (ARCHIVED, read-only)
https://github.com/aien-dev/aien-harness

Contains another hand-written Rust stdio MCP server around evaluation/validation capabilities.

Target: migrate protocol ownership into `aien-sovereign-core/crates/aien-mcp`; retain old servers temporarily as compatibility fixtures.

## Distributed / coordination / experimentation satellites

- `aien-dev/spark-hive` (archived, read-only)
- `aien-dev/spark-supervisor` (archived, read-only)
- `aien-dev/spark-dream` (archived, read-only)
- `aien-dev/spark-debugger` (archived, read-only)
- `aien-dev/spark-inquisitor` (archived, read-only)
- `aien-dev/spark-adapters` (archived, read-only)
- `aien-dev/harvester` (archived, read-only)
- `aien-spark/open-humanity`
- `aien-spark/crumb-spec` (archived, read-only)
- `aien-spark/spark-crumbs` (archived, read-only)

These should link to this repo for system-wide architecture while retaining component-specific documentation locally.

## Open Humanity

### `open-humanity` (Constitutional Root, ARCH-0047)
- Interplane: https://interplane.io/drakestapleton/open-humanity (`035e3ab155fa823c055700f40e5da6573d6377ac` on `main`; Rust upstream mirror: `https://github.com/aien-spark/open-humanity`)
- Role: Thin top-level constitutional layer (`CONSTITUTION.md`), Personal Data Firewall, and proof-first (`T > 0`) peer admission over modular `bazinga`, `omega-halo`, `omega-droid-net`, `omega-fleet`, `omega-telepathy`, `omega-exit`, and `p2126`. Historical notes under `omega-mv/protocol/open-humanity/` track the November 2026 `OM-2` conversion (`54778b62`).

## Sovereign Network, Proof Lattice, and p2126 Plane (ARCH-0047)

| Repository | Interplane / Local Head | Role |
|---|---|---|
| `open-humanity` | `035e3ab155fa823c055700f40e5da6573d6377ac` (`main`) | Constitutional governance layer (`CONSTITUTION.md`, proof-first admission; Phase 1 `oh-share`/`oh-infer` Pure `OM-2` port queued) |
| `omega-halo` | `d187a5b52fd0099b07a64795cafaaa1ae90d7c63` (`main`) | Global exit-pool & Personal Realm / Commons isolation (`OMHLV1` leases, 192 B `OMPR01` receipts, formal layout proofs) |
| `bazinga` | `495a3e5e7e10e8a4d4c52a5d3c3a2c295916c9bf` (`main`) | Conflict-free Confluent Proof Lattice (`OMZA01`, signed `OMQT01` quarantine/revocation, `OMIN01` budgets, formal lattice proofs) |
| `omega-droid-net` | `86f53dc9aabbcd7ab6e9ec3d5bc61dd9836bce68` (`main` bare/GitHub; Interplane store `c138d40f`) | Encrypted multi-continent mesh, `OMTN01` Bazinga tunnel, quarantine relay, W^X `memfd` gene bridge |
| `omega-fleet` | `54bc7dfa30f2d5e24ca5b7e632a518eaf80052f1` (`main` bare; Interplane store `11c2ca04`) | Multi-node fleet RSI coordination & `OMZA01` proof-lattice metrics |
| `omega-telepathy` | `55dcfdb42d2d0945120bb1651c3cd31ee2e9a72c` (`main`) | Zero-copy low-latency node telemetry / peer messaging |
| `omega-exit` | `31a2c7a883271d59b330592d0012e75df68eae90` (`main`) | Pure-Omega multi-VPS egress router & 2-tier express/bulk mux |
| `omega-inspector` (`p2126`) | `904ef25bee42cab5563bdbe79d500c23664edc0e` (`main`) | Causal trace auditor, `OSC1IR v2 -> Lean 4` fail-closed lifter (`omega-proc`), `672`-byte `OMSC01` verifier |
| `synapse-claims` (`p2126`) | `e3732ff9b6125a1c2fc8c57e9b4b0047a72e3dd1` (`wip`) | Signed `OMFB01` broker (`omfb-broker`) with signer pinning, `--fd-delta` enforcement, per-resource `BOARD.md` tracking, 8192-frame archival |
| `interplane-native` (`p2126`) | `12bd9191a0164affb61c57fc5c09edc7be4df483` (Spark `~/work/interplane-native`) | Two-tier `OMRC01 + OMIN01` atomic landing (`ipl-v2`) and `zinga` (`OMQT01`/`OMIN01` synced from `bazinga`) |

## Source-of-truth policy

Architecture docs should never silently replace code inspection. A documentation update that claims a feature is complete should include:

- repository,
- branch/commit or PR,
- relevant implementation path,
- test or provenance evidence.

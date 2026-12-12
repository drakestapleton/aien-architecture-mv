# AIEN Fabric and Portable Compute

## Goal

Every compatible computer can contribute without becoming an architectural special case.

```text
Machine 1
Machine 2
Machine 3
...
Machine N
```

Hardware details are advertised capabilities.

## Logical structure

```mermaid
flowchart TD
    RT[Logical AIEN Runtime] --> F[Fabric]
    F --> M1[Machine 1]
    F --> M2[Machine 2]
    F --> M3[Machine 3]
    F --> MN[Machine N]
```

## Machine advertisement

```rust
pub struct NodeAdvertisement {
    pub machine: MachineId,
    pub hardware: HardwareCapabilities,
    pub accelerators: Vec<AcceleratorCaps>,
    pub tools: Vec<ToolProvider>,
    pub skills: Vec<SkillProvider>,
    pub models: Vec<ModelDigest>,
    pub resources: ResourceState,
    pub network: NetworkState,
}
```

## Placement must consider

- memory,
- compute class,
- dtype/kernel support,
- model availability,
- tool availability,
- credential resolvability,
- policy,
- network latency/bandwidth,
- current load,
- thermal/power state.

## Preferred work granularity

Over ordinary LAN/Wi-Fi:

- whole J-Space branches,
- tool calls,
- evaluators,
- model replicas,
- embeddings,
- compilation/tests.

Only use fine-grained layer/tensor partitioning when topology measurements justify it.

## Portable accelerator rule

Core runtime APIs must not be CUDA-shaped.

Target:

1. optimized CPU baseline,
2. Omega GPU backend (AIEN-owned kernels; Modular MAX and Mojo were removed on 2026-10-15),
3. optional broader fallback later if needed.

The scheduler should ask about capabilities (`bf16`, `fp4`, memory, unified memory, etc.), not vendor model names.

## Failure model

Work is leased.

If Machine 2 disappears:

1. lease expires,
2. durable identifiers remain,
3. work is reconstructed,
4. another Machine receives the task.

Global identity is distributed. Memory ownership is local.

## Constitutional Governance and Multi-Node Overlay (ARCH-0047)

Across WAN/continental deployments, Fabric nodes compose under four Pure `OM-2` boundaries:

- **Constitutional root (`open-humanity`):** Enforces `CONSTITUTION.md`, Personal Data Firewall sanitization, and proof-first peer admission (`0` free egress or GPU quota until first `OMRC01`-proven `T > 0` atom; `OMBN01` read-only pull stays permissionless).
- **Proof lattice (`bazinga`):** Converges promoted artifacts under `OMZA01`, Ed25519-signed `OMQT01` quarantine/revocation records, and `OMIN01` budget bounds.
- **Mesh & exit routing (`omega-droid-net`, `omega-fleet`, `omega-telepathy`, `omega-halo`, `omega-exit`):** Propagates `OMTN01` tunnels, quarantine state, W^X `memfd` gene relays, and `OMHLV1` / `OMPR01` exit leases.
- **Capsule & broker enforcement (`p2126`):** `omega-inspector` (`omega-proc`, `OMSC01`), `synapse-claims` (`OMFB01` `omfb-broker`), and `interplane-native` (`ipl-v2` `OMRC01 + OMIN01` + `zinga`) enforce binary capability, budget, and landing proofs before state mutation.

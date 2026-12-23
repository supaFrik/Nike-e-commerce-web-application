# Agent Architecture — Phase A Blueprint

> **Recommendation, not implementation.** This document separates source-backed current state from proposed architecture. Repository evidence does not establish deployed behavior. No provider, model, runtime, or service activation is assumed.

## Current architecture (source-backed)

```mermaid
flowchart LR
  U[Existing web caller] -->|Verified: chat route| G[Existing Spring AI gateway]
  G -->|Verified: internal JWT + service token| S[Existing FastAPI sidecar]
  S -->|Verified: internal HTTP, caller JWT + service token| A[Existing Spring application]
  A --> D[(Existing application persistence)]
  S -->|Verified: retrieval path| R[Existing retriever]
  R --> Q[(Qdrant configured in source)]
  S --> C[(Redis configured for cache)]
  S --> O[Existing sidecar telemetry hooks]
  A --> H[Existing HITL ticket service and reviewer routes]
```

**Evidence — verified source/configuration, not runtime:** Spring gateway mints caller context and calls the sidecar; sidecar validates tokens, invokes Spring internal tools, orchestrates retrieval and cache, and emits telemetry. Existing HITL ticket/reviewer paths are present. (`docs/ai-agent/01-current-state.md:11-17`; `docs/ai-agent/05-role-permission-matrix.md:7-10`; `docs/ai-agent/06-tool-registry.md:5-11,35-37`; `docs/ai-agent/07-knowledge-base.md:17-20`)

## Proposed target architecture

```mermaid
flowchart LR
  U[Existing web caller] -->|Proposed: existing authenticated boundary| G[Existing Spring gateway]
  G -->|Proposed: scoped caller context| S[Existing sidecar, proposed agent orchestration]
  S -->|Proposed: one agent selects bounded tools| L[Replaceable LLM provider adapter]
  S -->|Proposed: retrieval only for approved KB content| R[Existing retriever, proposed governed corpus]
  S -->|Proposed: typed calls, server authorization remains decisive| A[Existing Spring business tools]
  A --> D[(Existing application persistence)]
  S -.->|Proposed: no shared cache for caller-specific or privileged live output| C[(Existing Redis)]
  S -->|Proposed: redacted events and audit correlation| O[Existing telemetry hooks, proposed controls]
  S -->|Proposed: explicit escalation with minimal context| H[Existing HITL/contact routes, proposed handoff contract]
```

All proposed edges/nodes are explicitly marked. The agent is an orchestration layer, not an authority or source of truth. **MVP recommendation: one agent with a small tool-oriented surface**—approved KB retrieval plus narrowly scoped, existing read tools for product information and own-order/payment summaries, subject to owner approval and security validation. Keep mutations, staff/admin tools, generic HITL creation, checkout/payment initiation, and refund execution outside this initial scope. Existing route evidence does not itself authorize this proposal. (`docs/ai-agent/04-intent-taxonomy.md:9-20`; `docs/ai-agent/05-role-permission-matrix.md:19-33`; `docs/ai-agent/06-tool-registry.md:17-45`)

## Decision boundaries and rationale

| Decision | User/business problem | Complexity / risk / operating cost | Measurable outcome (proposed) |
| --- | --- | --- | --- |
| One tool-oriented agent, not multi-agent | Shopping and basic support need conversational routing plus bounded lookups. | Low relative orchestration complexity; still incurs model latency/cost and tool authorization risk. | Correct answer/task completion by P0 intent; tool-call and escalation rates. |
| Replaceable provider adapter | Provider/model is unknown in source and may change. | Adds a small abstraction and compatibility testing; avoids provider lock-in assumptions. No provider is selected here. | Same approved intent/evaluation contract across provider substitution; migration effort. |
| Spring remains business authority | Prevent stale or fabricated price, stock, payment, and order claims. | Requires typed endpoint contracts and revalidation; adds tool-call latency. | Claim correctness against authoritative response; zero unsupported promises in reviewed samples. |
| Retrieval is informational only | Answer approved size/policy questions without turning prose into live eligibility. | Corpus ownership/version work; retrieval may return mismatched or stale content. | Citation/source coverage and policy-conflict escalation rate. |
| No shared cache for caller-specific/privileged live results absent isolation proof | Avoid cross-caller disclosure while identity/cache isolation is unresolved. | Lower cache hit rate; this is precautionary, not evidence of a leak. | Cache bypass coverage and isolation tests before any exception. |
| Human handoff for unresolved/high-impact outcomes | Preserve accountable resolution for unsupported/ambiguous cases. | Queue/SLA/ownership process remains to be agreed; operational staffing cost. | Handoff completion, time-to-first-response (once an owner sets target), reopen rate. |

**Hard authority boundary:** The LLM does not authorize, access the database directly, or become the source of truth for price, stock, payment, or order state. Identity and authorization stay server-derived and enforced at Spring endpoints; tool arguments and model text are untrusted selectors/claims. Current typed-tool checks and generic HITL checks differ: generic ticket submission has a role gate but does not repeat typed target/ownership/state validation. Do not generalize that finding to all tools. (`docs/ai-agent/05-role-permission-matrix.md:7-10,20-28,33`; `docs/ai-agent/06-tool-registry.md:5-9,21-28,35-45`)

## Phase-A boundary and open decisions

Phase A defines a blueprint only. Confirm approved provider/hosting, corpus owner and freshness, tool allowlist, customer/staff scope, handoff owner/SLA, privacy retention, and cache isolation before implementation. Runtime configuration, deployment, and current provider are **Unknown**. (`docs/ai-agent/01-current-state.md:23-24,35,41`; `docs/ai-agent/07-knowledge-base.md:5-20,34-38`)

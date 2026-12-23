# Human Handoff — Phase A Blueprint

> Handoff is partly source-traced and partly proposed. Existing routes do not establish an operating SLA, notification workflow, or production availability.

## Existing routes and boundaries

- **Verified — source:** Storefront policy handling can direct a user to `/contact`; the contact form stores name, email, topic, optional order code, message and NEW status. Staff can list/filter and update status/note through guarded admin endpoints. This is a support record, not proof of a live-agent assignment or response. (`docs/ai-agent/04-intent-taxonomy.md:14`; `docs/ai-agent/03-user-journeys.md:34-38`)
- **Verified — source:** SUPPORT/MANAGER/ADMIN can list HITL tickets; MANAGER/ADMIN can approve/reject. Existing tickets contain requester/reviewer roles, target order/variant, amount, evidence, proposed payload, rationale and timestamps, with audit records. (`docs/ai-agent/02-business-domain.md:34-39`; `docs/ai-agent/03-user-journeys.md:34-38`)
- **Partially implemented — source:** A sidecar helper can post a generic HITL ticket, but no call site was found in `ai-agent/`; its role/shape admission does not prove target authorization or deduplication. It is not treated as a safe generic handoff tool. (`docs/ai-agent/06-tool-registry.md:35-37`; `docs/ai-agent/05-role-permission-matrix.md:27-28`)
- **Unknown:** queue ownership, notifications, customer identity verification beyond route authorization, response SLA, contact-to-HITL linkage, deployed availability, and refund settlement. (`docs/ai-agent/02-business-domain.md:27-32`; `docs/ai-agent/03-user-journeys.md:34-38,46-50`)

## Proposed escalation triggers

Use a handoff when any of the following applies:

- The user requests a human or cannot complete a supported flow.
- The answer needs an unavailable carrier event, refund settlement, return/exchange decision, payment-provider investigation, or other unverified cross-system state.
- Authorization, ownership, identity, target, policy version, or current state is ambiguous or denied.
- A tool, retrieval source, or provider fails; do not turn failure into “no record” or a confident answer.
- The request could cause a payment/refund, fulfillment, inventory, account, or other high-impact change.
- The user disputes a result, reports a safety/privacy concern, or repeats after an unresolved answer.

These are recommendations for Phase A. Current source supports contact/HITL routes and shows unresolved domains, but does not implement these trigger rules as a single policy. (`docs/ai-agent/02-business-domain.md:21-25,32`; `docs/ai-agent/04-intent-taxonomy.md:17,20`; `docs/ai-agent/06-tool-registry.md:43-46`)

## Proposed handoff contract

The agent should produce a minimal, reviewable handoff payload, subject to owner approval:

| Field | Proposed content | Boundary |
| --- | --- | --- |
| Correlation | Conversation/request ID, timestamp, channel and locale | Do not expose internal tokens or prompt text. |
| Customer context | Authenticated caller reference, contact channel only when already provided/approved | Do not infer identity; do not include credentials or unnecessary profile fields. |
| Reason | Structured trigger category and short user-visible summary | Treat user/model text as untrusted; redact sensitive content. |
| Business selector | Order/variant reference only if supplied and authorized | Selector is not proof of ownership; re-check at the receiving service. |
| Evidence | Minimal authorized tool results, source URIs/version when relevant, failure category | No raw payment references, full customer records, or unrestricted transcript. |
| Requested outcome | What the user needs and whether any action is pending | Never represent ticket creation as refund/payment completion. |
| Priority | Proposed `urgent`, `high`, `normal`, or `low` classification based on impact, vulnerability, safety/privacy concern and time sensitivity | Labels are a proposal, not an existing SLA or policy. Owner must approve mapping. |
| Status | `needs_review`, `in_progress`, `waiting_on_customer`, `resolved` | Proposed workflow labels; existing contact/HITL statuses are not assumed identical. |

Do not reuse generic ticket admission as authorization. For future typed handoff or mutation routes, validate target ownership/scope, current state, duplicate status and caller authority at the server boundary. (`docs/ai-agent/05-role-permission-matrix.md:27-28,33`; `docs/ai-agent/06-tool-registry.md:35-45`)

## Priority and SLA proposal

A priority is not an authorization grant. Use owner-approved service targets only after Support/Operations defines them. Until then, the agent should communicate that a request was submitted or provide `/contact`, without promising a response time. Suggested decision inputs are impact (payment/refund, order loss, privacy/security), time sensitivity (delivery or cancellation), vulnerability, and repeated failure. **SLA values are intentionally not invented here.** Existing source establishes no response-time policy. (`docs/ai-agent/03-user-journeys.md:36-38`; `docs/ai-agent/02-business-domain.md:29-32`)

## Feedback loop and measurable outcomes

**Proposed loop:** capture the handoff reason and minimal evidence; let an authorized operator resolve or request information; return a status/result through an approved channel; record whether the response resolved the intent; feed only approved, redacted outcomes into support-quality review and KB curation. Never automatically train on raw transcripts or treat operator text as policy without owner approval.

Measure after an owner defines the workflow: handoff rate by intent, failed-tool-to-handoff rate, time to first human response, time to resolution, reopen/repeat rate, escalation precision, customer-rated resolution, and privacy/security incidents. Current KPI and feedback source paths exist, but their fields and deployment behavior do not establish this handoff measurement contract. (`docs/ai-agent/02-business-domain.md:34-39`; `docs/ai-agent/04-intent-taxonomy.md:14,20`)

## Phase-A boundary

The MVP may offer an approved contact link and explicitly scoped human handoff, but must not claim queue assignment, SLA, refund execution, carrier ETA, or notification delivery without evidence and owner approval. No autonomous human-approval decision or generic ticket write is recommended until action-specific authorization, target revalidation, duplicate prevention and operating ownership are settled.

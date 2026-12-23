# VietWear AI Agent Phase A Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use `superpowers:executing-plans` to implement this documentation plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Produce the 14 evidence-backed Phase A discovery and blueprint documents for the existing VietWear AI Agent without changing application code or accessing production business systems.

**Architecture:** Inspect the existing Java modular monolith and Python AI sidecar read-only, tracing real controllers/services/security rules and knowledge/config paths. Organize the findings into 14 focused Markdown documents linked to one another; distinguish source-verified implementation from unknown deployed behavior, assumptions, and recommendations.

**Tech Stack:** Markdown; Java 17/Spring Boot 3.2.12 source; Python 3.11+/FastAPI AI sidecar; existing MySQL/Flyway, Redis, Qdrant, LiteLLM and Langfuse references. No new dependencies or runtime services.

**Spec:** `docs/superpowers/specs/2026-12-22-vietwear-ai-agent-phase-a-design.md`

## Global Constraints

- Phase A only; evaluation dataset of 300 cases remains Phase D.
- Do not modify application source, tests, schema, infrastructure, CI, prompts, configs, or dependencies.
- Do not access production business APIs, production databases, or live customer data.
- Do not start services, run tests, deploy, push, or open a pull request.
- Do not read `.env` or credential-bearing files or include secret values in documents.
- Do not add roles or infer authorization from model/user-supplied content; report server-side evidence only.
- Keep every finding evidence-backed with repository-relative paths and line ranges and one status label: Verified, Partially implemented, Missing, Assumption, or Recommendation.
- Work only in the isolated worktree and preserve unrelated/pre-existing checkout changes.
- Do not invent business policy, provider choice, production state, cost, or integration behavior; list unresolved questions.

## Review Focus

- Confusing source configuration with deployed production behavior — each current-state/architecture claim must state whether source or runtime is its evidence.
- Treating route-level roles as complete authorization — role matrix must trace representative controllers/services/tool checks and clearly mark uncovered areas.
- Treating a planned tool or knowledge source as already implemented — tool registry and knowledge map must cite actual contracts/files or mark as proposed/unknown.
- Treating absent policy documentation as proof that a feature/policy is missing — record evidence searched and use unknown/partially implemented where appropriate.
- Leaking secrets or customer data through examples/log descriptions — inspect only safe source/config templates and redact values.

---

## File Structure

Create only these 14 deliverables under `docs/ai-agent/`; keep each file focused on its named responsibility. No application files are modified.

- `01-current-state.md` — repo/runtime evidence boundary, stack, AI sidecar, test/deploy topology.
- `02-business-domain.md` — implemented domain entities, workflows and policy evidence.
- `03-user-journeys.md` — guest/customer/staff/admin journeys and verified handoff points.
- `04-intent-taxonomy.md` — P0/P1/P2/P3 intent map with source support and gaps.
- `05-role-permission-matrix.md` — roles, route/tool-level authorization evidence and unknowns.
- `06-tool-registry.md` — existing AI tool contracts and candidate tools, clearly separated.
- `07-knowledge-base.md` — KB/RAG files, ingestion/retrieval behavior, authoritative live-data sources.
- `08-agent-architecture.md` — current components plus proposed target architecture and Mermaid diagram.
- `09-security-and-guardrails.md` — trust boundaries, risks, controls and unresolved security checks.
- `10-human-handoff.md` — existing HITL/ticket capability evidence and proposed escalation contract.
- `11-evaluation-strategy.md` — evaluation methodology, gates and metric definitions; no 300-case dataset.
- `12-cost-estimation.md` — cost model/formulas and scenario assumptions; no fabricated price quotes.
- `13-gap-analysis.md` — prioritized evidence-backed gaps with value, complexity, risk, operating cost, success measure.
- `14-implementation-roadmap.md` — recommended staged A/D/B/C follow-on roadmap and exit criteria.

## Execution Tasks

### Task 1: Inventory current source and evidence boundaries

**Files:**
- Create: `docs/ai-agent/01-current-state.md`
- Create: `docs/ai-agent/02-business-domain.md`
- Create: `docs/ai-agent/03-user-journeys.md`

- [ ] **Step 1: Inventory relevant source paths without opening secrets or running services**

Inspect Java package-by-feature controllers/services/entities/repositories, AI sidecar modules, safe config templates, knowledge-base docs, test names, compose files, and documentation. Record search coverage and unknowns; do not inspect live `.env` contents.

- [ ] **Step 2: Write current-state evidence map**

For every stack/service/test/deployment statement include repository-relative file and line range, status label, and whether evidence describes source configuration versus runtime. Cross-check stale README claims (including migration list) against actual source paths.

- [ ] **Step 3: Map business domains and verified journeys**

Trace product/variant, price/coupon, inventory, cart/checkout, orders, payment, shipping, returns/refunds, identity, and admin/customer-support flows only where source provides evidence. Mark policy and journey gaps unknown rather than inferred.

- [ ] **Step 4: Run documentation evidence check**

Check every factual paragraph in the three files has a cite/status label; verify no secrets, unsupported policy claims, or production assertions appear.

### Task 2: Map intents, permissions, tools, and knowledge

**Files:**
- Create: `docs/ai-agent/04-intent-taxonomy.md`
- Create: `docs/ai-agent/05-role-permission-matrix.md`
- Create: `docs/ai-agent/06-tool-registry.md`
- Create: `docs/ai-agent/07-knowledge-base.md`

**Consumes:** Task 1’s verified domain and journey inventory.

- [ ] **Step 1: Classify user intents by phase and evidence**

Map guest/customer/staff/admin requests to P0–P3 intents from the approved design. For each, record evidence-backed existing path/tool, status, required data, and unresolved policy/API dependency. Do not create evaluation examples here.

- [ ] **Step 2: Trace role and permission enforcement**

Inspect security filter chains, JWT claims/converter, relevant controllers/services, AI caller context and tool-side checks. Tabulate role × action × evidence × enforcement point. Explicitly distinguish role names from effective permissions and flag unverified paths.

- [ ] **Step 3: Inventory existing tool contracts**

For each existing AI tool record name, caller, endpoint/signature, input/output shape, authentication, authorization, side effects, error/timeout behavior, idempotency evidence and source path. Put candidate tools in a separate proposed section, not in the existing registry.

- [ ] **Step 4: Trace knowledge and source-of-truth boundaries**

Inspect KB files, loaders, retrievers, collection/config names and live API clients. Separate RAG-suitable policies/FAQ from authoritative live data (price, stock, order/payment status). Cite the implementation or mark as unknown/proposed.

- [ ] **Step 5: Check data minimization and authorization examples**

Verify the matrix/tool/knowledge docs do not imply access from user-provided role/order identifiers and do not expose customer or credential data. Record only safe examples.

### Task 3: Define architecture, guardrails, and handoff blueprint

**Files:**
- Create: `docs/ai-agent/08-agent-architecture.md`
- Create: `docs/ai-agent/09-security-and-guardrails.md`
- Create: `docs/ai-agent/10-human-handoff.md`

**Consumes:** Tasks 1–2 current-state, permission, tool and KB findings.

- [ ] **Step 1: Draw current and proposed component diagrams**

Use Mermaid to show actual source-backed components separately from proposed components. Include channel/API boundary, Spring app, sidecar, retrieval, live business tools, auth/authorization, cache, observability and human handoff only where evidenced or clearly labeled proposed.

- [ ] **Step 2: Write target architecture and decision boundaries**

State one-agent/tool-oriented MVP as the recommendation; provider routing remains replaceable. Specify that LLM does not authorize, access DB directly, or become source of truth for price/stock/payment/order state. Tie each recommendation to a user/business problem, complexity, risk, operating cost, and measurable outcome.

- [ ] **Step 3: Document threats and guardrails**

Cover prompt injection, cross-account access, tool abuse/replay, duplicate writes, payment/refund, sensitive logging/memory, rate/cost limits, tool failures, auditability, kill switch and human approval. Distinguish verified controls from recommendations and unresolved checks.

- [ ] **Step 4: Document human handoff**

Trace existing HITL/ticket routes and UI/services if present. Specify proposed escalation triggers, payload/context, priority/SLA and feedback loop without claiming implementation absent evidence.

- [ ] **Step 5: Verify diagram and contracts match evidence**

Check every “existing” diagram node and contract has source evidence; proposed elements are visually/textually labeled. Ensure no policy is invented.

### Task 4: Set evaluation strategy, cost model, gaps, and roadmap

**Files:**
- Create: `docs/ai-agent/11-evaluation-strategy.md`
- Create: `docs/ai-agent/12-cost-estimation.md`
- Create: `docs/ai-agent/13-gap-analysis.md`
- Create: `docs/ai-agent/14-implementation-roadmap.md`

**Consumes:** Tasks 1–3 evidence and recommendations.

- [ ] **Step 1: Define evaluation layers and release gates**

Define offline intent/answer/tool/policy/security tests, integration tests with isolated fixtures, staging canary, and monitoring. Preserve user-proposed KPI targets as targets to validate, not current performance. State dataset of 300 cases belongs to Phase D and is not created now.

- [ ] **Step 2: Define cost equations and scenario inputs**

Provide 1k/10k/100k monthly conversation scenario worksheet using explicit variables for tokens, model mix, embeddings, retrieval, telemetry and infrastructure. Do not insert unsupported current vendor price values; link to vendor pricing pages only if available from already authorized sources, otherwise list as an input to refresh.

- [ ] **Step 3: Prioritize evidence-backed gaps**

Each gap includes evidence/status, customer problem/business value, complexity, security risk, operational cost, owner dependency and success criterion. Do not call an uninspected feature missing.

- [ ] **Step 4: Write staged roadmap and gates**

Preserve A → D → B → C sequencing; define prerequisites, deliverables, measurable exit criteria and human approval points. Proactive/P2/P3 work must remain out of MVP until P0 evaluation gates pass.

- [ ] **Step 5: Check metrics and cost claims**

Confirm all numbers are either user-provided target values or variables with formulas; label assumptions. Verify evaluation does not claim measured runtime quality/latency without actual authorized runs.

### Task 5: Cross-document review and completion verification

**Files:**
- Review: all 14 files under `docs/ai-agent/`

- [ ] **Step 1: Check coverage and links**

Verify all 14 requested filenames exist, internal links resolve, terms and status labels are consistent, and every design requirement maps to at least one document.

- [ ] **Step 2: Check claims against cited source**

Re-open every cited source range that anchors a high-impact claim. Remove or downgrade stale, ambiguous, or unsupported claims. Ensure `Verified` refers only to inspected source behavior, never presumed deployed behavior.

- [ ] **Step 3: Check prohibited scope**

Verify git diff contains only the design/plan documents and `docs/ai-agent/` deliverables; no application code, secrets, customer data, test run artifacts, or runtime changes.

- [ ] **Step 4: Report results accurately**

State what was inspected, what remains unknown, and that tests/runtime were not run. Do not claim deploy readiness or production behavior.

## Self-Review

- **Spec coverage:** Tasks 1–5 cover the 14 deliverables, source evidence labels, role/tool/knowledge maps, diagrams, security and handoff, evaluation strategy, cost model, gap analysis and A/D/B/C roadmap. Phase D cases are explicitly deferred.
- **Step scan:** Each step is a discrete inspection, authoring, or validation action with an observable document result; this plan is intentionally documentation-focused, so no code TDD cycle applies.
- **Type/interface consistency:** Documents use the exact names and status labels in the approved design. Task dependencies flow 1 → 2 → 3 → 4 → 5.
- **Review focus:** Each of the five failure modes is assigned to an explicit evidence/security/cross-document check.
- **Proportion:** The plan describes a bounded documentation effort without designing unverified implementation details or prescribing new infrastructure.

# VietWear AI Agent — Phase A Discovery & Blueprint Design

**Date:** 2026-12-22
**Status:** Approved by user
**Scope:** Phase A only; discovery and documentation, no product implementation.

## Intent

Create an evidence-backed current-state and architecture blueprint for a VietWear AI Agent that can eventually support customer shopping/support and internal operations. The purpose of this phase is to understand the existing implementation, business domains, authorization boundaries, knowledge sources, risks, and gaps before building more capabilities. The repository is the source of truth for implemented behavior; product policy must not be invented where evidence is absent.

## What is known from the initial read-only inspection

- The repository is a Java 17 / Spring Boot 3.2.12 modular monolith using JSP/JSTL, Spring Security, JPA, MySQL and Flyway (`pom.xml`; `README.md`).
- An AI sidecar exists under `ai-agent/`: Python 3.11+, FastAPI, Redis, Qdrant, LiteLLM, Langfuse and pytest (`ai-agent/pyproject.toml`).
- The sidecar exposes chat, streaming chat, health, metrics, feedback, cache invalidation and LLM-test routes (`ai-agent/app/main.py`). Chat requests validate an internal service token and caller JWT; admin channel currently allows `ROLE_ADMIN`, `ROLE_MANAGER`, and `ROLE_SUPPORT` (`main.py`).
- Spring Security has separate internal-AI, JWT API and web filter chains. Several admin paths are explicitly role-gated, while `/admin/**` defaults to ADMIN (`SecurityConfig.java`). These are route-level facts, not a complete business-role map.
- Local Compose includes the application, AI sidecar, MySQL, Redis and Qdrant (`docker-compose.local.yml`).
- README describes VNPay, storefront/order flow and monitoring, but its migration summary is stale relative to newer migrations. Claims in documentation will be checked against source before being treated as facts.
- The original checkout contains pre-existing changes. Work is isolated in a native worktree; no original checkout changes should be included or overwritten.

## Goals

1. Produce the 14 requested Phase A documents under `docs/ai-agent/`:
   - `01-current-state.md`
   - `02-business-domain.md`
   - `03-user-journeys.md`
   - `04-intent-taxonomy.md`
   - `05-role-permission-matrix.md`
   - `06-tool-registry.md`
   - `07-knowledge-base.md`
   - `08-agent-architecture.md`
   - `09-security-and-guardrails.md`
   - `10-human-handoff.md`
   - `11-evaluation-strategy.md`
   - `12-cost-estimation.md`
   - `13-gap-analysis.md`
   - `14-implementation-roadmap.md`
2. Cite repository paths and relevant line ranges for findings. Mark statements as **Verified**, **Partially implemented**, **Missing**, **Assumption**, or **Recommendation** as appropriate.
3. Map the existing product, inventory, pricing, coupon, order, payment, shipping, return, identity, AI and operations areas without treating absent documentation as absent functionality.
4. Describe an architecture and implementation roadmap that reuse existing components and keep model-provider choice replaceable, while challenging unnecessary complexity.
5. Identify knowledge gaps and questions that materially affect the plan; do not fabricate policy, live integration status, model behavior, cost, or production state.
6. State evaluation methodology and desired acceptance measures, but defer authoring the 300-case evaluation dataset to Phase D.

## Non-goals and anti-goals

- No application source, tests, schema, infrastructure, CI, prompts, configs, or dependencies will be changed.
- No production business API, production database, or live customer data will be accessed.
- No local app or service will be started, and no test suite or external integration will be invoked as part of this documentation-only phase.
- No deployment, push, pull request, or changes to the user's original checkout.
- No implementation of customer MVP, staff tools, multi-agent framework, provider migration, fine-tuning, or 300 evaluation cases.
- No credentials or secret values in documents. Existing defaults/examples are only recorded as security review observations, not asserted to be active in production.
- No new role is assumed or added. Authorization must be derived from current server-side behavior and verified per tool/API.

## Approaches considered

1. **Phase A discovery/blueprint first (selected).** Inspect the existing repo and authorized public UI, then create evidence-backed documents; only after review proceed to the separately scoped evaluation dataset and MVP. This follows the agreed A → D → B → C sequence, minimizes assumptions, and protects the live system.
2. **Blueprint plus 300 evaluation cases now.** Produces a larger immediate artifact but risks encoding guessed contracts and policies before current-state discovery. Deferred to Phase D.
3. **Start implementing the customer MVP immediately.** Rejected because existing AI functionality and permissions need a grounded review first, and the user explicitly requested Phase A only.

## Constraints and safety boundaries

- The initial repository state showed pre-existing modifications/untracked files. Work only in the isolated worktree and do not import, reset, or overwrite original working-tree changes.
- Public website inspection is allowed, but production API/database access, write operations, deployments and pushes are not authorized.
- Source inspection must avoid opening live `.env` or other credential-bearing files. Record configuration key names or safe example behavior without secret values.
- Static analysis is evidence for source behavior, not proof of deployed behavior. Runtime/test status remains unknown unless separately authorized and verified.
- Use existing technologies and contracts first; recommendations should identify customer/business value, complexity, risk, operating cost and measurable outcome.

## Builder decisions left open

The author may choose the document organization and diagrams, as long as all 14 deliverables and evidence/status labels are present. Where a business policy or deployed integration cannot be established from authorized sources, document it as unknown and list the owner question rather than guessing. Phase A ends with findings and a review gate; later phases require separate approval.

## Approval gate

This design is not approved for Phase A documentation implementation until the user approves this written design. After approval, invoke `superpowers:writing-plans` and prepare the execution plan before creating the Phase A deliverables.

# Roadmap & Status

> **Last Updated**: 2026-07-08

> **▶ CURRENT FOCUS: launch a BRAND-NEW SDO** zero→demo via `guides/MASTER-SETUP.md`. See the live
> tracker **`docs/workstreams/fresh-sdo-launch.md`** (and the index `docs/workstreams/README.md`).
> The per-section "Immediate Next Steps" below (Phase 2's "connect a CRM SDO / fill SF_* creds")
> is **historical** — it predates the Q-Brix Demo Boost approach and is **no longer the plan**. The
> approach evolved to: Q-Brix provisions the base org, and we follow the durable guides to finish
> Data Cloud + Marketing Cloud on top. Treat this roadmap as background, not as the active task list.

---

## Approach evolution (why the sections below read as historical)

The original plan (Phases 1–3 below) assumed we'd wire up a CRM SDO by hand and build skills against
it. We since adopted **Q-Brix Demo Boost** (a Q-Brix'd SDO pre-provisions most of the base org) plus
a **durability reorg** of all docs into org-agnostic `guides/**` + per-org `org-state/<alias>.md`.
The forward path is now the ordered spine in `guides/MASTER-SETUP.md`, tracked in
`docs/workstreams/`. The API-capability record below (Phase 1) is still accurate history.

---

## Phase 1: API Capability Validation — COMPLETE

Every Marketing Cloud API capability needed for demo generation has been tested and documented:

| Capability | Status | Guide |
|-----------|--------|-------|
| Journey Builder (CRUD + Publish) | Done | `reference/mc-journey-api.md` |
| Content Builder Emails | Done | `reference/mc-email-and-content-api.md` |
| Content Blocks (reusable) | Done | Same as above |
| Image Upload | Done | Same as above |
| Data Extensions (CRUD + rows) | Done | Same as above |
| Transactional Sends | Done | Same as above |
| Event-Driven Journey Entry | Done | Same as above |
| Automations | Done | Same as above |
| Subscribers/Tracking | Done | Same as above |
| Data Cloud Segments | Done | `guides/data-cloud/data-cloud.md` |
| DC → MC Activation | Done | `guides/data-cloud/data-cloud-to-marketing-cloud.md` |
| Identity Resolution | Done | `guides/data-cloud/identity-resolution.md` |
| Calculated Insights | Done | `guides/data-cloud/calculated-insights.md` |

### What Was Created in the SDO (Phase 1 artifacts)

- 4 demo journeys (various industries/complexity levels)
- 5 Content Builder emails (sendable + display)
- 3 content blocks (header, footer, CTA)
- 2 data extensions with sample data
- 2 automations
- 1 active transactional send definition
- 1 custom folder ("Claude Demo Assets")
- Image upload tested
- 6 Data Cloud segments (active, published)
- MC activation target + activations (working end-to-end)

---

## Phase 2: End-to-End Demo Generation — IN PROGRESS

### Immediate Next Steps

1. **Connect Salesforce CRM SDO** — Fill in `SF_*` credentials in `.env`, test Sales Cloud API access
2. **Build first end-to-end skill** — Take a use case description → generate journey + emails + data automatically
3. **Industry templates** — Pre-built configurations for common verticals (FinServ, Healthcare, Retail, Tech)
4. **Click path generation** — Automated demo scripts showing what to click in the UI

---

## Phase 3: Polish & Scale — PLANNED

- Natural language → complete demo environment in < 2 minutes
- Multiple SDO support (different customers get different orgs)
- Slide generation from created demo content
- Demo reset/cleanup automation
- Integration with SE calendar (auto-prep before meetings)
- Multi-industry template library

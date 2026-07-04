# Workstream: Q-Brix Org Audit & Baseline

| Field | Value |
|---|---|
| Guide | (this workstream defines the process) |
| Current Step | Phase 4 — Deep Audit: Data Cloud, MCA, and MC Connect |
| Status | In Progress |
| Last Updated | 2026-07-04 |

---

## Context

We've been manually configuring MC Advanced + Data Cloud via CLI (documented in `mca-setup` workstream). Discovered that Q-Brix has **Demo Boost** tools for fresh SDOs plus a **Marketing Cloud Advanced** package that automates much of this setup. Applied Q-Brix to a new org — now we need to audit what it provisioned before we can build on top of it.

**Big picture:** If Q-Brix reliably handles the plumbing, our autopilot system only needs to handle last-mile customization (industry data, personalized journeys, demo content). This audit determines where Q-Brix's work ends and ours begins.

---

## Steps

### Phase 1: Connect ✅

- [x] Get CLI access to the new Q-Brix'd org
- [x] Verify `sf org list` sees the org
- [x] Set org alias (`qbrix_sdo`) and confirm `sf org display`
- [ ] Update `config/.env` with new MC credentials (need new MC API keys)
- [ ] Test MCP adaptor connection against new org

### Phase 2: Audit ✅

#### Data Cloud
- [x] Data streams — 75 streams, all CRM connector, INGEST mode
- [x] Data model objects (DMOs) — 0 via API (may need UI publish)
- [x] Identity resolution — NOT configured (404)
- [x] Calculated insights — 1 active (E360PushActiveUserCountV2)
- [x] Segments — NONE (0)
- [x] Data spaces — 1 ("default", active)

#### Marketing Cloud
- [x] Installed packages — MC Connector (et4ae5 v260), Pardot (pi v5.9), CDPAdvertising
- [x] Permissions — MC Admin, MC Connector Admin, MC Connector all assigned
- [ ] Business units — needs MC API access to verify
- [ ] Data extensions — needs MC API access
- [ ] Journeys / Content — needs MC API access

#### MC Connect (DC ↔ MC)
- [x] Connection established? — NO
- [x] Activation targets configured? — NO (empty)
- [x] Existing activations? — NO

#### CRM / Core
- [x] Demo data — 91 Accounts, 144 Contacts, 377 Leads, 685 Opps, 180 Cases, 52 Campaigns
- [x] Custom objects — 50+ (SDO_, B2B, AI Agent, Workforce, Commerce, etc.)
- [x] Flows / automations — 50+ active (Field Service, Commerce Checkout, AI Agents, OMS)
- [x] Permission sets — 130+ pre-assigned
- [x] Installed packages — 68 total

### Phase 3: Baseline Document ✅

- [x] Write `setup-guides/qbrix-baseline.md` with full inventory
- [x] Note versions / timestamps of what was installed
- [x] Flag anything that looks misconfigured or incomplete

### Phase 4: Deep Audit & MC Connect ← CURRENT

Goal: Determine exactly what Q-Brix set up in Data Cloud and MCA, what's operational vs. placeholder, and establish the SDO↔MCE connection.

#### Data Cloud — assess operational state
- [ ] Check data streams: are they actually syncing or just configured?
- [ ] Check DMOs: do they exist? Are they published? Can we query them?
- [ ] Identity Resolution: confirm not configured (initial audit said 404)
- [ ] Calculated Insights: verify the one CI is running, assess what else is needed
- [ ] Data Spaces: confirm "default" is the one to use

#### MCA (Marketing Cloud Advanced) — assess operational state
- [ ] What MCA features are active in the org? (Scoring, Engagement History, etc.)
- [ ] Are the MCA permission sets working (the ones that blocked us on the old org)?
- [ ] Scoring Setup: can we access it now? Does Q-Brix configure scoring models?

#### MC Connect (SDO ↔ MCE) — establish connection
- [ ] Confirm no connection exists (initial audit: NO)
- [ ] Follow `setup-guides/data-cloud-to-marketing-cloud.md` Step 1 (UI — OAuth handshake)
- [ ] Create activation target (Step 2 — programmatic)
- [ ] Verify connection is live and BU mapped to data space

#### MCE Content Audit (via mce-mcp)
- [ ] List all data extensions — what did Q-Brix create?
- [ ] List all journeys — any pre-built?
- [ ] List all automations — any pre-built?
- [ ] List content assets / emails — any pre-built?

### Phase 5: Game Plan

- [ ] Rewrite automation strategy as "Q-Brix does 1–N, autopilot does N+1 onward"
- [ ] Update `docs/roadmap.md` with revised approach
- [ ] Identify which setup-guides are now obsolete vs. still needed
- [ ] Define the "fresh SDO → demo-ready" pipeline

---

## Progress

- [x] Phase 1 — Connect (CLI authenticated, org verified)
- [x] Phase 2 — Audit (all areas inventoried)
- [x] Phase 3 — Baseline document written (`setup-guides/qbrix-baseline.md`)
- [ ] Phase 4 — Gap analysis (included in baseline doc, needs game plan)
- [ ] Phase 5 — Game plan (rewrite automation strategy)

---

## Notes

### 2026-07-04 — Phase 4 Scoped
- MCE MCP now connected (90+ tools) — can audit MC content directly
- Confirmed via CLI: 0 activation targets, 0 segments, IR returns 404
- Phase 4 rewritten as a deep audit with 4 sub-areas: Data Cloud, MCA, MC Connect, MCE Content
- MC Connect (SDO↔MCE) is the critical path — must be established before activations work
- Will use `mce-mcp` to audit what exists in MCE (DEs, journeys, automations)
- Next session: execute the full Phase 4 audit

### 2026-07-03 — Audit Complete
**Key Finding:** Q-Brix does BREADTH (packages, permissions, data streams, demo data) but NOT DEPTH (IR, segments, MC Connect, activations, content).

What Q-Brix handled:
- 68 packages installed
- 130+ permission sets assigned (including all the ones that blocked us manually!)
- 75 data streams created from CRM objects
- Demo data loaded across all core objects
- AI Agents v2.3 installed with full permissions
- Field Service fully configured with 15+ flows

What's still on us:
1. Identity Resolution (create + publish rulesets)
2. MC Connect (establish DC → MC data flow)
3. Activation Targets (create and configure)
4. Segments (create audience segments)
5. Marketing content (journeys, emails, DEs)
6. Industry customization (generic data → industry-specific)
7. Scoring models
8. Additional Calculated Insights

**Answer to key question:** Q-Brix DID handle the permission set issues that blocked us at Step 8 on the old org. It did NOT handle the MC Connect / activation setup.

### 2026-07-02
- Workstream created
- Q-Brix applied to new org (believed successful — needs verification)
- Previous manual approach documented in `mca-setup` workstream (paused at Step 8)
- Key question: Does Q-Brix handle the things that blocked us manually (scoring setup, permission sets, MC Connect)?

# Workstream: Q-Brix Org Audit & Baseline

| Field | Value |
|---|---|
| Guide | (this workstream defines the process) |
| Current Step | DC Optimization Phases 1-4 ✅ COMPLETE. **NEXT: Phase 5 — MC activation target** (see `docs/post-data-cloud-deployment-optimizations.md`) |
| Status | In Progress — paused 2026-07-05 EOD |
| Last Updated | 2026-07-05 |

> **⏸️ RESUME HERE (next session):** Data Cloud is populated, identity-resolved, and segment-ready (2 live segments). The remaining work is the DC→MC connection.
> **Phase 5 — Create the Marketing Cloud activation target.** This is the one phase with a genuine user-handoff risk: it needs the DC↔MCE OAuth handshake, and CLAUDE.md still lists **MC Business Unit = TBD** and `config/.env` may need current MC API creds. Attempt via browser (UI-gated by design per `setup-guides/data-cloud-to-marketing-cloud.md`); escalate to the user only if the OAuth wall needs user-held credentials. Then Phase 6 = final readiness verification.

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

#### Data Cloud — assess operational state ✅ (2026-07-05, live audit → `docs/data-cloud-post-qbrix-audit.md`)
- [x] Check data streams: are they actually syncing or just configured? → 49/75 synced (~3,111 recs), **26 NEVER run incl. all core CRM (Account/Contact/Lead/Opp/Case)**
- [x] Check DMOs: do they exist? Are they published? Can we query them? → 50 DMOs exist & queryable; Campaign=52, CampaignMember=908 flow through; **all profile DMOs (Individual/Account/Lead) = 0** because streams never ran
- [x] Identity Resolution: → **CHANGED from 404**: ruleset `IND1` now scaffolded but `NEW` status, **empty match rules**, 0 unified profiles — placeholder, not operational
- [x] Calculated Insights: → 1 CI (E360PushActiveUserCount) running SUCCESS but computes against empty source DMO
- [x] Data Spaces: → confirmed `default` is the one (only one, Active)
- [x] **NEW**: DLO→DMO mappings are ACTIVE (Contact→Individual, Account→Account, Campaign→Campaign) — scaffold complete, just no data run through it
- [x] **Root cause**: single highest-leverage fix = run the 26 CRM streams via UI (SFDC connector can't be triggered programmatically)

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

### 2026-07-05 — Data Cloud Optimization: Phase 1 & Phase 2 Complete
- **Phase 1 (run 26 dormant CRM streams):** DONE via browser automation. All 75 streams now `SUCCESS`, 0 remain NONE. Profile DMOs populated — Individual 521, Account 91, Lead 377, ContactPointEmail 521, Phone 612, Address 612. Frontdoor auth trick (`sf org open --url-only`) documented in `setup-guides/data-cloud.md` Step 3.
- **Phase 2 (verify contact-point mappings):** DONE — no repair needed. Audit's "225 DLO / 0 DMO / no mapping" alarm was a false positive: it checked the wrong source. ContactPointEmail DMO is fed by Contact_Home + Lead_Home DLOs (both ACTIVE mappings), not ContactPointEmail_Home. 521 = 144 Contacts + 377 Leads. Match keys fully populated (521 emails, 612 phones).
- **Phase 3 (Identity Resolution):** DONE via REST. PATCHed ruleset IND1 with Exact Email + Exact Phone match rules → auto-published (`NEW → PUBLISHED`), job `SUCCESS`. **521 source Individuals → 501 unified profiles (20 dups consolidated).** Unified contact-point DMOs also populated (Email 501, Phone 521, Address 520).
- **Correction to earlier carry-forward:** phone match MUST use `ssot__FormattedE164PhoneNumber__c` — the platform rejects `exactnormalized` on `ssot__TelephoneNumber__c` regardless of data volume. Also: `sf api request rest` needs `--body "@file"`, not `--file`.
- Detail in `docs/post-data-cloud-deployment-optimizations.md`; setup-guides/data-cloud.md Step 5 pitfalls updated.
- **Phase 4 (proof segment):** DONE via CLI. Created + published `High_Value_Accounts` (Accounts revenue > $10M) = **40 members** (of 91) → instance proven segment-ready. Root-cause discovery: `Need api name of DMO` error is caused by SQL table aliases — must use fully-qualified `DMO.column` names. Found the working payload shape in the plugin's own test fixtures. Guide Step 6 template + pitfalls fixed.
- **Remaining:** Phase 5 (MC activation target — the one real user-handoff risk), Phase 6 (final readiness verification).

### 2026-07-05 — Data Cloud Deep Audit Complete
- Ran live operational audit (not just metadata) → **`docs/data-cloud-post-qbrix-audit.md`**
- **Headline:** Q-Brix builds the *full* Data Cloud pipeline INCLUDING the depth scaffold (DLO→DMO mappings + IR ruleset shell), but **never runs core CRM data through it**. It's a fully-built car with an empty tank.
- **Data flowing?** Partially — 49/75 streams synced but they're config/metadata (flows, campaign structure, content). 0 customer profiles.
- **26 streams never run** — including Account, Contact, Lead, Opportunity, Case, EmailMessage. This is the #1 blocker; must be triggered via UI (SFDC connector can't run programmatically).
- **IR:** New since 07-03. Ruleset `IND1` exists but `NEW` + empty match rules → 0 unified profiles. Not operational.
- **Mappings ARE active** — so once streams run, data lands in the standard model with no extra mapping work (except verify ContactPointEmail DLO→DMO: 225 DLO rows but DMO=0).
- Blocker order to demo-ready DC: (1) run CRM streams, (2) verify ContactPoint mappings, (3) add IR match rules + publish, (4) segments, (5) MC activation target.
- Still remaining in Phase 4: MCA operational check, MC Connect setup, MCE content audit (via mce-mcp).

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

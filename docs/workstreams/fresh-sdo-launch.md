# Workstream: Fresh SDO Launch (zero → full demo stack)

| Field | Value |
|---|---|
| Guide (spine) | `guides/MASTER-SETUP.md` (Phase 0→4), entered via `guides/00-prerequisites/new-sdo-onboarding.md` |
| Current Step | **DC ingestion DONE → next: install MCE+ & get its data streams in** (then MCA app, then model once — see 2026-07-11 decision note) |
| Status | **▶ IN PROGRESS** (as of 2026-07-11) |
| Last Updated | 2026-07-11 |

> **▶ THIS IS WHAT WE'RE WORKING ON NEXT.** Stand up a **brand-new SDO** from zero to a working
> Data Cloud + Marketing Cloud demo stack, following `guides/MASTER-SETUP.md` **in order**. This run
> is *also the validation run* for that master order — it has never been proven end-to-end on a
> clean org (MASTER-SETUP is still marked STUB). We are **not** continuing `qbrix_sdo` build work;
> that org's remaining items are its own state (see `org-state/qbrix_sdo.md`), not this workstream.

---

## Why a fresh SDO (context for whoever picks this up)

`qbrix_sdo` was built **partly out of order** — MCE+ identity/graph objects were created before MCA
was verified, which produced the identity-fragmentation issue documented in `org-state/qbrix_sdo.md`.
Colleagues confirmed (2026-07-07) the correct order is **Data Cloud → MCA (to completion) → MCE+
integrated into MCA's canonical IR + Data Graph**. `guides/MASTER-SETUP.md` now encodes that order.
The point of this workstream is to prove that order on a clean org — which, done right, avoids the
fragmentation by construction.

The full documentation "durability reorg" (guides/reference/org-state/archive zones) is complete and
committed on branch `docs-durability-reorg`, and the docs passed a fresh-SDO readiness audit
(GO-with-caveats; the caveat is exactly this: first fresh run = validation run). So the guides are
ready to be followed.

---

## Inputs needed from the human before Step 1

This workstream is blocked until the human provides:

1. **New org alias + admin login** for the fresh SDO.
2. **MC tenant decision:** does the new SDO bring its **own** Marketing Cloud tenant, or **reuse** the
   existing MedVet BU? → gates onboarding Step 3 and the MC block of `config/.env`.
3. (If new MC tenant) MC admin credentials for the one-time OAuth + MFA.

Do **not** guess these. Ask, then proceed.

---

## Steps (thin — each links to the owning guide; do not duplicate procedure here)

- [x] **Phase 0 — Prerequisites** → `guides/00-prerequisites/new-sdo-onboarding.md`
  - Authenticate the new org (`sf org login web`), repoint `salesforce-dx` MCP (`.mcp.json --orgs`),
    `mce-mcp` only if new tenant, seed + update `config/.env`, set the CLI default, change the one
    "Current org" alias line in `CLAUDE.md`, and **create `org-state/<new-alias>.md` from
    `org-state/_TEMPLATE.md`** (IDs go there, never into `CLAUDE.md`).
  - **Gate:** `sf org display -o <new-alias>` works; `org-state/<new-alias>.md` exists.
  - **DONE (2026-07-10):** org `phil_new_claude_org_v1` authenticated; env repointed (CLI default,
    `.mcp.json`, `CLAUDE.md`, `config/.env`); `org-state/phil_new_claude_org_v1.md` created. `mce-mcp`
    skipped (reuses existing MedVet BU). Remaining: Claude Code restart to rebind the `salesforce-dx`
    MCP tools, then `/mcp` connected check.
- [ ] **Phase 1 — Data Cloud** → `guides/data-cloud/data-cloud.md` (+ identity-resolution, calculated-insights)
  - **Gate:** streams run (0 dormant), profile DMOs `count > 0`, an Individual IR ruleset `PUBLISHED`
    with unified profiles `> 0`. Record concrete values in `org-state/<new-alias>.md`.
- [ ] **Phase 2 — MCA (canonical identity)** → `guides/marketing-cloud/mca-setup.md`
  - On a Q-Brix'd SDO this is largely a verification checklist; on a bare org, execute every step.
  - **Gate:** MC enabled on a data space; MCA perm sets assigned; the **canonical** Individual + Account
    IR rulesets `PUBLISHED`; the **canonical** Data Graph `Built`/`ready`. These are what MCE+ extends.
- [ ] **Phase 3 — MCE+ (integrate INTO MCA)** → `guides/marketing-cloud/mce-plus-setup.md`
  - Add the MC-subscriber-key match rule to MCA's canonical ruleset and MC relateds to MCA's canonical
    Data Graph — **do not** create parallel objects (that's the fragmentation anti-pattern).
  - **Gate:** SSOT connection with `connectorType: SalesforceMarketingCloud`; activation BU
    (`sfmc_<MID>`); data-space mapping set.
- [ ] **Phase 4 — DC → MC activation** → `guides/data-cloud/data-cloud-to-marketing-cloud.md`
  - **Gate:** activation target on the `7M4` config; a test segment activates; rows land in the MC DE.
- [ ] **Post-run:** update `guides/MASTER-SETUP.md` — remove the STUB banner and record that the order
  is now proven; note any step that needed reordering. Update this workstream to `Complete`.

---

## Known human-in-the-loop gates on any fresh SDO (so we don't loop against the Hard-Stop rule)

- SF org browser login + authorize the CLI connected app (Phase 0).
- MC OAuth + MFA — only if the new SDO has its own MC tenant (Phase 3).
- MCA license/entitlement request via the Slack workflow (MCA Step 1 — human submits the form).
- The **Install** click for Marketing Performance (MCA Step 8 / MCE+ Step 5) — billing-impacting;
  agent verifies state, human confirms the click. Do NOT re-click on an already-installed org.

---

## Notes

### 2026-07-08 — Workstream created
- Created after the durability reorg + fresh-SDO readiness audit. Decision (prior session): the next
  session onboards a brand-new org rather than continuing `qbrix_sdo`.
- Blocked on the three human inputs above. Nothing to execute until the org exists.

### 2026-07-10 — Phase 0 complete
- Inputs answered: alias `phil_new_claude_org_v1`; reuse existing MedVet BU (no new MC tenant, so the
  `mce-mcp` repoint and the MC block of `config/.env` were skipped).
- Onboarding done per `guides/00-prerequisites/new-sdo-onboarding.md`. Env fully repointed to the new
  org. `salesforce-dx` MCP tools rebind on the next Claude Code restart. Now starting Phase 1.

### 2026-07-10/11 — Q-Brix DC failure, re-run, and verified baseline audit
- **What happened:** the original Q-Brix registered the DC brix (`QBrix_6_SDO_DataCloud_PostSpin`)
  and granted DC licenses/perm sets, but the **CDP tenant enablement never completed** — DC was
  dead-on-arrival (0 streams, `DataSpace` type missing). Root cause (per programmatic-Q-Brix
  research): DC PostSpin enablement is an **async, opt-in-per-org** step by design (templates can't
  ship with DC enabled; capacity control) — the first run didn't actually kick it off. The operator
  re-ran the DataCloud brix on 2026-07-10 and it took.
- **Verified baseline (2026-07-11, adversarial 5-dimension audit — see `org-state/`):**
  - **Data Cloud ✅ provisioned:** tenant live (`DataSpace` "default"), **75 streams ACTIVE** (49
    SUCCESS, 32 with data), 20 DLOs with data. Modeling layer NOT built: 50 DMOs empty, IR ruleset
    `IND1` status=NEW (never run, no match rules, 0 unified profiles), 0 segments, 1 CI running.
  - **MCA ⚠️ still not provisioned as an app:** `MarketingCampaign`/`MarketingEmail`/
    `ScheduledCommunication` types missing; zero Unified-Marketing perm-set assignments; no Data
    Graph. MC engagement IngestAPI streams (Email/SMS/WhatsApp/RCS/Consent) DO exist (empty) — the
    streams are ready to wire in, but the MCA app must still be built from scratch (Phase 2).
- **Lesson for the master order:** the in-org Demo Boost runtime objects
  (`XDO_Tool_Tracking_Event__c`, `NXDO__Data_Tool_Status__c`) do NOT capture the async DC PostSpin
  run — the reliable "did DC enable?" gate is `DataSpace` type-existence + `sf data360 data-stream
  list`, not the tracking log.
- **Programmatic Q-Brix (durable, worth a guide):** brix are CumulusCI — `cci flow run deploy_qbrix
  --org <alias>` from a cloned brix repo (`github.com/sfdc-qbranch-emu/QBrix-*`); `qx org create`
  wraps create+deploy; Demo Boost is itself a brix (`Qbrix-6-SDO-DemoBoost`) with a UI/Robot layer,
  no headless in-org API. DC PostSpin repo: `QBrix-6-SDO-DataCloud-PostSpin`.
- **Next:** Phase 1 modeling layer — populate DMOs, add match rules + PUBLISH the `IND1` ruleset to
  produce unified profiles, then hit the Phase 1 gate. Then Phase 2 (MCA from scratch).

### 2026-07-11 — Sequencing decision: streams-first, model-once (human, confirmed)
- **Goal restated by the human:** integrate Data Cloud, MCA, *and* MCE+ data streams into one IDR and
  build a **single unified Data Graph across all three** — not three parallel identity/graph stacks
  (that parallel-object pattern is what fragmented `qbrix_sdo`).
- **Chosen order:** **(1) install MCE+ and get its data streams in → (2) enable the MCA app → (3)
  model once (unified IDR + one Data Graph across all three).** Rationale: streams merely *existing*
  is low-risk (they just need to be present to wire into the model later); doing the modeling **once**,
  after all three sources' streams are in, avoids re-doing it if MCE+ adds streams afterward.
- **Hard constraint that fixes step (2)'s position:** the unified IDR + Data Graph must be built **on
  MCA's *canonical* IR + Data Graph objects**, and those **do not exist yet** — the MCA *app* is not
  enabled (no `MarketingCampaign` type, zero Unified-Marketing perm-set assignments, no Data Graph;
  see org-state). So **MCA-app enablement must precede the modeling step** even though MCE+ streams
  come in first. MCE+ then integrates INTO MCA's canonical objects (Phase 3 rule), never parallel to
  them.
- **Net effect on the phase order:** MCE+ stream *ingestion* is pulled ahead of the DC *modeling*
  layer. Phase order becomes: DC ingestion (done) → **MCE+ streams in** → **MCA app** → unified
  modeling (DC DMOs+IR, MCE+ integrated into MCA's canonical IR/graph) → Phase 4 activation. The DC
  modeling layer (DMOs, `IND1` publish) is deferred into that single unified modeling pass rather than
  run standalone now.
- **Immediate next action:** start MCE+ install per `guides/marketing-cloud/mce-plus-setup.md`;
  confirm its data streams land (exist + ACTIVE, empty is fine) via the stream-existence check in
  `guides/00-prerequisites/qbrix-verify-provisioning.md`.

# Workstream: MC Engagement+ Setup

| Field | Value |
|---|---|
| Guide (durable, org-agnostic) | `guides/marketing-cloud/mce-plus-setup.md` *(relocated + genericized from `setup-guides/marketing-cloud-engagement-plus.md` in the durability reorg)* |
| Live org state | `org-state/qbrix_sdo.md` (IDs/counts/open issues — this log's concrete values now live there) |
| Source guide | Winter '26 MCE+ Setup Guide (Slack `F09BLQQ71FB`) |
| Current Step | **ALL required Steps 1–7 DONE ✅.** MCE+ setup complete. 🚩 Open issue: no MC data streams (see guide). ⚠️ Identity-model concern → resolve in MCA audit (next) |
| Status | **Complete** (required scope) — 2026-07-07 |
| Last Updated | 2026-07-07 |
| Scope | Required Steps 1–7 only (optional features deferred to a later workstream) |

> **✅ MCE+ REQUIRED SCOPE COMPLETE (2026-07-07).** Step 5 confirmed done (guided-setup hub card shows green check + 1/1; human clicked Install between sessions — do NOT re-click, it's credit-consuming). **Next workstream: MCA audit** — resolve the identity-model concern (fold Step 6 ruleset + Step 7 graph into MCA's canonical IDR + Data Graph). Two open items carry forward: 🚩 0 MC data streams, ⚠️ identity fragmentation.
> **Step 7 (Data Graph) ✅ DONE 2026-07-07 — fully programmatic via CLI** (`sf data360 data-graph create`). Created `Individual_360_Personalization` (`0g7Ka000000GoynIAC`), status `ready`, verified. Def at `data-cloud-setup/data-graph-individual-360.json`. Rooted on IND1 unified individual — see identity-model concern below.
> **Plan (user decision 2026-07-06):** Finish MCE+ (Steps 5 & 7) → **then** do MCA setup as its own workstream. Reorder only if MCA forces a rework. Fresh-SDO best order for next dev round: DC + MCA to completion/verification FIRST, then MCE+.
> **✅ SEQUENCING CONFIRMED (colleagues, 2026-07-07):** Correct order is **MCA fully set up FIRST, THEN MCE+ integrated into MCA's existing Data Graph + IDR** — not parallel objects. **We built this backwards** (MCE+ identity/graph before MCA verified). OK for this demo, but Step 6 ruleset + Step 7 graph may need to be folded into MCA's canonical objects during the MCA audit. Documented in setup guide's "Recommended Sequencing" section. Next: run Step 5, then kick off MCA audit.
> **Also pending:** Step 5's single human **Install** click on the Marketing Performance page (billing-impacting; button unresponsive to automation).
> **🚩 Open issue to revisit:** connection fully configured but **0 Marketing Cloud data streams** flowing — see the 🚩 KNOWN ISSUE section in the setup guide.
> **⚠️ Open architectural concern:** MCA-vs-MCE+ identity model (shared vs. separate IR ruleset/graph) + sequencing — see Notes 2026-07-06. Resolve during MCA setup.

---

## Context

Supersedes the "Phase 5" framing in `qbrix-audit.md`. Rather than just creating the DC→MC activation target, we're following the full **Winter '26 Marketing Cloud Engagement+ Setup Guide** to get MCE+ stood up on `qbrix_sdo` — establishing the connection AND determining, at each step, how much can be done programmatically vs. UI-gated. Output is a reusable setup guide in the same format as our other `setup-guides/`.

**Note on direction:** This guide is largely *bidirectional* / MC→DC ingestion (bundles, data kits, MC data streams into Data Cloud), which complements the existing `data-cloud-to-marketing-cloud.md` (DC segments → MC Data Extensions, the outbound path).

**Key learning already captured:** The MC Connection OAuth is **one-time per org**. Within an org it's set-and-forget; a fresh SDO would need its own one-time MFA login.

---

## Step-by-step (from the Winter '26 guide)

### Required

- [x] **Step 1 — Apply Permission Sets** (MC Admin, Data Cloud Architect, Tableau Next Included App Business User)
  - ✅ All three already assigned by Q-Brix. Verified via SOQL 2026-07-06. Fully programmatic if ever needed (`sf org assign permset`).
- [x] **Step 2 — Setup Data Cloud**
  - ✅ Satisfied by our earlier Phases 1–4 (streams run, DMOs populated, IR published, segments proven). See `docs/post-data-cloud-deployment-optimizations.md`.
- [x] **Step 3 — Connect MC Engagement** ✅ (connection + activation BU done; ingestion mapping belongs to Step 4)
  - ✅ Connection "MCE Connection" (`1WMKa000000Gpx3OAC`) created at `/lightning/setup/MultipleMcSetup/home` → New → Save → Manage (row 1). Human did the one manual MC login + MFA.
  - ✅ Prereqs verified via SOAP: `mcdo-philip.kopp` IsAPIUser=true, active, Enterprise_2 "MedVet" (MID 523019897).
  - ✅ **Activation BU mapped via connection PATCH** (`addIngestionBusinessUnits: ["523019897"]` → `activationBusinessUnits` now has `sfmc_523019897` / `3khKa0000008OL8IAM`). Fully programmatic — this is the DC→MC activation-target enabler.
  - ✅ **Ingestion BU set via UI wizard** (`sfmc_523019897`) — the human clicked Data Source Setup + "select BUs to ingest." (API PATCH could NOT set this — it only creates activation BUs.)
  - ✅ **Data-space mapping set via API PATCH** (`X523019897_default` → data space `0wSKa000000kCrmMAE`) — succeeded once the UI had set the ingestion BU (ordering dependency confirmed).
  - 🚩 **KNOWN ISSUE (open):** connection fully configured, but **still 0 Marketing Cloud data streams** in Data Cloud (all 72 streams are CRM). Config ≠ data flowing. "Create Data Streams for MCE = Completed" checkmark is misleading. See setup guide's 🚩 KNOWN ISSUE section. Deferred for investigation.
- [x] **Step 4 — Select Data Space + Install Marketing Data Kits** ✅ (pre-done by Q-Brix)
  - Basic Settings (Marketing Cloud → Assisted Setup → Basic Settings): data space `default` already confirmed, MC enabled, **12/13 Marketing Data Kits `Deployed`** (July 02 provisioning). Email Channel kit shows non-blocking `Update Available`. No CLI install verb (`data360 data-kit` = status/dependencies/undeploy only) → UI-only, but no install was needed.
- [x] **Step 5 — Install Marketing Performance** ✅ (confirmed complete 2026-07-07)
  - All prerequisites `Completed` on `qbrix_sdo`: MCE data-stream bundles pre-deployed by Q-Brix, Tableau Next perm set already assigned (Step 1). Install click (credit-consuming) was handed to the human last session. **Confirmed 2026-07-07:** the Marketing Cloud setup assistant hub's Marketing Performance card shows a green checkmark + "1 of 1 Steps Completed" — the human clicked Install between sessions. Caveat: couldn't drill into the panel (that button is the unresponsive-to-automation one); used the hub card's completion indicator as authoritative. Do NOT re-click Install.
- [x] **Step 6 — Create IR Ruleset "MC Subscriber Key"** ✅ FULLY PROGRAMMATIC (REST)
  - Created `MC Subscriber Key` (`1irKa0000008Pw5IAE`) via `POST /ssot/identity-resolutions` — match on `ssot__PartyIdentification__dlm.ssot__IdentificationNumber__c` (exact) + nested `partyIdentificationInfo.partyName`. Auto-published + job `IN_PROGRESS`. Coexists with `IND1` (email/phone). ⚠️ resolves 0 profiles for now (PartyIdentification DMO empty — tied to the known MC-data-flow issue). Full POST body + schema gotchas in setup guide.
- [x] **Step 7 — Create Data Graph for Personalization** ✅ FULLY PROGRAMMATIC (CLI, 2026-07-07)
  - Created `Individual_360_Personalization` (`0g7Ka000000GoynIAC`) via `sf data360 data-graph create -o qbrix_sdo -f data-cloud-setup/data-graph-individual-360.json`. `status: ready` first try. Rooted on `UnifiedssotIndividualInd1__dlm` (501) + unified Email/Phone contact points (join `ssot__PartyId__c` → `ssot__Id__c`). Verified via `get` + SQL joins (email 501/501, phone 521).
  - **Disproved "may be UI-only" hypothesis** — data graphs ARE CLI-creatable. Full payload schema + gotchas captured in setup guide Step 7.
  - **Repo template is broken** (`skills/data360-orchestrate/assets/definitions/data-graph.template.json`): wrong keys (`developerName`/`displayName` vs `name`/`label`), wrong field shape (`{name}` vs `{sourceFieldName, isKeyColumn, dataType, isProjected, ...}`), missing `type`/`primaryObjectName`/`dataspaceName`, no relationship modeling. Fixed the template + added a working example alongside it.
  - **v2 deferred:** engagement DMOs (`ssot__EmailEngagement__dlm` 6,243 rows, `ssot__MessageEngagement__dlm` 12,247 — NOT empty, corrects the stale "0 engagement" note) need a bridge-hop through `UnifiedLinkssotIndividualInd1__dlm` to attach to the unified root; their `IndividualId` only joins to the source individual.
  - ⚠️ Rooted on **IND1** (email/phone) unified individual, not the **MC Subscriber Key** ruleset's `UnifiedIndividual__dlm` (Step 6). If MCA setup changes the canonical identity, this graph's root may need to change — ties to the architectural concern below.

### Optional (deferred — not in this workstream's scope)
Scoring Rules, Einstein/Agentforce topics, Einstein Segment Creation, Send Time Optimization, Company Address, Digital Wallet Q-Brix.

---

## Programmatic vs. UI — running tally

| Step | Method that worked | Notes |
|---|---|---|
| 1 | ✅ CLI / already done | Q-Brix pre-assigned all 3 |
| 2 | ✅ CLI/REST (prior phases) | streams UI-gated, rest programmatic |
| 3 | ⚠️ 1 manual login, else scriptable | direct URL `MultipleMcSetup/home`; New/Save automatable, credential login manual (MFA); **activation BU set via PATCH**; ingestion mapping → Step 4 |
| 4 | ✅ pre-done by Q-Brix | data space `default` + 12/13 kits deployed; install is UI-only if ever needed |
| 5 | ⚠️ 1 UI click | prereqs pre-done (streams + perm set); Install button UI-only + unresponsive to automation → human clicks it |
| 6 | ✅ REST (fully programmatic) | `POST /ssot/identity-resolutions`; auto-publishes; needs `partyIdentificationInfo.partyName` |
| 7 | ✅ CLI (fully programmatic) | `sf data360 data-graph create -o <org> -f <def.json>`; status `ready` first try; repo template was broken (see guide Step 7 for real payload schema) |

---

## Notes

### 2026-07-06 — ⚠️ OPEN ARCHITECTURAL CONCERN: identity model (MCA vs MCE+) + sequencing

Raised by the user; **noted now, deliberately deferred.** Decision: **finish MCE+ (Steps 5 & 7) first, then do MCA setup.** If MCA setup reveals we need to redo identity/graph work, reconsider the order then. For the *next* round of dev testing from a fresh SDO, the intended best order is: **Data Cloud + MCA to completion & verification FIRST, then add MCE+.**

**The concern (to resolve during/after MCA setup):**
- **Do MCA and MCE+ need separate IR rulesets + data graphs, or one shared?** Both operate on the *same* Data Cloud (data space `default`, same `Individual` DMO), so identity resolution and data graphs are Data-Cloud-level objects that *can* be shared. The ideal architecture is **ONE unified individual** enriched with all match keys (email + phone + MC subscriber key), not two parallel identities. Match rules are a list — a single ruleset can hold Email + Phone + Subscriber Key and unify on *any* match.
- **🚩 What we may have actually done (needs verification):** Step 6 created a *separate* ruleset `MC Subscriber Key` (`1irKa0000008Pw5IAE`) → unified DMO `UnifiedIndividual__dlm`, while the existing `IND1` (email/phone) → `UnifiedssotIndividualInd1__dlm`. **Two different golden-record DMOs = potential identity fragmentation** (the anti-pattern). The cleaner design was likely to *add* the subscriber-key match rule to the existing `IND1` ruleset. NOT yet confirmed whether MCA/Q-Brix expects a specific canonical ruleset — verify before treating as settled.
- **Sequencing:** MCA's own setup calls for IR + data graph. We went Data Cloud → MCE+ without verifying MCA is complete (Q-Brix left DC streams unrun; it may have left MCA half-configured too). Ties to the 🚩 0-MC-data-streams issue below — possible evidence the MCA↔MCE link is incomplete.

**Action for MCA workstream (next):** (1) audit what MCA needs & what Q-Brix left undone (IR ruleset expectations, data graph, other MCA config); (2) decide the canonical identity model; (3) revisit whether Step 6's separate ruleset and Step 7's graph should be folded into MCA's.

### 2026-07-06 — Step 3 BU mapping (activation programmatic, ingestion deferred)
- MC side has exactly **one BU**: enterprise `MedVet` (MID 523019897) — verified via SOAP `Retrieve ObjectType=BusinessUnit`. So BU mapping is single-BU, not multi-select.
- **Activation BU mapping is fully programmatic**: connection PATCH `addIngestionBusinessUnits: ["523019897"]` provisions the activation BU `sfmc_523019897` (`3khKa0000008OL8IAM`). This is the piece the old "Phase 5" DC→MC activation target needed — so activation targets are now unblocked without UI.
- **Ingestion BU + data-space mapping cannot be set via the connection PATCH** — `ingestionBusinessUnits` stays `[]` and data-space mapping errors "No business unit configured for ingestion". That flow lives in wizard row 2 (Data Source Setup) / Step 4 data kits, not the connection record.
- Reverse-engineered the full PATCH schema from successive 400s: verbs `add/removeBusinessUnitsToDataSpaces`, `add/removeIngestionBusinessUnits`, `add/removeActivationBusinessUnits`, `connectorType`, `createProfileBuMappings`; data-space obj = `{mid, dataspaceName}`. All captured in the setup guide.
- Hit the hard-stop rule cleanly on the ingestion verb (same error twice) → moved on rather than a 3rd attempt.

### 2026-07-06 — Step 3 credentials connected
- **The one manual step confirmed:** after an agent creates the connection (New → name → Save), a human must complete the MC login + MFA on wizard row 1 "Enter Credentials". Everything up to and after that is automatable.
- **Critical navigation discovery:** the connector "New" button is ONLY at `/lightning/setup/MultipleMcSetup/home`. The Assistant Home card maze and the `UmaMarketingCloudEngagement` "Connect Data" page (MC-Next email/SMS domain sharing) are dead ends — burned ~15 min circling them. Documented in the setup guide's "wrong pages" callout.
- Frontdoor trick (`sf org open --path "/lightning/setup/MultipleMcSetup/home" --url-only`) bridges CLI auth to the browser and lands directly on the connector page.
- Connection "MCE Connection" = `1WMKa000000Gpx3OAC`, EID 523019897. `MktDataConnection` 0→2.
- Next: finish BU→data-space mapping (wizard rows 2–4).

### 2026-07-06 — Workstream created
- Read the Winter '26 MCE+ guide (Slack `F09BLQQ71FB`).
- Audited starting state: **Step 1 perm sets all present**, **Step 2 done** (prior phases), **Step 3 not started** (`MktDataConnection` count = 0, activation targets = 0).
- Scope set to required Steps 1–7 (user decision). Optional features deferred.
- Established that MC Connection OAuth is one-time per org, not per-demo — the only structurally non-automatable piece for a fresh SDO.
- Paused before Step 3 to sort out MC credential handling with the user.

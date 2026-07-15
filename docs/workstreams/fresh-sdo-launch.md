# Workstream: Fresh SDO Launch (zero → full demo stack)

| Field | Value |
|---|---|
| Guide (spine) | `guides/MASTER-SETUP.md` (Phase 0→4), entered via `guides/00-prerequisites/new-sdo-onboarding.md` |
| Current Step | **MCA identity/graph/scoring DONE. Next: MCA Step 9 (Einstein + Campaign Creation Agent), then Phase 4 activation.** Individual IR `IND1` (69,766 unified, 6 CRM↔MCE merges) + Account IR `Acct` (91) published; canonical graph `Individual_360_Personalization` (`0g7Hp000000fzMhIAI`, `ready`) built + **wired into Basic Personalization** (2026-07-14, human UI click); **Step 7 Scoring Model "Unified Engagement Score" published** (2026-07-15). **Scope trimmed 2026-07-15 (human):** Step 8 Marketing Performance **SKIPPED** (billing-gated; its UMI SDM install fails on our custom unified individual — human will revisit later); Steps 10 (Consent) + 11 (Marketing Flows) **REMOVED** (not relevant for a demo org). **Remaining:** (1) Step 9 Einstein features + Campaign Creation Agent (now Step 10 in the guide); (2) **Phase 4 DC→MC activation** (the finish line). Deferred: engagement relateds on the graph (v2/bridge), MC-Subscriber-Key rule. |
| Status | **▶ IN PROGRESS** (as of 2026-07-15) — MCA identity+graph+scoring done; Step 9 Einstein/Campaign Agent next, then activation |
| Last Updated | 2026-07-15 |

> **▶ THIS IS WHAT WE'RE WORKING ON NEXT.** Stand up a **brand-new SDO** from zero to a working
> Data Cloud + Marketing Cloud demo stack, following `guides/MASTER-SETUP.md` **in order**. This run
> is *also the validation run* for that master order — it has never been proven end-to-end on a
> clean org (MASTER-SETUP is still marked STUB). We are **not** continuing `qbrix_sdo` build work;
> that org's remaining items are its own state (see `org-state/qbrix_sdo.md`), not this workstream.

> **⚠️ DON'T LOSE THE GOAL — the remaining work is the IDENTITY/MODELING pass, then activation.**
> As of 2026-07-13 the ingestion + enablement layers are further along than earlier notes assumed
> (two 2026-07-11 audit claims were disproven — see the CORRECTION note). What's actually left:
> - **DC ingestion — DONE + DMOs hydrated + MODEL fully mapped:** profile/engagement DMOs populated
>   (Individual 137,921 / ContactPointEmail 68,646 / engagement DMOs in the thousands). The DLO→DMO
>   **mapping layer is comprehensively built across all 3 products** (verified 2026-07-13). Genuine
>   gaps are purely **un-run CRM pull streams**: `Account__dlm`=0 and `ContactPointAddress__dlm`=0
>   because `Account_Home`/`Contact_Home`/`Lead_Home` = `NONE` (`ContactPointAddress` IS mapped — 4
>   CRM sources — earlier "no source stream" note was wrong). MCE+ connector streams: 40 DLOs, 14 hold data.
> - **MCA app — ENABLED (not "entirely remaining"):** Basic Settings page shows Marketing Cloud
>   **Enabled**, Data Space bound to `default`, Deploy Data Streams **Completed** (2026-07-10). Real
>   MC-Next objects exist (`MarketingForm`/`MarketingLink`/`MarketingConfiguration`/`BroadcastCommunication`).
>   Only MCA gap = Step 5 Identity Resolution (Basic Settings flags it "Required").
> - **The remaining work = ONE unified modeling pass:** configure MCA's canonical Individual IR ruleset
>   (email/phone + MCE+ subscriber-key match rules) → publish → run → unified profiles > 0; add Account
>   IR; build ONE Data Graph on the canonical `UnifiedIndividual` DMO. Never a parallel `IND1` ruleset.
> - **Then MCE+ closeout (5b Marketing Performance + point Basic Personalization at the unified graph)
>   and Phase 4 activation.**
>
> **Full order:** DC ingestion + DMOs (done) → MCE+ streams (done) → **MCA app (done)** → **unified
> modeling (NEXT)** → MCE+ closeout → activation.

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
- The **Install** click for Marketing Performance (MCA Step 8 / MCE+ Step 5b) — billing-impacting;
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

### 2026-07-11 — MCE+ Steps 1–3 executed (connection wired) — STOPPED at the KNOWN ISSUE
- **Scope this pass (agreed):** MCE+ **Steps 1–5 only** (get the data streams in); **Steps 6–7
  deferred** (IR ruleset + Data Graph fold into MCA's canonical objects in the later unified pass).
- **Pre-flight (read-only, all confirmed):** CLI on `phil_new_claude_org_v1`; **Step 1 perm sets
  already assigned** (`MarketingCloudAdmin`, `GenieAdmin`, `TableauEinsteinIncludedAppBusinessUser`)
  → skipped; no pre-existing SSOT MC connection (`totalSize:0`); **MC-connector streams = 0** (the 14
  MC-associated streams from the earlier audit are MCA data-kit streams — `IngestApi`/`StreamingApp`
  — not the MCE/ExactTarget connector, confirmed by connector column); MC account prereqs met via
  SOAP (`MedVet`, `AccountType: ENTERPRISE_2`, active). Step 2 (Data Cloud) done in the prior phase.
- **Step 3 — Connect MC Engagement — DONE & verified:**
  - Frontdoor → `MultipleMcSetup/home` → **New** → named `MCE Connection` → **Save** (browser
    automation). Human completed the row-1 credential login + MFA (the one manual touch).
  - Verified: SSOT connection `1WMHp000000kIMkOAM`, `connectorType: SalesforceMarketingCloud`,
    `eid: 523019897` (matches MedVet). Then wired **all 3 BU arrays via connection PATCH**: ingestion
    `sfmc_523019897`, data-space `X523019897_default`→`default`, activation `sfmc_523019897`
    (`3khHp000000wk66IAA` — the DC→MC activation target for Phase 4). IDs in `org-state/`.
  - **Ordering confirmed the guide's chain:** the data-space PATCH and the activation PATCH both
    **no-op / would fail until the ingestion BU exists**; the ingestion BU is set via the UI wizard
    (human clicked row-2 "Manage" on bundles + BU-selection; tracker → 75%). After that, both PATCHes
    succeeded. **Guide correction to fold in:** the working activation verb is
    `addActivationBusinessUnits` (not `addIngestionBusinessUnits` as the guide's Step-3 example says),
    and it requires the ingestion BU first.
- **🚩 STOPPED HERE — the KNOWN ISSUE (same wall that stalled `qbrix_sdo`):** connection is fully
  configured but **zero `SalesforceMarketingCloud`-connector data streams exist** (`data-stream list`
  still shows only 62 SalesforceDotCom + 10 IngestApi + 2 StreamingApp + 1 AwsS3 + 1 Connector = 76,
  none from the MC connector). Per the guide, connection config does NOT create/run the MCE streams —
  that's the UI-gated Step 4 (data kits) / Step 5 (Marketing Performance → "Go to Data Streams → New →
  Marketing Cloud"). No CLI install verb exists (`data-kit` exposes only status/dependencies/undeploy).
  Browser automation dropped mid-session (AI Expert Suite app timed out), so the UI-gated stream
  creation is not attemptable right now.
- **Next:** resolve stream creation (Steps 4–5) — decide UI-driven-by-human vs. revive automation vs.
  attempt after MCA app enablement (the KNOWN ISSUE may be tied to MCA-side provisioning). Discussion
  pending. Steps 6–7 remain deferred regardless.

### 2026-07-13 — MCE stream-creation method SOLVED (Option B); blocked only on the browser MCP
- **The KNOWN ISSUE is now understood** (Slackbot-confirmed, closes what `qbrix_sdo` left open):
  after connecting MCE + data-source setup, the data streams **do not auto-appear — you must manually
  deploy them from the OOTB data bundles.** Two ways:
  - **Option A — Basic Settings → "Install the Marketing Data Kits" → Update:** 1-click, installs ALL
    kits. **REJECTED for our goal** — that card operates on the **MCA on-core data-kit layer** (the
    kits already deployed here: the `IngestApi`/`StreamingApp` streams), and its "Create Data Streams
    for MCE = Completed" checkmark is the misleading one. Ambiguous/wrong for creating an *MCE-connector*
    stream. (User flagged this risk explicitly — correct.)
  - **✅ Option B — Data Cloud → Data Streams → New → Marketing Cloud connector — CHOSEN.** This is
    unambiguously MCE: it builds on our SSOT connection `1WMHp000000kIMkOAM`
    (`connectorType: SalesforceMarketingCloud`), pre-fills the connection, and lists the bundles. Flow:
    New → **Marketing Cloud** → map MedVet BU `523019897` → `default` data space → select **Email Studio**
    bundle (+ **SFMC Journey Activity Run** if offered) → Next → Deploy; **repeat for MobileConnect**.
    (Bundle labels seen in the connection wizard were email / mobile connect / mobile push — select
    whatever the picker offers; all engagement bundles are safe.)
- **Mechanism decided — browser wizard, not CLI:** `sf data360 data-stream create -f <file>`
  (`POST /ssot/data-streams`) DOES exist, but needs a JSON definition file and we have **no reference
  payload for a Marketing-Cloud *bundle*-based stream** — authoring blind = thrash. (`data-kit` has no
  deploy verb, only status/dependencies/undeploy — matches the guide.) The **wizard is
  self-documenting** (pre-fills connection, lists bundles) and the safe path; doing it once via UI also
  lets us harvest the real payload into a reusable CLI JSON for the guide later.
- **🔴 BLOCKER — browser MCP down:** frontdoor to `/lightning/n/standard-DataStreams` failed with
  `UI error 500: "Object has been destroyed"` twice (even a trivial example.com navigate then failed
  the same way). The MCP had briefly recovered earlier this session, then died again — it's flaky and
  not drivable from the agent side right now. **Hard-stopped after 2 failures.** No org change occurred
  (failed at navigation, before any wizard step). **Baseline unchanged: 0 `SalesforceMarketingCloud`-
  connector streams** (`sf data360 data-stream list` — this going > 0 is the success signal).
- **Guardrails when the deploy runs:** the wizard may warn "consumes Data Cloud credits / increases
  your bill" — expected/OK here, but confirm before proceeding. STOP if the wizard appears to touch MCA
  kits rather than the MCE connector.
- **Two resume paths:** (1) **user drives Option B in their own browser, agent verifies** via
  `sf data360 data-stream list` after each deploy (the reliable split all session); or (2) revive the
  AI Expert Suite app / browser MCP, then the agent drives. **Immediate task before either: fix the
  browser MCP.**

### 2026-07-13 — MCE+ Steps 4–5 EXECUTED — Option B deploy SUCCEEDED, KNOWN ISSUE CLOSED
- **Browser MCP fixed:** the app-restart worked; the only lingering symptom was a bad deep-link
  (`/lightning/n/standard-DataStreams` → "Page doesn't exist"). Fix was to land on the plain Lightning
  home (`/lightning/page/home`) and click the **Data Streams** tab in the Data Cloud app nav — no
  custom-tab name to guess. Browser automation drove the whole wizard cleanly after that.
- **Option B ran end-to-end (agent-driven browser):** Data Streams → **New** → **Marketing Cloud**
  ("Starter data bundles and Data Extensions") → Next. Wizard **pre-filled** BU `MedVet_523019897` →
  data space `default` (rode on our SSOT connection `1WMHp000000kIMkOAM` — confirmed Option B is the
  MCE-specific path, distinct from the "Installed Data Kits & Packages" card = the rejected Option A).
  → "Successfully added mappings" → **Starter Data Bundles** step showed exactly the 3 MCE bundles
  (MobilePush 18 / **Email Studio 19** / MobileConnect 14 streams). Selected **Email Studio** →
  Select Data Streams (18 of 19 pre-checked, all `SFMC …523019897`) → field review → **Deploy**.
- **Deploy:** "18 new data streams will be created"; ran ~2–3 min ("Processing 1 of 2" → "2 of 2"),
  then auto-navigated to the `SFMC Subscriber 523019897` stream detail — **Ingest, Active**, DLO
  `sfmc_subscriber_523019897__dll`, 9/13 fields mapped. No "consumes credits" warning appeared.
- **VERIFIED (ground truth):** all **18 SFMC DLOs** now exist (`/ssot/data-lake-objects`, paged) —
  `sfmc_{subscriber, ent_profile_attribute, campaign, contact_point_email, email_template,
  email_publication, email_unsubscribe, email_complaint, email_bulk_message, email_engagement_bounce/
  click/open/not_sent/send, ees_email_snapshot, einstein_email_scores, journey, journey_activity}
  _523019897__dll`. This is the **first time the KNOWN ISSUE has been cleared** (it's what stalled
  `qbrix_sdo`).
- **⚠️ Verification gotcha (fold into the guide):** immediately post-deploy, `sf data360 data-stream
  list` AND the SSOT `/data-streams` REST list were **stale** (still 75 rows) and `connectorType`
  came back **`null`** for every row — so the stream list is NOT a reliable confirm for MCE streams.
  **The reliable done-signal is the `sfmc_*__dll` DLOs existing.**
- **Next decisions:** (a) do we also deploy **MobilePush** + **MobileConnect** bundles (same wizard,
  one run each) — depends on whether the demo needs SMS/push, or is email enough for now? (b) then
  **MCA app enablement** (Phase 2) → unified modeling. Steps 6–7 remain deferred into the unified pass.
- **Harvest TODO:** the guide should get the Option-B click-path + the DLO-existence verification +
  the stale-list gotcha. (Left for the guide-update pass; org-state already updated.)

### 2026-07-13 — Remaining 2 bundles deployed + guide harvest DONE
- **MobileConnect + MobilePush deployed** via the same Marketing Cloud wizard (one run each), each
  verified by DLO existence. Totals now: **Email Studio 18 + MobileConnect 9 + MobilePush 13 = 40
  `sfmc_*_523019897__dll` DLOs.** `SFMC Journey Activity Run` confirmed as a **shared** DLO
  (auto-deselected on the 2nd/3rd bundles — deployed once with Email Studio). Full per-bundle DLO
  inventory is in `org-state/phil_new_claude_org_v1.md`.
- **Wizard friction captured:** bundle card must be selected by clicking its **body/text** (confirm by
  blue **checkmark** — a focus border alone doesn't register, else "Please select data bundle"); on
  the field-review step the button **relabels `Next` → `Deploy`**; a Deploy click that didn't register
  leaves the button **active with no spinner** (vs greyed + "Processing X of Y" when it did) — MobilePush
  needed one safe re-click; Full-Refresh DLOs land last.
- **Guide harvest COMPLETE:** `guides/marketing-cloud/mce-plus-setup.md` — flipped the 🚩 KNOWN ISSUE
  to ✅ RESOLVED, split Step 5 into **5a (deploy connector streams — full Option B click-path)** + **5b
  (Install Marketing Performance)**, added the card-selection technique, the shared-DLO note, the
  deploy-registration signal, the DLO-existence verification, and 5 new troubleshooting rows. Added a
  durable **"Data Lake Objects"** section to `reference/ssot-schema-gotchas.md` (stale-stream-list +
  pagination gotcha, org-agnostic). All org IDs/counts stayed in org-state.
- **Next: MCA app enablement (Phase 2)** per `guides/marketing-cloud/mca-setup.md` — begins with the
  license/entitlement Slack-workflow request (human submits the form). MCE+ Steps 6–7 remain deferred
  into the unified modeling pass.

### 2026-07-13 — PLAN: hydrate-then-model sequencing agreed (design workflow + human-confirmed)
- **Question settled:** hydrate the streams first, THEN finish IDR/graphs (the human's "Option A"), NOT
  IDR/graphs first. Rationale (pinned from our own guides): IDR is a matching engine that reads rows
  already in the DMOs — run against empty DMOs it yields **0 unified profiles** (literally this org's
  current dead state: `IND1` NEW / `matchRules:[]` / 0 profiles), and a Data Graph must be rooted on
  the `UnifiedIndividual` DMO that IDR auto-creates. So "IDR/graphs first" **can't complete** — it can
  only define empty shells, and publishing a ruleset before MCA's canonical objects exist mints a
  **parallel Unified DMO** = the `qbrix_sdo` fragmentation. (`guides/data-cloud/identity-resolution.md`
  Prereqs + Troubleshooting; `guides/marketing-cloud/mca-setup.md` Step 6 prereq.)
- **Two refinements to "Option A":** (1) split "align the data model" into *design* (safe now) vs.
  *build* (PATCH/publish a ruleset, deploy a graph — waits for the MCA app so it happens ONCE on MCA's
  canonical objects). Hydrating rows into the **shared standard DMOs** (`ssot__Individual__dlm`,
  `ContactPoint*`) is the convergence substrate and is NOT the fragmentation risk — only a second
  ruleset/graph is. (2) **Do the MCA-app work in parallel with hydration**, not after — it has no data
  dependency.
- **⚠️ Non-negotiable discipline:** do **NOT** PATCH/publish `IND1` (or any ruleset) until the MCA app
  is enabled. The first match-rule PATCH goes onto **MCA's canonical Individual ruleset** in the unified
  pass — never DC's `IND1` standalone.
- **License long-pole eliminated (verified 2026-07-13, see org-state):** `MarketingCloudPsl` is Active
  and `MarketingCloudAdmin` is already assigned — **no Slack license request needed for this org.** The
  app layer is still off (MCA types TYPE-MISSING), but Enable-MC + Data-Kit deploy are agent-drivable.
  So MCA enablement is **no longer a multi-day human gate.**
- **Agreed sequence:**
  1. **P1 (now, agent, main session):** hydrate DC standard DMOs via browser Full-Refresh
     (`guides/data-cloud/data-cloud.md` Step 3). Gate: `COUNT(*)>0` on `ssot__Individual__dlm` +
     `ContactPointEmail/Phone/Address`. Record counts in org-state.
  2. **P2 (now, agent, read-only — DELIVERABLE, not a throwaway draft):** document **the target data
     model** — given the current config, *what the model looks like once the streams ingest into DMOs*:
     which DLOs (DC + MCA + MCE+) populate which DMOs, the resulting entity shape, and **where the model
     will need NEW parts to load demo data in the production phase**. This is a durable design artifact
     we build against later. Also draft the IDR match-rule design + Data-Graph JSON. NO writes (no
     `IND1` PATCH, no graph deploy).
  3. **P3 (parallel/next, agent):** enable the MCA app (`mca-setup.md` Steps 3–4: Enable MC on `default`
     data space + deploy Data Kits) → instantiates MCA's canonical IR + Data-Graph objects + the
     `MarketingCampaign`/`MarketingEmail`/… types.
  4. **P4 (agent):** hydrate the MCA + MCE+ source DMOs (14 MC streams + the 40 `sfmc_*__dll`) so all
     three sources hold data before modeling. ⚠️ OPEN: verify the MC-connector sync trigger — may
     differ from the DC SalesforceDotCom Full-Refresh flow.
  5. **P5 (agent) — the SINGLE unified modeling pass (the only identity-layer WRITE):** PATCH email/phone
     **+ MCE+ subscriber-key** match rules onto MCA's **one** canonical Individual ruleset (PATCH
     auto-publishes + auto-runs → unified profiles in ~1 min *because* DMOs are hydrated); add the
     Account ruleset; build **one** Data Graph on the canonical `UnifiedIndividual` DMO with all
     relateds (DC + MCA + MCE+). Read the IDR-suffix-dependent unified DMO name from
     `GET /ssot/identity-resolutions` AFTER the ruleset settles before finalizing the graph JSON.
  6. **P6 — FINISH MCE+ against the unified model (human refinement — was under-specified):** once the
     unified IDR + graph exist, MCE+ still needs completion — **Step 5b Install Marketing Performance**
     (billing-gated, human confirms the click), point **Basic Personalization at the unified Data Graph**
     (Step 7 target), and **verify the MC-subscriber-key resolves into unified profiles**. This is a
     distinct closeout phase, not a footnote to P5.
  7. **P7 (agent + human):** segments (members `>0` now that DMOs are hydrated) + DC→MC activation to the
     MedVet activation BU (Phase 4).
- **Open questions to resolve at runtime:** MC-connector stream sync trigger (P4); Data-Graph build
  method (CLI vs UI — guides disagree; try CLI first, fall back to browser); whether the unified pass
  REUSES `IND1` rebuilt on the canonical object or REPLACES it; whether the demo needs SMS/push DMOs
  hydrated or Email-only suffices.

### 2026-07-13 — CORRECTION: P1 and P3 were already done; the PLAN's premises were wrong
Two premises the PLAN above was built on turned out false when verified against the live org. Both
were `org-state` claims from the 2026-07-11 audit (now corrected there too — see the org-state
"Audit CORRECTION — 2026-07-13" note).

- **P1 "hydrate empty DC DMOs" — NOT needed; DMOs are already hydrated.** Live `COUNT(*)`:
  `ssot__Individual__dlm` 137,921 · `ssot__PartyIdentification__dlm` 137,921 · `ssot__ContactPointEmail__dlm`
  68,646 · `ssot__MessageEngagement__dlm` 13,065 · `ssot__WebsiteEngagement__dlm` 8,340 ·
  `ssot__EmailEngagement__dlm` 6,607. DLO→DMO ingestion ran as a byproduct of the streams running +
  the MCE+ bundle deploys (the `sfmc_contact_point_email` DLO 68,646 = `ContactPointEmail__dlm`
  68,646 exactly). **Genuine gaps only:** `Account__dlm`=0 (`Account_Home` stream `lastRunStatus=NONE`,
  never ran) and `ContactPointAddress__dlm`=0 (no source stream exists — NEW part of the model);
  `ContactPointPhone__dlm`=36 (sparse).
- **P3 "enable MCA app" — already ENABLED.** Opened Setup → Marketing Cloud → Assisted Setup → Basic
  Settings to run it and found "Enable Marketing Cloud" = **Enabled**, all 8 sub-tasks Completed, Data
  Space bound to `default`, "Deploy Data Streams" = Completed (2026-07-10). The audit's "app not
  provisioned" rested on a **wrong sentinel** — `MarketingCampaign`/`MarketingEmail`/`ScheduledCommunication`
  are TYPE-MISSING, but MC-Next/on-core doesn't create those; the objects it DOES create exist
  (`MarketingForm`, `MarketingLink`, `MarketingConfiguration`, `MarketingTriggerConfig`,
  `MarketingAppExtension`, `BroadcastCommunication`, `CommSubscriptionConsent`, `ContactPointConsent`).
  Fixed in `guides/marketing-cloud/mca-setup.md` (VERIFY-the-right-way note) so no future run repeats it.
- **Stream inventory clarified — 115 total = 75 REST-visible + 40 MCE+ connector.** The
  `/ssot/data-streams` REST endpoint (and `data-stream list`) return only 75 and are blind to the 40
  `sfmc_*` connector streams (known stale-list gotcha). By product: **Data Cloud 63** (32 ran+data, 5
  ran-empty, **26 never-run — all core CRM**: Account/Contact/Case/Lead/Opportunity/Survey*/User*/Agent*),
  **MCA 12** (all `SUCCESS` but 0 rows — push streams, fill from app runtime, not manually runnable),
  **MCE+ 40** (14 hold data — subscriber/contact-point/profile/journey dimensions; 26 empty — all the
  engagement/tracking DEs: opens/clicks/sends/push/sms).
- **Net effect on the plan:** P1 (hydrate) and P3 (enable MCA) collapse to "already done." The
  remaining critical path is **P5 unified modeling → P6 MCE+ closeout → P7 activation**. Before P5,
  the human wants the **CRM-scope + data-model discussion** (the 26 never-run CRM streams + the
  Account/ContactPointAddress gaps drive which objects the IDR match rules can use). The
  hydrate-then-model *principle* from the PLAN still holds (IDR needs populated DMOs — and they are).

### 2026-07-13 — DATA-MODEL verified: the model is already built; hydration (3 CRM streams) is the gate
Human redirected the plan: **IDR is NOT the priority** (MCE contacts won't match CRM records, so
cross-source matching buys nothing now — **keep match rules dead simple**). The real concern is the
**data model** — which DMOs get populated, from which sources, clearly labeled by product (CRM/DC vs
MCA vs MCE+), and **discoverable/extensible** for future data points. Also: **fully run all runnable
streams BEFORE creating the graph/IDR.**

**What the live mapping check found (via `/ssot/data-model-object-mappings?dmoDeveloperName=<dmo>`):**
the **DLO→DMO mapping layer is comprehensively built across all three products — but by TWO actors,
not the Q-Brix alone.** The mapping `developerName` epoch-millis suffixes split cleanly (verified
2026-07-14): CRM/DC (19) + MCA (14) maps carry **2026-07-10** timestamps (Q-Brix); all 39 MCE+
(`sfmc_*`) maps carry **2026-07-13** timestamps — created by **OUR starter-bundle deploy**, which
auto-maps `sfmc_*` DLOs into the *canonical* `ssot__` DMOs (not parallel ones). ⚠️ Earlier notes
saying "the Q-Brix already built the model" were imprecise — the Q-Brix did NOT set up MCE+.
Every demo-critical DMO has multi-source mappings wired:
- `Individual` ← **7** sources · `MessageEngagement` ← **12** · `EmailEngagement` ← **10** ·
  `EngagementTopic` ← **19** · `ContactPointEmail`/`ContactPointPhone` ← **5** each ·
  `ContactPointAddress` ← **4 (all CRM)** · `Account` ← 2.
- **This corrects org-state's "ContactPointAddress has no source stream" claim** — it's fully mapped
  (Account/Contact/Lead/Prospect_Home); it's empty only because those `_Home` streams are un-run.

**Consequence — the model work is DONE; the gap is purely hydration.** The empty DMOs
(`Account__dlm`, `ContactPointAddress__dlm`, sparse `ContactPointPhone__dlm`) all trace to **3 CRM
pull streams with `lastRunStatus=NONE`: `Account_Home`, `Contact_Home`, `Lead_Home`.** (Prospect_Home
and the `*_c_Home` engagement streams already ran.)

**Deliverable produced:** `guides/data-cloud/data-model.md` — org-agnostic target-model map (Mermaid
diagram + product matrix + extend-the-model recipe + VERIFY block + the mapping≠data / hydration
gotcha). Live counts + this org's per-source breakdown stay in `org-state/phil_new_claude_org_v1.md`.

**Revised sequence (agreed shape, pending go-ahead on stream-run):**
1. **Step A — hydrate runnable streams:** run `Account_Home` + `Contact_Home` + `Lead_Home` (and
   retry the 5 ran-empty), verify `Account__dlm` / `ContactPointAddress__dlm` counts climb. Decide
   handling of the 12 MCA push streams (leave empty vs seed via Ingestion API) and the source-empty
   MCE+ DEs — these can't be "run" the same way, so "run them all" ≠ one action.
2. **Step B — confirm the model** against live mappings (done for the demo DMOs; re-verify post-hydration).
3. **Step C — ONE simple IR + ONE Data Graph** on the canonical unified Individual, match rules kept
   minimal. No parallel `IND1` ruleset.

### 2026-07-14 — Step A DONE: 4 CRM streams RUN + hydrated via a NEW programmatic method (no UI)
- **Result:** ran `Account_Home` / `Contact_Home` / `Lead_Home` / `Opportunity_Home` → all
  `ImportRunStatus=SUCCESS`. Hydration (live `COUNT(*)`): `Account__dlm` 0→**91** · `Lead__dlm`
  **377** · `Opportunity__dlm` **685** · `ContactPointAddress__dlm` 0→**612** · `ContactPointPhone__dlm`
  36→**648** · `ContactPointEmail__dlm` **69,167** · `Individual__dlm` **138,442**. The 22
  service/survey/user streams were intentionally left un-run (not consumed by the marketing stack).
- **METHOD BREAKTHROUGH — the browser click is no longer needed.** Prior sessions were blocked on the
  flaky UI `Refresh Now` button (flickers in/out of the a11y tree). A 7-agent discovery sweep this
  session found a **fully programmatic, no-UI path**: the on-demand *run* action is hard-blocked for
  SalesforceDotCom connectors (`"not allowed to run in non-interactive mode"` — by-design, confirmed
  via CLI man pages + connector source + Slack SMEs), **but setting a refresh SCHEDULE is not blocked.**
  Flipping the `DataStream` sObject's `RefreshFrequency` off `NONE`
  (`sf data update record -s DataStream -i <id> -v "RefreshFrequency=MINUTES_15"`) turns on the
  platform's own scheduler, which fired the first cycle in ~5–10 min with zero clicks.
- **Pattern used (now codified as Method A in `guides/data-cloud/data-cloud.md` Step 3; browser demoted
  to Method B fallback):** canary on `Account_Home` → verify hydration → batch the other 3 → **reset all
  to `RefreshFrequency=NONE` once one cycle landed** (a live schedule keeps re-running + spending credits;
  confirmed `Account_Home` re-fired once at `MINUTES_15` before I reset it). All 4 verified back at
  `NONE` — no ongoing credit spend. New memory: `crm-data-stream-run-via-schedule-not-api`.
- **This directly advances the "user does as little as possible" goal:** stream hydration is now a
  scriptable CLI step on any future org — no human, no browser.
- **Next: Step C — the single unified modeling pass** (one IR ruleset + one Data Graph on the canonical
  unified Individual; keep match rules simple). DMOs are now hydrated, so IDR will produce real profiles.

### 2026-07-14 — Step C (Individual IR) DONE: published, ran, cross-platform merge PROVEN
- **Published the canonical Individual ruleset `IND1`** (`1irHp000000kDDkIAM`) with two match rules —
  **Exact Email** + **Exact Phone** (both `exactnormalized`). Job → `lastJobStatus=SUCCESS`,
  `UnifiedssotIndividualInd1__dlm` = **69,766** unified profiles (~50% consolidation, mostly
  MCE-internal email dupes — expected). This is THE canonical Individual ruleset; MCA + MCE+ fold into
  it, never a parallel one.
- **Cross-platform proof — exactly 6 CRM↔MCE merges, no over-merge.** The CRM and MCE populations were
  **disjoint** (no naturally-shared email/phone), so a correct ruleset merged 0 across platforms. Rather
  than loosen the rules (→ false merges), we **seeded 6 CRM Contacts whose emails match existing MCE
  subscriber emails** (`@*.exacttargettest.com`), re-ran `Contact_Home`, then published. Verified: exactly
  6 `UnifiedRecordId`s span both `Salesforce_Home` and `SFMC*` — the seeded set (Carlton, Sturgeon,
  Friedman, Elias, Fanning, Newsome), each linking 1 CRM Contact + the same MCE subscriber. **Full seed
  rationale + the 6 IDs + re-verify query are in `org-state/phil_new_claude_org_v1.md` → "Step C" note**
  (documented per the instruction that future agents understand *why* we seeded — it's demo scaffolding,
  not organic data; do not "clean it up"). Org-agnostic recipe added to
  `guides/data-cloud/identity-resolution.md` → "Demonstrating a CROSS-PLATFORM merge".
- **MC-Subscriber-Key match rule — deliberately LEFT OFF.** Schema is now solved (see MCE+ guide Step 6),
  but subscriber keys are MCE-only → 0 cross-platform payoff. Add-it-later recipe (a PATCH to `IND1`,
  never a parallel ruleset) is in `identity-resolution.md` → "Optional: matching on a platform-native key".
- **Next: the ONE canonical Data Graph** over Unified Individual — **PAUSED** pending a researched plan
  (confirm what the MCA Step 5 / MCE+ Step 7 + Basic Personalization tail steps require of the graph
  before building, so we build it right the first time).

### 2026-07-14 — Data Graph BUILT (canonical, v1 email+phone) after a 5-angle research pass
- **Research first (workflow, 5 parallel angles + synthesis).** Key finding that shaped the build: the
  graph **blocks exactly ONE tail step — Basic Personalization** (a UI dropdown that only lists *Built*
  graphs), in both `mca-setup.md:552-562` and `mce-plus-setup.md:372`. Everything else in the MCA tail
  (Scoring, Marketing Perf, Einstein, Consent, Flows, Campaign Agent), MCE+ Step 5b, and **Phase 4
  activation** do **NOT** depend on the graph (activation guide never mentions one). So the graph is the
  right next build but not a hidden blocker for the rest.
- **Built programmatically — no UI.** `sf data360 data-graph create -f data-cloud-setup/artifacts/data-graph-individual-360.json`.
  The shipped def file already roots on `UnifiedssotIndividualInd1__dlm`; this org's canonical ruleset
  suffix is literally `Ind1`, so the usual per-org re-root was a **no-op** (verified against the live
  ruleset first). Result: `Individual_360_Personalization` (`0g7Hp000000fzMhIAI`), **`status=ready`**,
  `type=none` (standard), Daily refresh, root Unified Individual + unified email + unified phone.
- **De-risked before building:** test-joined the two edges (`ssot__PartyId__c → ssot__Id__c`) — **69,145
  email + 548 phone** rows resolve to a unified individual, so the graph won't build empty.
- **Two reusable CLI gotchas hit + documented** (now in `mce-plus-setup.md` Step 7 + troubleshooting):
  (1) `create --json` **swallowed its output** (only the ESM warning banner printed) yet the graph WAS
  created — a 2nd create then errored `"name already taken"`; do not retry-on-blank. (2) `data-graph
  get -n` returned **exit 13/empty**; the **REST GET `/ssot/data-graphs/<name>` is the reliable read**.
- **Decisions taken (human):** ship **v1 (email+phone)** now, defer engagement relateds to v2 (needs a
  bridge node through the link DMO). Flagged an MCA-vs-MCE+ **guide conflict** (raw vs. unified contact
  points) — added a reconciliation note to `mca-setup.md`; the unified shape is the verified one.
- **Next:** wire the graph into Basic Personalization (the one UI click — investigating automation),
  then finish the remaining MCA + MCE+ setup steps, then Phase 4 activation.

### 2026-07-15 — Basic Personalization wired + Step 7 Scoring done + scope trimmed (human)
- **Basic Personalization WIRED (2026-07-14, human UI click):** the canonical graph is selected in
  Setup → Reporting and Optimization → Customer Engagement → "Configure Basic Personalization" →
  Data Graph dropdown (URL `UnifiedMarketingCustomerEngagement/home`, `.my.salesforce-setup.com`).
  ONE graph serves BOTH MCA and MCE+. Browser automation of this dropdown not yet proven — retry
  next pass. (Guide + org-state updated, committed `3bdc15a`.)
- **Account IR built (2026-07-15):** `Acct` (`1irHp000000kDDpIAM`) PUBLISHED, 91 unified profiles —
  so a Unified Account Profile exists for scoring.
- **MCA Step 7 Scoring Model DONE (2026-07-15):** "Unified Engagement Score" (People + Account;
  rulesets `IND1` + `Acct`) created via the `ScoreRuleConfigurationSetup/home` wizard + **Published**.
  🙋 The wizard's two IR-ruleset dropdowns are shadow-DOM `lightning-combobox` — invisible to the
  a11y tree, so the agent drove the wizard and the **human picked the rulesets + clicked Create**.
  Guide Step 7 rewritten with the real URL/flow + HUMAN-REQUIRED flag (committed `901cb25`).
- **SCOPE TRIMMED (human decisions):**
  - **Step 8 Marketing Performance — SKIPPED for now.** The Install ran and **failed**: of ~200 UMI
    orchestration nodes, only `upsert_umi_sdm` + `integrate_umi_unified_individual` failed (the UMI
    Semantic Data Model + its Unified-Individual integration). Leading hypothesis: UMI doesn't accept
    our **custom-ruleset** unified individual (`UnifiedssotIndividualInd1__dlm`) — the standard
    `UnifiedIndividual__dlm` does not exist on this org (verified via `/ssot/metadata`). It's an
    optional reporting layer that consumes Data 360 credits; **human will investigate + add later.**
    (The final `FailedStatus → SuccessStatus` flip in the log is just the request closing out after
    recording node failures — NOT a successful install.)
  - **Steps 10 (Consent Framework) + 11 (Marketing Flows) — REMOVED from the guide.** Not relevant
    for a demo org. Step 12 (Campaign Agent) renumbered to Step 10.
- **Next: MCA Step 9 (Einstein features + Campaign Creation Agent), then Phase 4 DC→MC activation.**

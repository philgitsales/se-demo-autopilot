# Workstream: Fresh SDO Launch (zero → full demo stack)

| Field | Value |
|---|---|
| Guide (spine) | `guides/MASTER-SETUP.md` (Phase 0→4), entered via `guides/00-prerequisites/new-sdo-onboarding.md` |
| Current Step | **MCE+ Step 5a DONE — ALL 3 MCE-connector bundles deployed (Email Studio 18 + MobileConnect 9 + MobilePush 13 = 40 SFMC DLOs). KNOWN ISSUE fully closed; guide harvested.** Next: **MCA app enablement (Phase 2)** — starts with the license/entitlement Slack request (human). — see 2026-07-13 note |
| Status | **▶ IN PROGRESS** (as of 2026-07-13) |
| Last Updated | 2026-07-13 |

> **▶ THIS IS WHAT WE'RE WORKING ON NEXT.** Stand up a **brand-new SDO** from zero to a working
> Data Cloud + Marketing Cloud demo stack, following `guides/MASTER-SETUP.md` **in order**. This run
> is *also the validation run* for that master order — it has never been proven end-to-end on a
> clean org (MASTER-SETUP is still marked STUB). We are **not** continuing `qbrix_sdo` build work;
> that org's remaining items are its own state (see `org-state/qbrix_sdo.md`), not this workstream.

> **⚠️ DON'T LOSE THE GOAL — "streams in" is a MILESTONE, not "done."** The current pass gets the
> MCE+ *data streams* flowing (MCE+ Steps 1–5**a**). **Substantial setup still remains for BOTH marketing
> clouds before the stack is done** — do not read "streams in" as complete:
> - **MCE+ remaining after this pass:** Step 5b (Install Marketing Performance — the billing-gated
>   Install click, **deferred**) + Step 6 (MC-Subscriber-Key match rule) + Step 7
>   (personalization Data Graph). Steps 6–7 are **deferred on purpose** into the unified modeling pass,
>   to be folded into MCA's canonical IR + Data Graph (never parallel objects).
> - **MCA — entirely remaining (not touched this pass):** the app isn't enabled at all
>   (`MarketingCampaign`/`MarketingEmail`/`ScheduledCommunication` types missing, zero
>   Unified-Marketing perm-set assignments, no canonical Data Graph). Needs the license/entitlement
>   Slack request (human) + the full `guides/marketing-cloud/mca-setup.md`.
> - **DC modeling — deferred into the unified pass:** populate DMOs, add match rules + PUBLISH the
>   `IND1` ruleset, unified profiles > 0.
> - **Unified modeling pass (after the MCA app exists):** ONE IDR + ONE Data Graph across DC + MCA +
>   MCE+, then Phase 4 activation.
>
> **Full order:** DC ingestion (done) → **MCE+ streams (done, Steps 1–5a)** → **MCA app** → unified
> modeling (incl. MCE+ 5b/6/7) → activation.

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

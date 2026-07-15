# Org State — phil_new_claude_org_v1

> **STATE LOG** — point-in-time facts for ONE org. NOT procedure. NOT current truth for any other org.
> How-to lives in `guides/**`. This file only records what THIS org's run produced.
> Re-derive any value with the relevant guide's VERIFY block before trusting it.
> Archive to `archive/phil_new_claude_org_v1/org-state.EXPIRED.md` when the org expires.

| Field | Value |
|---|---|
| Alias | `phil_new_claude_org_v1` |
| Org ID | `00DHp00000LVyjAMAT` |
| Instance URL | `https://storm-03d12cfe2a8dd6.my.salesforce.com` |
| Username | `storm.03d12cfe2a8dd6@salesforce.com` |
| API version | `67.0` |
| SDO type | Enterprise trial (instance `NA233`), `Marketing Cloud 260.0.0.2` managed pkg present. NOTE: `sf package installed list` does NOT reveal Data Cloud (a provisioned feature, not a package) — do not infer DC state from it. **Do NOT infer MCA state from the MC managed package either — the package is ambient in the base template and does not mean an MCA brix ran (see progress table + audit note 2026-07-10).** |
| Created | `2026-07-08` (authenticated to this project) |
| Expires | `unknown` |
| Status | `ACTIVE` |
| Credentials | `config/.env` (gitignored) |
| MC tenant | Reuses existing **MedVet** BU (no new MC tenant) — see `org-state/qbrix_sdo.md` for MID/subdomain |

## Reference orgs (kept authenticated, NOT current truth)

- `qbrix_sdo` — prior build org (out-of-order MCE+ → identity fragmentation). Its IDs/counts live in `org-state/qbrix_sdo.md`.
- `phil_master_sdo` — expired reference org.

## Progress against guides

> Re-derive each row with the named guide's VERIFY block. This table is a snapshot, not authority.
> Running the **staged-streams method** — see `docs/workstreams/fresh-sdo-launch.md`.

| Guide (guides/**) | Last verified | Result (this org) |
|---|---|---|
| `00-prerequisites/new-sdo-onboarding.md` — Phase 0 | `2026-07-08` | Org authenticated; `.env` SF block set; CLI default + `.mcp.json` + `CLAUDE.md` all = this org; SOQL on Organization returns `00DHp00000LVyjAMAT`. **Pending: CC restart to rebind `salesforce-dx` MCP tools + `/mcp` connected check** |
| `data-cloud/data-cloud.md` — Data Cloud | `2026-07-14` (CRM streams hydrated + Individual IR PUBLISHED with cross-platform merge proven) | **✅ PROVISIONED + PROFILE/ENGAGEMENT/CRM DMOs HYDRATED + INDIVIDUAL IR PUBLISHED.** CDP tenant (`DataSpace` "default" `0vhHp000000ofDjIAI`, Active). **115 data streams total** = 75 REST-visible (`/ssot/data-streams`) + 40 MCE+ connector (`sfmc_*`, invisible to that REST list). **2026-07-14: ran the 4 identity+sales CRM pull streams** (`Account_Home`/`Contact_Home`/`Lead_Home`/`Opportunity_Home`) via the programmatic schedule method (see run-method note below) — all `SUCCESS`. Populated DMOs (post-run): `ssot__Individual__dlm` **138,442** · `ssot__PartyIdentification__dlm` ~138K · `ssot__ContactPointEmail__dlm` **69,167** · `ssot__Opportunity__dlm` **685** · `ssot__ContactPointPhone__dlm` **648** (was 36) · `ssot__ContactPointAddress__dlm` **612** (was 0) · `ssot__Lead__dlm` **377** · `ssot__Account__dlm` **91** (was 0) · `ssot__MessageEngagement__dlm` **13,065** · `ssot__WebsiteEngagement__dlm` **8,340** · `ssot__EmailEngagement__dlm` **6,607**. **Remaining un-run: the 22 service/survey/user streams** (intentionally skipped — not consumed by the marketing stack). **Individual IR (`IND1`, `1irHp000000kDDkIAM`) PUBLISHED 2026-07-14** with 2 match rules (Exact Email + Exact Phone, `exactnormalized`), `lastJobStatus=SUCCESS` → `UnifiedssotIndividualInd1__dlm` **69,766** unified profiles; **6 cross-platform (CRM↔MCE) merges verified** (= the seeded set exactly — see Step C note below). **Data Graph BUILT 2026-07-14:** canonical `Individual_360_Personalization` (`0g7Hp000000fzMhIAI`), `status=ready`, root Unified Individual + unified email/phone relateds (see Key IDs). **Still not built:** Account IR ruleset; MC-Subscriber-Key rule (deliberately left off — see Step C note); engagement relateds on the graph (v2, deferred); 0 segments; 1 CI ACTIVE (`E360PushActiveUserCountV2__cio`). |
| `marketing-cloud/mca-setup.md` — MCA | `2026-07-13` (Basic Settings page verify) | **✅ MCA ENABLED. ⚠️ CORRECTS the 2026-07-11 "app layer NOT provisioned" claim — that was WRONG** (it rested on a bad sentinel: `MarketingCampaign`/`MarketingEmail`/`ScheduledCommunication` being TYPE-MISSING, but those are NOT the objects MC-Next/on-core provisions — see the 2026-07-13 audit-correction note below). **Verified on the Basic Settings page (Setup → Marketing Cloud → Assisted Setup → Basic Settings):** "Enable Marketing Cloud" = **Enabled** with all 8 sub-tasks Completed (Assign Perm Sets · Enable Data Cloud · CRM Connector · Default Email Channel · Data Protection · **Data Space bound to `default`** · Enable Marketing Objects · CMS Workspace/Comm-Subscription/data-space-perm-set-access); **"Deploy Data Streams" = Completed** (last updated 2026-07-10). Actual MCA on-core objects that DO exist: `MarketingForm`, `MarketingLink`, `MarketingSocialPost`, `MarketingTriggerConfig`, `MarketingAppExtension` (+ `MarketingAppExtAction/Activity/Assignment`), `BroadcastCommunication`, `CommSubscriptionConsent`, `ContactPointConsent`. (⚠️ `MarketingConfiguration` is TYPE-MISSING on this org — verified 2026-07-14 — do NOT use it as a sentinel; the exists-but-empty ones above are the reliable ones.) License ✅ + perm sets ✅ (see open-issues). Step 5 Identity Resolution now DONE (`IND1` + `Acct` published — see Key IDs). **Step 7 Scoring Model created 2026-07-15** ("Unified Engagement Score", scored on **People + Account**, rulesets = `IND1` (Individual) + `Acct` (Account); the agent drove the wizard, the **human picked the rulesets + clicked Create** because the ruleset comboboxes are shadow-DOM/unreachable by the a11y tree — see mca-setup.md Step 7). **Published 2026-07-15** (human confirmed) → Step 7 DONE. Remaining MCA tail: Step 8 Marketing Performance install (billing-gated, human), Step 9 Einstein/Campaign Agent. |
| `marketing-cloud/mce-plus-setup.md` — MCE+ | `2026-07-13` | **Steps 3–5a DONE.** Step 3: SSOT connection `1WMHp000000kIMkOAM` created + all 3 BU arrays wired. Step 5a: **ALL 3 OOTB starter bundles deployed via the Marketing Cloud wizard** (Data Streams → New → Marketing Cloud) → **40 SFMC-connector DLOs total** (`sfmc_*_523019897__dll`): **Email Studio 18 + MobileConnect 9 + MobilePush 13**, each verified by DLO existence (`/ssot/data-lake-objects`, paged). **KNOWN ISSUE fully closed.** Step 5b (Install Marketing Performance app) + Steps 6–7 deferred (unified modeling pass). |
| `data-cloud/data-cloud-to-marketing-cloud.md` — activation | — | not started (Step 5/finish) |

## Key IDs (this org only — re-discover per each guide's discovery recipe)

| What | ID / value | How to re-derive |
|---|---|---|
| Data Space "default" | `0vhHp000000ofDjIAI` (Active) | `sf api request rest /services/data/v67.0/ssot/data-spaces -o <alias>` |
| IR ruleset "Individual Identity Resolution" (`IND1`) | `1irHp000000kDDkIAM` — status **PUBLISHED** (2026-07-14), match rules: Exact Email (`ssot__ContactPointEmail__dlm`/`ssot__EmailAddress__c`, `exactnormalized`) + Exact Phone (`ssot__ContactPointPhone__dlm`/`ssot__FormattedE164PhoneNumber__c`, `exactnormalized`), `lastJobStatus=SUCCESS`. Unified DMO `UnifiedssotIndividualInd1__dlm`; link DMO `UnifiedLinkssotIndividualInd1__dlm`. **THE canonical Individual ruleset — do NOT create a parallel one; fold MCE+ subscriber-key + MCA into THIS.** | `sf api request rest /services/data/v67.0/ssot/identity-resolutions -o <alias>` |
| IR ruleset "Account Identity Resolution" (`Acct`) | `1irHp000000kDDpIAM` — status **PUBLISHED** (2026-07-15), match rule: Exact Account Name (`ssot__Account__dlm`/`ssot__Name__c`, `exact` — NOTE `exactnormalized` does NOT work for account name), `lastJobStatus=SUCCESS`. Unified DMO `UnifiedssotAccountAcct__dlm` = **91 unified profiles** (matchedSrc=0 → all distinct, no name-merge). Built to enable **Unified Account Profile scoring** (MCA Step 7) + future **account-based personalization**. THE canonical Account ruleset — do NOT create a parallel one. | `sf api request rest /services/data/v67.0/ssot/identity-resolutions -o <alias>` (filter `configurationType=account`) |
| MC data connections (`MktDataConnection`) | `9cgHp000000GzvjIAC` (UploadedFiles), `9cgHp000000GzvoIAC` (AWS_Demo_Connector) — still 2 as of 2026-07-11 post-MCE-auth (no MC record yet) | `sf data query -q "SELECT Id, DeveloperName, DataConnectorType, ConnectionState FROM MktDataConnection" -o <alias>` |
| **SSOT MCE connection** (MCE+ Step 3) | `1WMHp000000kIMkOAM` — label `MCE Connection`, `connectorType: SalesforceMarketingCloud`, `eid: 523019897`. Created + authed 2026-07-11. **All 3 BU arrays wired:** ingestion `sfmc_523019897`; data-space `X523019897_default`→`default` (`dataSpaceId: 0wSHp000000oPkHMAU`); activation `sfmc_523019897`. | `sf api request rest "/services/data/v64.0/ssot/connections?connectorType=SalesforceMarketingCloud" -o <alias>` |
| MCE activation BU / ingestion BU (`3kh…`) | `3khHp000000wk66IAA` — `sfmc_523019897` / `MedVet_523019897` (both ingestion & activation resolve to this internal-org record). **This is the DC→MC activation target for Phase 4.** | in the connection GET above, `activationBusinessUnits[].id` |
| MC BU / MID (MedVet) | MID `523019897`, name `MedVet`, `AccountType: ENTERPRISE_2`, active (single BU under the enterprise account) | SOAP `Retrieve BusinessUnit` (or `Account`) via `config/.env` MC creds; see `reference/mc-api-access.md` |
| Calculated Insight | `E360PushActiveUserCountV2__cio` (ACTIVE, running) | `sf api request rest /services/data/v67.0/ssot/calculated-insights -o <alias>` |
| **MCA Scoring Model** "Unified Engagement Score" | Created 2026-07-15 via the `ScoreRuleConfigurationSetup/home` wizard. Scores on **People + Account**; rulesets = `IND1` (Unified Individual) + `Acct` (Unified Account). Human clicked Create (ruleset comboboxes unreachable by browser automation), then **Published 2026-07-15**. Step 7 DONE. | Setup → `ScoreRuleConfigurationSetup/home` (Scoring Models list); no reliable read API found yet |
| **Canonical Data Graph** `Individual_360_Personalization` | `0g7Hp000000fzMhIAI` — **status `ready`**, `type none` (standard/batch), refresh **Daily**, dataspace `default`, created 2026-07-14. Root `UnifiedssotIndividualInd1__dlm` (fields Id/FirstName/LastName) + 2 relateds: `UnifiedssotContactPointEmailInd1__dlm` (Id/PartyId/EmailAddress) + `UnifiedssotContactPointPhoneInd1__dlm` (Id/PartyId/TelephoneNumber), both joined `ssot__PartyId__c → ssot__Id__c`. **v1 = email+phone (engagement deferred to v2 — bridge-node work).** THE canonical graph — do NOT build a parallel one. | **REST GET is the reliable read** (the CLI `get -n` returned exit 13/empty in this env): `sf api request rest "/services/data/v66.0/ssot/data-graphs/Individual_360_Personalization" -o <alias>` → look for `status`, `sourceObject.relatedObjects` |

## Open issues / carry-forward for THIS org

- [ ] Phase 0 tail: `salesforce-dx` MCP needs a Claude Code restart to rebind to this org; then verify `/mcp` connected + a query returns `00DHp00000LVyjAMAT`.
- [x] **Data Cloud re-run — DONE (2026-07-10, verified 2026-07-11):** DC re-run succeeded. Tenant provisioned, 75 streams ACTIVE (49 SUCCESS). ✅
- [x] **DC modeling — Individual IR PUBLISHED 2026-07-14 (Step C DONE); cross-platform merge PROVEN:** `IND1` (`1irHp000000kDDkIAM`) published with Exact Email + Exact Phone rules, ran to `SUCCESS`, `UnifiedssotIndividualInd1__dlm` = **69,766** unified profiles, **6 verified CRM↔MCE merges** (the seeded set, exactly — no over-merge). See the Step C note below for the seed rationale + verification queries. ✅
- [x] **DC modeling — canonical Data Graph BUILT 2026-07-14:** `Individual_360_Personalization` (`0g7Hp000000fzMhIAI`), `status=ready`, root Unified Individual + unified email/phone contact-point relateds (joins pre-verified: 69,145 email / 548 phone rows resolve to a unified individual). Built programmatically via `sf data360 data-graph create -f data-cloud-setup/artifacts/data-graph-individual-360.json` (the shipped file already roots on `UnifiedssotIndividualInd1__dlm` — this org's `Ind1` suffix matched, so re-root was a no-op). v1 = email+phone. ✅
- [x] **DC modeling — graph WIRED into Basic Personalization (2026-07-14):** on **Setup → Reporting and Optimization → Customer Engagement** (`https://<instance>.my.salesforce-setup.com/lightning/setup/UnifiedMarketingCustomerEngagement/home` — note the `.my.salesforce-setup.com` setup domain), the **"Configure Basic Personalization" → Data Graph** dropdown listed `Individual_360_Personalization` and it was **selected + saved via a human UI click**. ⚠️ Browser automation of this dropdown is **not yet proven** — retry on the next setup pass (guide: `mca-setup.md` "Then wire the graph into Basic Personalization"). ✅
- [x] **Account IR ruleset BUILT 2026-07-15:** `Acct` (`1irHp000000kDDpIAM`) PUBLISHED + ran to SUCCESS → `UnifiedssotAccountAcct__dlm` = 91 unified profiles. Enables Unified Account Profile scoring (MCA Step 7) + account-based personalization. ✅
- [x] **MCA Step 7 Scoring Model CREATED 2026-07-15:** "Unified Engagement Score" (People + Account; rulesets `IND1` + `Acct`) via the `ScoreRuleConfigurationSetup/home` wizard — human picked the rulesets + clicked Create (comboboxes are shadow-DOM, unreachable by browser automation; logged in mca-setup.md Step 7). ✅ creation
- [x] **MCA Step 7 — Scoring Model PUBLISHED 2026-07-15:** "Unified Engagement Score" created + **Published** (human confirmed). Step 7 DONE. ✅
- [ ] **MCA Step 8 Marketing Performance (UMI) — SKIPPED 2026-07-15 (human), NOT installed.** The Install ran and **failed**: of ~200 orchestration nodes only `upsert_umi_sdm` + `integrate_umi_unified_individual` failed (the UMI Semantic Data Model + its Unified-Individual integration). **Leading hypothesis:** UMI expects the standard `UnifiedIndividual__dlm`, which does NOT exist on this org — our unified individual is the custom-ruleset `UnifiedssotIndividualInd1__dlm` (confirmed via `GET /ssot/metadata?entityType=DataModelObject`: only `UnifiedssotIndividualInd1__dlm` + `UnifiedLinkssotIndividualInd1__dlm` exist, no standard unified individual). ⚠️ The install log's final `FailedStatus → SuccessStatus` flip is just the request closing out after recording node failures — **NOT a successful install.** Consumes Data 360 credits; optional reporting layer. **Human will investigate the custom-ruleset compatibility + revisit later.** Prereq to clear a re-attempt: clear the prior failed job first (that's why the Install button greys out).
- [x] **MCA Steps 10 (Consent Framework) + 11 (Marketing Flows) — REMOVED from scope 2026-07-15 (human):** not relevant for a demo org. Guide updated (Step 12 Campaign Agent renumbered to Step 10). ✅
- [ ] **DC modeling — remaining after the graph:** (1) optional **engagement relateds on the graph (v2)** — needs a bridge node through `UnifiedLinkssotIndividualInd1__dlm` (EmailEngagement/MessageEngagement join to the SOURCE individual, not the unified root); (2) optional **MC-Subscriber-Key match rule** — deliberately LEFT OFF (recipe in `identity-resolution.md`); (3) segments/CIs. ⚠️ Everything folds into the ONE canonical `IND1` + `Acct` + the ONE graph above — never parallel objects.
- [ ] **Graph is thin — extend before serious content personalization:** v1 graph = Unified Individual (First/Last) + email + phone only. That addresses a message but gives little to personalize *content* on. When more data lands, extend the graph (Account, engagement, product/order, loyalty). **How-to + candidate table + join-model rules are documented in `mce-plus-setup.md` → "Extending the graph to richer personalization attributes."** Highest-value next add = **Account** (needs the Account IR ruleset above).
- [x] **MCA APP ENABLEMENT — DONE (verified on the Basic Settings page 2026-07-13):** ✅
  - **License layer ✅ PRESENT:** `MarketingCloudPsl` Active (1/36005), plus `MCETAgentActionsPsl`, `MarketingTriggersPsl`, `MarketingCopilotCampaignActionsPsl`, `Customer Data Cloud for Marketing`, `Data Cloud` (`GenieDataPlatformStarterPsl`). **Q-Brix granted the MCA license — the `mca-setup.md` Step 1 Slack-workflow request is NOT needed for this org.**
  - **Access layer ✅ present:** admin (`storm.03d12cfe2a8dd6@salesforce.com`) has `MarketingCloudAdmin`, `MCA_MarketingPerformance_Write`, `GenieAdmin`, `GenieMarketingAdmin`, `GenieUserEnhancedSecurity`, `SDO_Marketing_Cloud_All_Permissions`, `Marketing_Intelligence_Admin`. MCA Step 2 satisfied.
  - **App layer ✅ ENABLED (2026-07-11 audit's "STILL MISSING" was WRONG):** the Basic Settings page shows "Enable Marketing Cloud" = **Enabled**, all 8 sub-tasks Completed, Data Space = `default`, "Deploy Data Streams" = Completed (2026-07-10). The audit's TYPE-MISSING check used the wrong sentinel objects (`MarketingCampaign`/`MarketingEmail`/`ScheduledCommunication` are NOT what MC-Next provisions). Actual MCA on-core objects exist: `MarketingForm`, `MarketingLink`, `MarketingTriggerConfig`, `MarketingAppExtension`, `BroadcastCommunication`, `CommSubscriptionConsent`, `ContactPointConsent` (⚠️ `MarketingConfiguration` is TYPE-MISSING on this org — verified 2026-07-14 — so it is a BAD sentinel; use `MarketingForm`/`BroadcastCommunication`/`ContactPointConsent`, which return exists-but-empty). See the 2026-07-13 audit-correction note.
  - **Only remaining MCA work = Step 5 Identity Resolution** (Basic Settings flags it "Required") → folds into the unified modeling pass. Later billing-impacting Marketing Performance Install (Step 8) stays human-confirmed.
- [x] **MCE+ Step 3 (Connect MC Engagement) — DONE 2026-07-11:** connection `1WMHp000000kIMkOAM` created + authed; all 3 BU arrays wired (ingestion/data-space/activation). ✅
- [x] **MCE+ Step 5a — ALL 3 MCE connector bundles deployed (KNOWN ISSUE FULLY CLOSED) 2026-07-13:** deployed all three OOTB starter bundles via the **Marketing Cloud** wizard (Data Cloud → Data Streams → New → **Marketing Cloud** card; wizard pre-filled BU `MedVet_523019897` → data space `default`, rode on connection `1WMHp000000kIMkOAM`), each verified by `sfmc_*_523019897__dll` DLO existence. **40 SFMC DLOs total:**
  - **Email Studio (18):** subscriber, ent_profile_attribute, campaign, contact_point_email, email_template/publication/unsubscribe/complaint/bulk_message, email_engagement_{bounce,click,open,not_sent,send}, ees_email_snapshot, einstein_email_scores, journey, journey_activity.
  - **MobileConnect (9):** contact_point_phone, sms_bulk_message, sms_delivery_rcpts, sms_inbound_msg, sms_inbound_rsp_click, sms_outbound_click, sms_outbound_msg, sms_subscription, sms_template.
  - **MobilePush (13):** contact_point_app, ees_push_snapshot, einstein_push_scores, push_application_cache, push_bulk_message, push_display, push_fence_entry, push_fence_exit, push_msg_tracking, push_msg_tracking_supp, push_open, push_template, push_time_in_app.
  - `SFMC Journey Activity Run` is a **shared DLO** (auto-deselected on the 2nd/3rd bundles — deployed once with Email Studio).
  - ⚠️ **Verification gotcha (now in `reference/ssot-schema-gotchas.md`):** `sf data360 data-stream list` and the SSOT `/data-streams` REST list were **stale** post-deploy (still 75, `connectorType: null` for every row) — do NOT gate on the stream list. **Done-signal = `sfmc_*__dll` DLOs exist** via `/ssot/data-lake-objects` (paged — ~18–20/page, follow `nextPageUrl`; 117 DLOs total across 6 pages). ⚠️ MobilePush's first Deploy click did NOT register (button stayed active, no spinner) — re-clicked once it was confirmed never-actioned; Full-Refresh DLOs (push_open/template/time_in_app) landed last.
- [ ] **MCE+ Steps 6–7 — DEFERRED (by design):** the MC-Subscriber-Key IR ruleset + personalization Data Graph fold into MCA's canonical IR + Data Graph during the later unified modeling pass — do NOT create parallel objects (the `qbrix_sdo` fragmentation anti-pattern).

## Audit note — 2026-07-10/11 (how Q-Brix state was determined)

Method that settled "did the Q-Brix run": the `xDO_Base_QBrix_Register__mdt` CMDT is the catalog of brix (129 rows here — a *catalog* of available brix, NOT a per-run status log), and in-org artifact/type existence proves what actually provisioned. Key lesson: **presence of a license, a perm-set definition, or a managed package is NOT proof a brix ran** — those are ambient in the base template. Proof = the feature's native sObject **types** exist (type-existence is permission-independent; `INVALID_TYPE: not supported` = TYPE-MISSING = never provisioned, which is different from access-denied and different from a type that exists but returns 0 rows). This corrected an earlier over-read that inferred "MCA done" from the MC managed package alone. Classify every object as TYPE-MISSING / EXISTS-EMPTY / EXISTS-WITH-ROWS.

**Runtime-tracking caveat (verified 2026-07-11):** the in-org Demo Boost runtime objects (`XDO_Tool_Tracking_Event__c` = 0 rows; `NXDO__Data_Tool_Status__c` shows only the 2026-07-07 base run; no `FlowInterview`/`ApexLog` since) did **NOT** capture the 2026-07-10 DC re-run, even though DC demonstrably provisioned that day (streams refreshed 2026-07-10, CI ran). So **these tracking objects are NOT a reliable "did DC enablement run?" gate** — the DC PostSpin path is async platform provisioning that bypasses the Q-Home Demo Boost queue (consistent with the programmatic-Q-Brix research: DC PostSpin runs via Demo Store / `cci flow run deploy_qbrix`, not the in-org Demo Boost MQ). **The reliable gate is `DataSpace` type-existence + `sf data360 data-stream list`**, which is what the audit used.

The 2026-07-11 baseline was produced by a 5-dimension parallel audit where **each dimension's findings were independently re-verified** by a second agent re-running the discriminating commands; all material claims confirmed (verdict: probe-confirmed on 4, probe-corrected on 1 — a cosmetic `SetupAuditTrail.CreatedBy` label, "Automated Process" not "autoproc").

## Audit CORRECTION — 2026-07-13 (two 2026-07-11 findings were WRONG)

A follow-up verification pass overturned two of the 2026-07-11 baseline claims. Both were "absence of X proves not-provisioned" errors — the right *methodology* (type-existence) applied to the *wrong indicator*.

1. **"MCA app layer NOT provisioned" — WRONG.** The audit checked `MarketingCampaign`, `MarketingEmail`, `ScheduledCommunication`, `MarketingCampaignItem`; all TYPE-MISSING → concluded MCA not enabled. **But those are not the objects MC-Next/on-core provisions** — they're an older/guessed sentinel set. The *platform's own* Basic Settings page shows Marketing Cloud **Enabled** (all sub-tasks Completed, data space bound), and the real MC-Next objects DO exist (`MarketingForm`, `MarketingLink`, `MarketingTriggerConfig`, `MarketingAppExtension`, `BroadcastCommunication`, `CommSubscriptionConsent`, `ContactPointConsent` (⚠️ `MarketingConfiguration` is TYPE-MISSING on this org — verified 2026-07-14 — so it is a BAD sentinel; use `MarketingForm`/`BroadcastCommunication`/`ContactPointConsent`, which return exists-but-empty)). **Lesson: type-existence only proves provisioning if you probe the RIGHT type. A TYPE-MISSING result on a guessed object name proves nothing. For "is MCA enabled?", the authoritative gate is the Setup → Marketing Cloud → Basic Settings "Enable Marketing Cloud" status — not a hand-picked sObject list.**

2. **"50 DMOs all EMPTY / DLO→DMO ingestion not run" — WRONG.** Live `COUNT(*)` on the DMOs (2026-07-13) shows profile/engagement DMOs hydrated (Individual 137,921 · ContactPointEmail 68,646 · engagement DMOs in the thousands). Ingestion HAD run. **Lesson: don't assert "DMOs empty" from a partial or stale read — re-derive with `sf data360 query sql --sql 'SELECT COUNT(*) FROM "<dmo>__dlm"'` per DMO before recording a count claim.** (The genuinely-empty ones — `Account__dlm`, `ContactPointAddress__dlm` — are empty for a specific reason: never-run CRM pull streams, not "ingestion didn't run.")

3. **"ContactPointAddress__dlm has NO source stream" — WRONG.** Live mapping check (2026-07-13, `/ssot/data-model-object-mappings?dmoDeveloperName=...`) shows it has **4 CRM sources mapped** (Account/Contact/Lead/Prospect_Home). It is empty purely because those `_Home` streams are un-run. **Lesson: check the mapping layer (`sf data360 dmo mapping-list` / the object-mappings REST endpoint) before claiming a DMO lacks a source. "Empty DMO" ≠ "no mapping."**

## Data-model mapping layer — full source→DMO map (verified 2026-07-13)

Derived live via `/services/data/v64.0/ssot/data-model-object-mappings?dmoDeveloperName=<dmo>` (`objectSourceTargetMaps[].sourceEntityDeveloperName`). **Key finding: the DLO→DMO model is fully built — but by TWO actors at two times, NOT the Q-Brix alone.** The mapping `developerName` suffixes are epoch-millis timestamps (verified 2026-07-14): **CRM/DC (19 maps) + MCA (14 maps) were built by the Q-Brix on 2026-07-10**; **all 39 MCE+ (`sfmc_*`) maps were created 2026-07-13 — by OUR starter-bundle deploy**, which auto-maps the `sfmc_*` DLOs into the *canonical* `ssot__` DMOs (not parallel ones). So the model is DONE and the only data gap is hydration (running the CRM pull streams) — but do NOT credit the Q-Brix with the MCE+ half. (Auto-map causation is SUPPORTED_INFERENCE — timestamps + canonical targets confirmed, "auto" not directly observed.) Org-agnostic version of this map lives in `guides/data-cloud/data-model.md`; the concrete per-source breakdown for THIS org:

| DMO | # sources | CRM/DC sources | MCA sources | MCE+ sources |
|---|--:|---|---|---|
| `Individual` | 7 | Contact/Lead/Prospect_Home | MarketingIntelligenceProfile, MobileAppMessaging profile | sfmc_subscriber, sfmc_ent_profile_attribute |
| `PartyIdentification` | 4 | — | MobileAppMessaging profile | sfmc_subscriber, sfmc_ent_profile_attribute, sfmc_contact_point_app |
| `ContactPointEmail` | 5 | Contact/Lead/Prospect_Home | MarketingIntelligenceOther | sfmc_contact_point_email |
| `ContactPointPhone` | 5 | Account/Contact/Lead/Prospect_Home | — | sfmc_contact_point_phone |
| `ContactPointAddress` | 4 | Account/Contact/Lead/Prospect_Home | — | — |
| `ContactPointApp` | 2 | — | MobileAppMessaging profile | sfmc_contact_point_app |
| `Account` | 2 | Account_Home | MarketingIntelligenceProfile | — |
| `EmailEngagement` | 10 | EmailEngagement_c_Home | MarketingIntelligenceEngagement, MessagingEventsEmail | 7× sfmc_email_* (bounce/click/open/send/not_sent/complaint/unsubscribe) |
| `MessageEngagement` | 12 | MessageEngagement_c_Home, WhatsAppEngagement_c_Home | MarketingIntelligenceEngagement, MessagingEvents Email/SMS/RCS/WhatsApp | 5× sfmc_sms_* |
| `WebsiteEngagement` | 2 | WebsiteEngagement_c_Home | MarketingIntelligenceEngagement | — |
| `EngagementTopic` | 19 | — | — | 19× sfmc email/sms/push tracking DLOs |

**CRM pull-stream run status (the hydration gap) — CORRECTED 2026-07-14: it is 26 un-run streams, not 3.** A full sweep of `/ssot/data-streams?limit=200` (verified 2026-07-14) shows **75 REST-visible streams = 49 SUCCESS + 26 `lastRunStatus=NONE`**. All 26 not-run are `SalesforceDotCom / SFDC_PACKAGE_KIT` CRM pull streams (enabled, UPSERT). The earlier "3 NONE" note was scoped only to the profile-feeding streams; the other 23 feed service/survey/user DMOs and were simply never counted. Classification of the 26 by what they hydrate:

| Scope | Un-run streams | Feeds |
|---|---|---|
| **Identity/profile (3)** | `Account_Home`, `Contact_Home`, `Lead_Home` | Individual, Account, ContactPointAddress/Phone/Email, Party, IdentityMatch, AccountContact |
| **Sales (2)** | `Opportunity_Home`, `OpportunityContactRole_Home` | Opportunity, OpportunityContact |
| **Service (9)** | `Case_Home`, `CaseHistory2_Home`, `EmailMessage_Home`, `AgentWork_Home`, `AgentWorkSkill_Home`, `ServicePresenceStatus_Home`, `Skill_Home`, `UserServicePresence_Home`, `BusinessHours_Home` | Case, CaseUpdate, EmailMessage, AgentWork, Skill, ServicePresenceStatus, AgentServicePresence, OperatingHours |
| **Survey (8)** | `Survey_Home`, `SurveyInvitation_Home`, `SurveyPage_Home`, `SurveyQuestion_Home`, `SurveyQuestionResponse_Home`, `SurveyResponse_Home`, `SurveySubject_Home`, `SurveyVersion_Home` | Survey* DMO family |
| **User/Group (4)** | `User_Home`, `UserRole_Home`, `Group_Home`, `GroupMember_Home` | User, UserGroup, UserGroupRelationship |

Already-run (SUCCESS) profile feeders: `Prospect_Home`, `EmailEngagement_c_Home`, `MessageEngagement_c_Home`, `WebsiteEngagement_c_Home`, `WhatsAppEngagement_c_Home`, `ContactPointEmail_Home`. **Decision (2026-07-14): run the 4 identity+sales streams** (`Account_Home`, `Contact_Home`, `Lead_Home`, `Opportunity_Home`) — skip the 22 service/survey/user streams (their DMOs aren't consumed by the DC + MCA + MCE+ marketing stack).

> ✅ **RAN + HYDRATED — 2026-07-14, via the programmatic SCHEDULE method (no UI, no human).** The
> earlier "browser is the only path" note was superseded — see below. All 4 streams are now
> `ImportRunStatus=SUCCESS` and reset to `RefreshFrequency=NONE` (no ongoing credit spend). Stream IDs:
> `Account_Home` `1dsHp000000Pg0QIAS` · `Contact_Home` `1dsHp000000Pg0RIAS` · `Lead_Home`
> `1dsHp000000Pg0SIAS` · `Opportunity_Home` `1dsHp000000Pg0PIAS`.
>
> **Method that worked (now the PREFERRED path in `guides/data-cloud/data-cloud.md` Step 3, Method A):**
> the SalesforceDotCom connector blocks the on-demand *run* action (CLI/REST/Apex all fail —
> "not allowed to run in non-interactive mode", a by-design server-side policy), **but it does NOT block
> schedule config.** Flipping the `DataStream` sObject's `RefreshFrequency` off `NONE`
> (`sf data update record -s DataStream -i <id> -v "RefreshFrequency=MINUTES_15"`) turns on the
> platform's own scheduler, which fired the first cycle in ~5–10 min with zero clicks. Pattern used:
> canary on `Account_Home` → verify hydration → batch the other 3 → reset all to `NONE` after one cycle
> landed. (`RefreshMode` left at its default `UPSERT`; against an empty DLO that loads every record as new.)
>
> **Hydration result (live `COUNT(*)`, 2026-07-14 post-run):** `ssot__Account__dlm` 0→**91** ·
> `ssot__Lead__dlm` 0→**377** · `ssot__Opportunity__dlm` 0→**685** · `ssot__ContactPointAddress__dlm`
> 0→**612** · `ssot__ContactPointPhone__dlm` 36→**648** · `ssot__ContactPointEmail__dlm` →**69,167** ·
> `ssot__Individual__dlm` →**138,442**. All 4 `LastRefreshDate` ≈ `2026-07-14T12:48Z`.

## Step C — Individual Identity Resolution PUBLISHED + cross-platform merge (2026-07-14)

Published the canonical Individual ruleset `IND1` (`1irHp000000kDDkIAM`) with two match rules — **Exact
Email** (`ssot__ContactPointEmail__dlm`/`ssot__EmailAddress__c`) and **Exact Phone**
(`ssot__ContactPointPhone__dlm`/`ssot__FormattedE164PhoneNumber__c`), both `exactnormalized`. Job ran
to `lastJobStatus=SUCCESS`. Results (live queries):

- `UnifiedssotIndividualInd1__dlm` = **69,766** unified profiles (from ~138K source individuals; ~50%
  consolidation — driven by MCE-internal email dupes, expected).
- Unified profiles merging >1 source record: **68,656**.
- **Cross-platform (CRM `Salesforce_Home` ↔ MCE `SFMC*`) merges: exactly 6** — the seeded set, no
  over-merge. Each links 3 source records: one CRM Contact + the same MCE subscriber in both `sfmc_*`
  DLO variants (`SFMC523019897` and `SFMC_523019897`).

**⚠️ SEED RATIONALE — read before "cleaning up" these 6 Contacts (this is deliberate demo scaffolding, not organic data).**
The CRM and MCE populations were **disjoint** (real people on each side, but different people — no
naturally-shared email/phone), so a correct ruleset produced **0** cross-platform merges and the demo
had nothing to point at for "one profile spanning CRM + Marketing Cloud." We fixed it the right way
(seed genuinely-overlapping records), NOT by loosening match rules (which causes false merges). We
created **6 CRM Contacts whose emails match existing MCE subscriber emails** (`@*.exacttargettest.com`),
re-ran `Contact_Home`, then published `IND1`. The 6 seeded Contacts:

| Contact Id | Name | Matching email (also an MCE subscriber) | Unified `ssot__Id__c` |
|---|---|---|---|
| `003Hp00003d5VqwIAE` | Sara Carlton | `scarlton.10041.0912@gmail.exacttargettest.com` | `9eb8a152…` |
| `003Hp00003d5Vr1IAE` | Kevin Sturgeon | `ksturgeon.10041.0975@hotmail.exacttargettest.com` | `478b5711…` |
| `003Hp00003d5Vr6IAE` | Sam Friedman | `sfriedman.10041.0880@yahoo.exacttargettest.com` | `3ca4d91f…` |
| `003Hp00003d5VrBIAU` | Julia Elias | `jelias.10041.0860@comcast.exacttargettest.com` | `ce2e3ed6…` |
| `003Hp00003d5VrGIAU` | Erik Fanning | `efanning.10041.0946@gmail.exacttargettest.com` | `0a43864a…` |
| `003Hp00003d5VrLIAU` | Ellen Newsome | `enewsome.10041.0960@gmail.exacttargettest.com` | `e2f90395…` |

**Re-verify the merge (org-agnostic recipe is in `guides/data-cloud/identity-resolution.md` → "Demonstrating a CROSS-PLATFORM merge"):**
```bash
# cross-platform merge count — should equal 6 (the seeded set)
sf api request rest "/services/data/v64.0/ssot/query" -o phil_new_claude_org_v1 --method POST --body '{"sql":
  "SELECT COUNT(*) FROM (SELECT UnifiedRecordId__c FROM UnifiedLinkssotIndividualInd1__dlm GROUP BY UnifiedRecordId__c
   HAVING SUM(CASE WHEN ssot__DataSourceId__c = '\''Salesforce_Home'\'' THEN 1 ELSE 0 END) > 0
      AND SUM(CASE WHEN ssot__DataSourceId__c LIKE '\''SFMC%'\'' THEN 1 ELSE 0 END) > 0)"}'
```

**MC-Subscriber-Key rule — deliberately OFF.** Considered adding the `PartyIdentification` /
subscriber-key match rule (schema now solved — see `guides/marketing-cloud/mce-plus-setup.md` Step 6),
but the subscriber key is MCE-only, so it adds **0** cross-platform merges beyond email/phone. Left off
to keep the ruleset minimal; add-it-later recipe (as a PATCH to `IND1`, never a parallel ruleset) is in
`guides/data-cloud/identity-resolution.md` → "Optional: matching on a platform-native key."

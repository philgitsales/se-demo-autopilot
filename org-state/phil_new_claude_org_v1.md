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
| `data-cloud/data-cloud.md` — Data Cloud | `2026-07-13` (DMO-hydration re-verify) | **✅ PROVISIONED + PROFILE/ENGAGEMENT DMOs HYDRATED.** **⚠️ CORRECTS the 2026-07-11 "50 DMOs all EMPTY" claim — that was WRONG** (DLO→DMO ingestion has in fact run). Verified 2026-07-13 via `sf data360 query sql --sql 'SELECT COUNT(*) ...'`: CDP tenant (`DataSpace` "default" `0vhHp000000ofDjIAI`, Active). **115 data streams total** = 75 REST-visible (`/ssot/data-streams`) + 40 MCE+ connector (`sfmc_*`, invisible to that REST list). Populated DMOs: `ssot__Individual__dlm` **137,921** · `ssot__PartyIdentification__dlm` **137,921** · `ssot__ContactPointEmail__dlm` **68,646** · `ssot__MessageEngagement__dlm` **13,065** · `ssot__WebsiteEngagement__dlm` **8,340** · `ssot__EmailEngagement__dlm` **6,607**. **DMO gaps — all trace to UN-RUN CRM pull streams, NOT missing mappings** (mapping layer verified 2026-07-13, see note below): `ssot__Account__dlm` **0** (`Account_Home` `lastRunStatus=NONE`) · `ssot__ContactPointAddress__dlm` **0** (⚠️ CORRECTS earlier "NO source stream" claim — it HAS 4 CRM sources mapped: Account/Contact/Lead/Prospect_Home; empty only because `Account_Home`/`Contact_Home`/`Lead_Home` are `NONE`) · `ssot__ContactPointPhone__dlm` **36** (sparse — Prospect_Home ran, but Account/Contact/Lead_Home did not). **Modeling still not built:** Individual IR ruleset `IND1` (`1irHp000000kDDkIAM`) `matchRules:[]`, autoRun=false, never run, `UnifiedssotIndividualInd1__dlm`=**0**; no Account ruleset; 0 segments; 1 CI ACTIVE (`E360PushActiveUserCountV2__cio`). |
| `marketing-cloud/mca-setup.md` — MCA | `2026-07-13` (Basic Settings page verify) | **✅ MCA ENABLED. ⚠️ CORRECTS the 2026-07-11 "app layer NOT provisioned" claim — that was WRONG** (it rested on a bad sentinel: `MarketingCampaign`/`MarketingEmail`/`ScheduledCommunication` being TYPE-MISSING, but those are NOT the objects MC-Next/on-core provisions — see the 2026-07-13 audit-correction note below). **Verified on the Basic Settings page (Setup → Marketing Cloud → Assisted Setup → Basic Settings):** "Enable Marketing Cloud" = **Enabled** with all 8 sub-tasks Completed (Assign Perm Sets · Enable Data Cloud · CRM Connector · Default Email Channel · Data Protection · **Data Space bound to `default`** · Enable Marketing Objects · CMS Workspace/Comm-Subscription/data-space-perm-set-access); **"Deploy Data Streams" = Completed** (last updated 2026-07-10). Actual MCA on-core objects that DO exist: `MarketingForm`, `MarketingLink`, `MarketingSocialPost`, `MarketingTriggerConfig`, `MarketingAppExtension` (+ `MarketingAppExtAction/Activity/Assignment`), `BroadcastCommunication`, `CommSubscriptionConsent`, `ContactPointConsent`. (⚠️ `MarketingConfiguration` is TYPE-MISSING on this org — verified 2026-07-14 — do NOT use it as a sentinel; the exists-but-empty ones above are the reliable ones.) License ✅ + perm sets ✅ (see open-issues). **Only genuine remaining MCA gap = Step 5 Identity Resolution** — the Basic Settings page flags "Configure Identity Resolution Rulesets" = **Required**, matching the live ruleset (`matchRules:[]`, never run). |
| `marketing-cloud/mce-plus-setup.md` — MCE+ | `2026-07-13` | **Steps 3–5a DONE.** Step 3: SSOT connection `1WMHp000000kIMkOAM` created + all 3 BU arrays wired. Step 5a: **ALL 3 OOTB starter bundles deployed via the Marketing Cloud wizard** (Data Streams → New → Marketing Cloud) → **40 SFMC-connector DLOs total** (`sfmc_*_523019897__dll`): **Email Studio 18 + MobileConnect 9 + MobilePush 13**, each verified by DLO existence (`/ssot/data-lake-objects`, paged). **KNOWN ISSUE fully closed.** Step 5b (Install Marketing Performance app) + Steps 6–7 deferred (unified modeling pass). |
| `data-cloud/data-cloud-to-marketing-cloud.md` — activation | — | not started (Step 5/finish) |

## Key IDs (this org only — re-discover per each guide's discovery recipe)

| What | ID / value | How to re-derive |
|---|---|---|
| Data Space "default" | `0vhHp000000ofDjIAI` (Active) | `sf api request rest /services/data/v67.0/ssot/data-spaces -o <alias>` |
| IR ruleset "Individual Identity Resolution" (`IND1`) | `1irHp000000kDDkIAM` — status **NEW**, never run | `sf api request rest /services/data/v67.0/ssot/identity-resolutions -o <alias>` |
| MC data connections (`MktDataConnection`) | `9cgHp000000GzvjIAC` (UploadedFiles), `9cgHp000000GzvoIAC` (AWS_Demo_Connector) — still 2 as of 2026-07-11 post-MCE-auth (no MC record yet) | `sf data query -q "SELECT Id, DeveloperName, DataConnectorType, ConnectionState FROM MktDataConnection" -o <alias>` |
| **SSOT MCE connection** (MCE+ Step 3) | `1WMHp000000kIMkOAM` — label `MCE Connection`, `connectorType: SalesforceMarketingCloud`, `eid: 523019897`. Created + authed 2026-07-11. **All 3 BU arrays wired:** ingestion `sfmc_523019897`; data-space `X523019897_default`→`default` (`dataSpaceId: 0wSHp000000oPkHMAU`); activation `sfmc_523019897`. | `sf api request rest "/services/data/v64.0/ssot/connections?connectorType=SalesforceMarketingCloud" -o <alias>` |
| MCE activation BU / ingestion BU (`3kh…`) | `3khHp000000wk66IAA` — `sfmc_523019897` / `MedVet_523019897` (both ingestion & activation resolve to this internal-org record). **This is the DC→MC activation target for Phase 4.** | in the connection GET above, `activationBusinessUnits[].id` |
| MC BU / MID (MedVet) | MID `523019897`, name `MedVet`, `AccountType: ENTERPRISE_2`, active (single BU under the enterprise account) | SOAP `Retrieve BusinessUnit` (or `Account`) via `config/.env` MC creds; see `reference/mc-api-access.md` |
| Calculated Insight | `E360PushActiveUserCountV2__cio` (ACTIVE, running) | `sf api request rest /services/data/v67.0/ssot/calculated-insights -o <alias>` |

## Open issues / carry-forward for THIS org

- [ ] Phase 0 tail: `salesforce-dx` MCP needs a Claude Code restart to rebind to this org; then verify `/mcp` connected + a query returns `00DHp00000LVyjAMAT`.
- [x] **Data Cloud re-run — DONE (2026-07-10, verified 2026-07-11):** DC re-run succeeded. Tenant provisioned, 75 streams ACTIVE (49 SUCCESS). ✅
- [ ] **DC modeling layer (the real remaining DC work) — DMOs ARE hydrated; IR is the gap (re-verified 2026-07-13):** DLO→DMO ingestion has run — profile/engagement DMOs are populated (Individual 137,921 / ContactPointEmail 68,646 / engagement DMOs in the thousands; see Data Cloud progress row). **What's actually left:** (1) add match rules to the `IND1` ruleset and **PUBLISH** it, confirm `UnifiedssotIndividualInd1__dlm` `count>0` (currently 0 — never run); (2) consider an Account IR ruleset — but `Account__dlm`=0 first (its `Account_Home` stream `lastRunStatus=NONE`, so run it if Account IR is wanted); (3) `ContactPointAddress__dlm`=0 is **fully mapped (4 CRM sources)** — it fills automatically once `Account_Home`/`Contact_Home`/`Lead_Home` run (NOT a missing-model gap; earlier "no source stream" claim was WRONG — see 2026-07-13 mapping-layer note); (4) segments/CIs. ⚠️ Do NOT publish `IND1` as a parallel ruleset — fold it into the canonical unified pass. Per `guides/data-cloud/data-cloud.md` + `identity-resolution.md`.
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

**CRM pull-stream run status (the hydration gap):** `Account_Home`=**NONE**, `Contact_Home`=**NONE**, `Lead_Home`=**NONE** (never run) · `Prospect_Home`, `EmailEngagement_c_Home`, `MessageEngagement_c_Home`, `WebsiteEngagement_c_Home`, `WhatsAppEngagement_c_Home`, `ContactPointEmail_Home`=**SUCCESS**. → Running the 3 `NONE` streams hydrates `Account`, `ContactPointAddress`, and fills out `ContactPointPhone`/`Individual`.

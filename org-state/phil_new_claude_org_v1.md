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
| `data-cloud/data-cloud.md` — Data Cloud | `2026-07-11` (re-run + adversarially-verified audit) | **✅ NOW PROVISIONED — DC re-run took.** Ingestion layer live; modeling layer not built yet (clean baseline). Verified: CDP tenant provisioned (`DataSpace` "default" `0vhHp000000ofDjIAI`, Active — type now EXISTS); **75 data streams ACTIVE**, 49 ran SUCCESS, 32 hold data (WebsiteEngagement 8,100 · FlowRecordElement 6,795 · EmailEngagement 5,611 · WhatsApp 5,172); 20 DLOs with data. **Not yet built:** 50 DMOs all EMPTY (DLO→DMO ingestion not run); Individual IR ruleset `IND1` exists but status=**NEW**, `matchRules:[]`, never run, 0 unified profiles, no Account ruleset; 0 segments; 1 Calculated Insight ACTIVE+running (`E360PushActiveUserCountV2__cio`). |
| `marketing-cloud/mca-setup.md` — MCA | `2026-07-11` (adversarially-verified audit) | **⚠️ Two-layer state: MCA data/ingestion layer PRESENT, MCA app layer NOT provisioned.** **App layer MISSING** (types don't exist): `MarketingCampaign`, `MarketingEmail`, `ScheduledCommunication`; **zero** Unified-Marketing perm-set assignments (blocks app access); no Data Graph (empty); no native MCA brix in register. **Data layer PRESENT (rides on the DC tenant, came in via the DC re-run): 14 MC-associated data streams** — ALL ACTIVE, last-run SUCCESS, **0 records** (exist + wired, not yet fed): 7 IngestAPI engagement/consent (Email, SMS, WhatsApp, RCS, MessagingConsent, ConsentAuditTrail, WebEngagement DeviceToIndividualMatch), 2 StreamingApp mobile (Behavioral_Events, mobileProfileEvents), `MessagingChannel_Home` (2 rows) + `MessagingChannelUsage_Home`, 3 Flow_Run_Ingestion (FlowElementRun/FlowRun/IdentityMatch). Also `MktDataConnection`×2 (UploadedFiles, AWS_Demo_Connector), `MktCalculatedInsight`×1. The `Marketing Cloud 260.0.0.2` managed pkg is ambient ≠ MCA. **The stream plumbing is ready to wire in; the APP must still be enabled from scratch per `guides/marketing-cloud/mca-setup.md` (starts with the license/entitlement Slack-workflow request — human-in-the-loop).** |
| `marketing-cloud/mce-plus-setup.md` — MCE+ | — | not started (Step 3) |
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
- [ ] **DC modeling layer (next Phase 1 work):** DMOs are empty and IR has never run. To reach the fresh-SDO Phase 1 gate: run DLO→DMO ingestion so profile DMOs `count>0`, add match rules to the `IND1` ruleset and **PUBLISH** it, confirm unified profiles `>0`. Consider adding an Account IR ruleset. Then segments/CIs. Per `guides/data-cloud/data-cloud.md` + `identity-resolution.md`.
- [ ] **MCA APP from scratch (Phase 2) — NOT the data layer:** the MCA **data streams already exist** (14 MC-associated streams, ACTIVE, empty — ready to wire into the model; see progress table). What's missing is the **app layer**: no `MarketingCampaign`/`MarketingEmail`/`ScheduledCommunication` types, zero perm-set assignments, no Data Graph. Execute `guides/marketing-cloud/mca-setup.md` in full, starting with Step 1 (the license/entitlement Slack-workflow request — human submits the form). Enabling the app is a bare-org build; the stream plumbing does NOT need rebuilding.
- [x] **MCE+ Step 3 (Connect MC Engagement) — DONE 2026-07-11:** connection `1WMHp000000kIMkOAM` created + authed; all 3 BU arrays wired (ingestion/data-space/activation). ✅
- [ ] **🚩 MCE+ Steps 4–5 — MCE connector streams NOT created (the KNOWN ISSUE):** connection is fully configured but **0 `SalesforceMarketingCloud`-connector data streams exist** yet (stream list = 62 SalesforceDotCom + 10 IngestApi + 2 StreamingApp + 1 AwsS3 + 1 Connector = 76, none MC). Per `guides/marketing-cloud/mce-plus-setup.md` 🚩 KNOWN ISSUE, connection config ≠ streams flowing — creating/running them is UI-gated (Step 4 data kits / Step 5 Marketing Performance → "Go to Data Streams → New → Marketing Cloud"; no CLI install verb). Same wall that stalled `qbrix_sdo`. **Approach TBD** (UI-by-human / revive browser automation / attempt after MCA app enablement). Done-signal: MC-connector streams EXIST + ACTIVE (empty is fine).
- [ ] **MCE+ Steps 6–7 — DEFERRED (by design):** the MC-Subscriber-Key IR ruleset + personalization Data Graph fold into MCA's canonical IR + Data Graph during the later unified modeling pass — do NOT create parallel objects (the `qbrix_sdo` fragmentation anti-pattern).

## Audit note — 2026-07-10/11 (how Q-Brix state was determined)

Method that settled "did the Q-Brix run": the `xDO_Base_QBrix_Register__mdt` CMDT is the catalog of brix (129 rows here — a *catalog* of available brix, NOT a per-run status log), and in-org artifact/type existence proves what actually provisioned. Key lesson: **presence of a license, a perm-set definition, or a managed package is NOT proof a brix ran** — those are ambient in the base template. Proof = the feature's native sObject **types** exist (type-existence is permission-independent; `INVALID_TYPE: not supported` = TYPE-MISSING = never provisioned, which is different from access-denied and different from a type that exists but returns 0 rows). This corrected an earlier over-read that inferred "MCA done" from the MC managed package alone. Classify every object as TYPE-MISSING / EXISTS-EMPTY / EXISTS-WITH-ROWS.

**Runtime-tracking caveat (verified 2026-07-11):** the in-org Demo Boost runtime objects (`XDO_Tool_Tracking_Event__c` = 0 rows; `NXDO__Data_Tool_Status__c` shows only the 2026-07-07 base run; no `FlowInterview`/`ApexLog` since) did **NOT** capture the 2026-07-10 DC re-run, even though DC demonstrably provisioned that day (streams refreshed 2026-07-10, CI ran). So **these tracking objects are NOT a reliable "did DC enablement run?" gate** — the DC PostSpin path is async platform provisioning that bypasses the Q-Home Demo Boost queue (consistent with the programmatic-Q-Brix research: DC PostSpin runs via Demo Store / `cci flow run deploy_qbrix`, not the in-org Demo Boost MQ). **The reliable gate is `DataSpace` type-existence + `sf data360 data-stream list`**, which is what the audit used.

The 2026-07-11 baseline was produced by a 5-dimension parallel audit where **each dimension's findings were independently re-verified** by a second agent re-running the discriminating commands; all material claims confirmed (verdict: probe-confirmed on 4, probe-corrected on 1 — a cosmetic `SetupAuditTrail.CreatedBy` label, "Automated Process" not "autoproc").

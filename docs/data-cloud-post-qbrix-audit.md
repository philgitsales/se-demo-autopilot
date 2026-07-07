# Data Cloud — Post-Q-Brix Operational Audit

> **Org:** `qbrix_sdo` (`storm.87f555d72a0e6b@salesforce.com`)
> **Org ID:** `00DKa00000feW6HMAU`
> **Instance:** `https://storm-87f555d72a0e6b.my.salesforce.com`
> **Data Space:** `default` (ID `0vhKa000000ktrAIAQ`, Active)
> **CRM Connection:** `SalesforceDotCom_Home` (ID `0hMKa000000BSUjMAO`)
> **Audited (live):** 2026-07-05
> **What ran on this org:** Q-Brix Demo Boost + Marketing Cloud Advanced only. No manual setup. This is what a fresh SDO looks like straight after install.

---

## TL;DR

Q-Brix **plumbs Data Cloud end-to-end but leaves it dormant on customer data.** Every pipe is built — 75 data streams, 18 DLOs, 50 DMOs, active field mappings, an Identity Resolution ruleset scaffold — but the **core CRM objects have never been pulled in**, so the profile side of the model is empty.

The one manual action that platform requires (running the Salesforce connector streams from the UI) has not happened for the 26 streams that matter most, and the two depth items (Identity Resolution match rules, segments) are stubs or absent.

| Question you asked | Answer |
|---|---|
| Is data coming in / loaded via streams? | **Partially.** 49 of 75 streams have synced (~3,111 records total), but they are config/metadata objects. |
| How much? | **~3,111 records** — and **0 customer profiles.** No Accounts, Contacts, Leads, Opportunities, or Cases have landed. |
| Is CRM connected to Data Cloud? | **Yes.** `SalesforceDotCom_Home` connection is active; 75 streams are built on it. |
| Are streams connected to DMOs? | **Yes, mappings are ACTIVE** (Contact→Individual, Account→Account, Campaign→Campaign). Campaign data flows through to DMOs; profile DMOs are empty only because their streams never ran. |
| Any identity resolution? | **Scaffolded, not operational.** A ruleset (`IND1`) exists with reconciliation rules but **empty match rules**, `NEW` status, never run → **0 unified profiles.** |
| Current state of the install? | **Fully provisioned and wired, waiting on data.** Needs: run the 26 CRM streams (UI), add IR match rules + publish, build segments, create the MC activation target. |

---

## 1. Is data actually flowing? (Streams)

**75 streams, all `ACTIVE` status, all on the `SalesforceDotCom` connector, `SFDC_PACKAGE_KIT` type.**
"Active" here means *configured and enabled* — NOT *synced*. The real signal is `lastRunStatus`:

| lastRunStatus | Count | Meaning |
|---|---|---|
| `SUCCESS` | 49 | Has pulled data at least once |
| `NONE` | 26 | **Never run — no data pulled** |

Total records ingested across all streams: **~3,111.**

### The 26 streams that have NEVER run
These are the ones that matter for a demo — they include every core CRM profile and engagement object:

```
Account_Home            Contact_Home           Lead_Home
Opportunity_Home        OpportunityContactRole_Home
Case_Home               CaseHistory2_Home      EmailMessage_Home
User_Home               UserRole_Home          Group_Home / GroupMember_Home
AgentWork_Home          AgentWorkSkill_Home    UserServicePresence_Home
ServicePresenceStatus_Home   Skill_Home        BusinessHours_Home
Survey_Home + 7 Survey* streams
```

### What DID sync (the 49 successes) — mostly config/metadata, not customers
The synced records are marketing/config plumbing, not audience data:

| Stream | Records |
|---|---|
| CampaignMember_Home | 908 |
| FlowRecord_Home | 905 |
| FlowElement_c_Home | 258 |
| ContactPointEmail_Home | 225 |
| ContactPointPhone_Home | 225 |
| BulkMessage_c_Home | 179 |
| FlowVersion_c_Home / MarketingFlow_c_Home | 82 each |
| BulkEmailMessage_c_Home | 82 |
| Campaign_Home | 52 |
| WebsitePublication_c_Home | 36 |
| EmailContent_c / LpContent_c / SMSContent_c / WhatsAppContent_c / FormContent_c | 5–20 |
| EngagementChannelType, MessagingChannel, CommSubscription, etc. | 1–14 |

**Interpretation:** Q-Brix's data ingestion covers the *marketing content and flow scaffolding* (what emails/SMS/forms exist, campaign structure) but not the *people* (who to market to). The 908 CampaignMembers reference Contacts that aren't in Data Cloud yet.

---

## 2. CRM ↔ Data Cloud connection

**Connected.** The `SalesforceDotCom_Home` connection exists and is the source for all 75 streams. The connection object shows no error status. This is the standard SDO home-org connection — no external CRM connector (`SalesforceCRM` type returns 0, which is expected).

There is nothing to fix here. The connection is healthy; it's the per-stream *sync* that hasn't been triggered.

---

## 3. Are streams connected to DMOs? (Mappings)

**Yes — and this is the good news.** The DLO→DMO field mappings are in place and `ACTIVE`, so once data flows it will land in the standard model without additional mapping work.

Confirmed ACTIVE mappings:

| Source DLO | Target DMO | Status |
|---|---|---|
| `Contact_Home__dll` | `ssot__Individual__dlm` | ACTIVE |
| `Account_Home__dll` | `ssot__Account__dlm` | ACTIVE |
| `Campaign_Home__dll` | `ssot__Campaign__dlm` | ACTIVE |

**Model inventory:** 18 DLOs, 50 DMOs, all in the `default` data space.

### Proof the wiring works where data exists
Campaign objects synced AND flowed all the way to their DMOs:

| DMO | Rows |
|---|---|
| `ssot__Campaign__dlm` | **52** |
| `ssot__CampaignMember__dlm` | **908** |

### Where the model is empty (streams never ran)

| DMO | Rows | Why |
|---|---|---|
| `ssot__Individual__dlm` | **0** | `Contact_Home` stream never ran (DLO = 0) |
| `ssot__Account__dlm` | **0** | `Account_Home` stream never ran (DLO = 0) |
| `ssot__Lead__dlm` | **0** | `Lead_Home` stream never ran |
| `ssot__ContactPointEmail__dlm` | **0** | DLO has 225 rows but no active DMO mapping surfaced |
| `ssot__ContactPointPhone__dlm` | **0** | same pattern |
| `ssot__ContactPointAddress__dlm` | **0** | no source data |
| `ssot__Party__dlm` | **0** | no upstream profiles |

> **Note on Contact Points:** `ContactPointEmail_Home__dll` has 225 rows at the DLO level, but `ssot__ContactPointEmail__dlm` reads 0 and no mapping was returned for that source. This DLO→DMO link needs to be verified/created — it's required for Identity Resolution to have email/phone match keys. (Contact/Account mappings, by contrast, are confirmed ACTIVE.)

---

## 4. Identity Resolution

**New since the 2026-07-03 audit** (which reported a 404 / not configured). Q-Brix — or a later process — has now scaffolded a ruleset, but it is **not operational**:

| Field | Value |
|---|---|
| Label | `Individual Identity Resolution` |
| Ruleset ID | `1irKa0000008Pw0IAE` (rulesetId `IND1`) |
| Config type | `individual` |
| **Status** | **`NEW`** (never published, never run) |
| **Match rules** | **`[]` — EMPTY** |
| Reconciliation rules | 4 (Individual, ContactPointEmail, ContactPointPhone, ContactPointAddress — all `lastupdated`) |
| Runs automatically | `false` |
| Unified profiles (`UnifiedssotIndividualInd1__dlm`) | **0** |

**Interpretation:** The reconciliation scaffold and unified-DMO shells exist, but with **no match rules there is nothing to resolve on**, and with no source profile data there is nothing to resolve anyway. This is a placeholder, not a working identity graph.

To make it real: add match rules (Exact Email + Exact Phone per the pattern in `guides/data-cloud/data-cloud.md` Step 5), ensure ContactPointEmail/Phone DMOs are populated, then publish/run.

---

## 5. Segments, Calculated Insights, Activation

| Area | State |
|---|---|
| **Segments** | **0** — none created |
| **Calculated Insights** | **1** — `E360PushActiveUserCountV2` (ACTIVE, last run 2026-07-04, SUCCESS). Counts distinct devices with `APP_OPEN` in last 30 days from `ssot__DeviceApplicationEngagement__dlm` — which currently has **0 rows**, so it computes against empty data. This is a stock Demo Boost CI, not audience-relevant yet. |
| **Activation Targets** | **0** — no MC (or any) activation target exists |
| **Data Action Targets** | **0** |
| **Activation Platforms** | 10 available (Amazon Ads, etc. — from CDPAdvertising package), but none wired |
| **Search Indexes** | 0 |

---

## 6. What's missing to demo — prioritized

The install is a fully-built car with an empty fuel tank. In dependency order:

### Blocker 1 — Run the core CRM data streams (UI, ~30 min wait)
Nothing downstream works until profiles exist. The 26 `NONE` streams must be run from **Setup → Data Cloud → Data Streams → Run**. The SalesforceDotCom connector **cannot be triggered programmatically** (documented platform limitation — see `guides/data-cloud/data-cloud.md` Step 3). Priority streams: `Account_Home`, `Contact_Home`, `Lead_Home`, `Opportunity_Home`, `Case_Home`, `EmailMessage_Home`.
→ *Verify:* `ssot__Individual__dlm` and `ssot__Account__dlm` counts go from 0 to non-zero.

### Blocker 2 — Verify/create the ContactPoint DMO mappings
`ContactPointEmail_Home__dll` has 225 rows but the DMO is empty and no mapping surfaced. IR needs email/phone in the standard DMOs to have anything to match on.

### Blocker 3 — Finish Identity Resolution
Add match rules to ruleset `IND1` (Exact Email + Exact Phone), then publish + run. Currently 0 match rules → 0 unified profiles.

### Then — the depth layer (our automation's job)
4. **Segments** — build audience segments on the now-populated DMOs.
5. **MC Connect / Activation Target** — create the MC activation target (**must be done via UI** per known blocker) and establish DC→MCE flow.
6. **Demo-relevant Calculated Insights** — beyond the stock device-count CI.
7. **Industry customization** — the loaded data is industry-neutral (NTO-style); tailor for the demo vertical.

---

## 7. What changed vs. the 2026-07-03 baseline

| Item | 07-03 baseline | 07-05 live audit |
|---|---|---|
| Data streams | 75 configured | 75 configured, **49 synced / 26 never run** (new detail) |
| DMO data | "0 via API, maybe needs UI publish" | Confirmed: **Campaign 52 / CampaignMember 908 flow through; all profile DMOs = 0** because streams never ran (root cause found) |
| DLO→DMO mappings | not assessed | **ACTIVE** for Contact, Account, Campaign (new) |
| Identity Resolution | NOT configured (404) | **Ruleset `IND1` now exists** — but `NEW`, empty match rules, 0 profiles (changed) |
| Segments | 0 | 0 (confirmed) |
| Calculated Insights | 1 (E360, running) | 1 — confirmed running, but against empty source data (new nuance) |
| Activation targets | 0 | 0 (confirmed) |

**Net:** The 07-03 audit's conclusion ("Q-Brix does breadth, not depth") holds, but is now sharper: **Q-Brix also builds the full depth *scaffold* (mappings + IR ruleset shell) — it just never runs the data through it.** The single highest-leverage action is triggering the CRM stream syncs; almost everything else is blocked on that.

---

## Commands used (reproducible)

```bash
# Org + plugin
sf org display -o qbrix_sdo
sf data360 man

# Full diagnostic
node skills/data360-orchestrate/scripts/diagnose-org.mjs -o qbrix_sdo --json

# Stream sync state (the key check)
sf data360 data-stream list -o qbrix_sdo --json   # inspect lastRunStatus + totalRecords per stream

# DMO row counts (SQL, not SOQL — REST /ssot/query)
sf api request rest "/services/data/v64.0/ssot/query" -o qbrix_sdo --method POST \
  --body '{"sql": "SELECT COUNT(*) FROM ssot__Individual__dlm"}'

# DLO counts
sf data360 query sql -o qbrix_sdo --sql 'SELECT COUNT(*) as c FROM "ContactPointEmail_Home__dll"'

# Mappings
sf data360 dmo mapping-list -o qbrix_sdo --source Contact_Home__dll --target ssot__Individual__dlm

# Identity Resolution
sf api request rest "/services/data/v66.0/ssot/identity-resolutions/1irKa0000008Pw0IAE" -o qbrix_sdo
```

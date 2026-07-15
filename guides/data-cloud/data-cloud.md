# Setup Guide: Data Cloud (Salesforce CRM → Unified Profiles → Segments)

> **What this does**: Ingests CRM data into Data Cloud, harmonizes it into unified profiles,
> and creates targetable segments. These segments can then be activated to Marketing Cloud
> (see `data-cloud-to-marketing-cloud.md`) or other destinations.
>
> **This is org-agnostic procedure.** Whether a *given* org has completed these steps — and the
> concrete IDs/counts it produced — lives in `org-state/<alias>.md`, never here. Each step ends
> with a read-only VERIFY block: run it against your org and confirm the **shape of success**
> (status `PUBLISHED`, `count > 0`), then record the actual value in org-state.

---

## Overview

```
CRM Objects → Data Streams → DLOs → DMO Mappings → Identity Resolution → Unified Profiles → Segments → Calculated Insights
     (1)          (2)         (3)        (4)               (5)                (6)              (7)            (7b)
```

The pipeline has 7 steps. Most are programmatic, but data stream sync requires one UI click.

**Related guides:**
- [identity-resolution.md](identity-resolution.md) — Deep dive on IDR setup, match rules, troubleshooting
- [calculated-insights.md](calculated-insights.md) — Deep dive on CI creation and SQL patterns
- [data-cloud-to-marketing-cloud.md](data-cloud-to-marketing-cloud.md) — Activating segments to MC

---

## Prerequisites

- Salesforce org with Data Cloud enabled and provisioned
- `sf` CLI authenticated to the org (`sf org display -o <alias>`)
- `sf data360` community plugin installed (`sf data360 man` to verify)
- CRM data to ingest (Accounts, Contacts, or custom objects with records)

### Verify readiness:
```bash
# Plugin installed?
sf data360 man

# Org accessible?
sf org display -o <org_alias>

# Data Cloud provisioned? (run full diagnostic)
node skills/data360-orchestrate/scripts/diagnose-org.mjs -o <org_alias> --json
```

---

## Step 1: Load CRM Source Data (API — programmatic)

**What**: Ensure your CRM has data to ingest. Data Cloud pulls FROM CRM objects.

### Option A: Use existing standard objects (Account, Contact, Lead, Opportunity)
If the SDO already has records in standard objects, skip to Step 2.

### Option B: Create a custom object with sample data

```bash
# Create the custom object (example: ContactProfile__c)
sf api request rest "/services/data/v64.0/tooling/sobjects/CustomObject" -o <org> --method POST --body '{
  "FullName": "ContactProfile__c",
  "Label": "Contact Profile",
  "PluralLabel": "Contact Profiles",
  "DeploymentStatus": "Deployed",
  "SharingModel": "ReadWrite",
  "NameField": {"type": "AutoNumber", "label": "Profile ID"}
}'

# Create fields (repeat for each field)
sf api request rest "/services/data/v64.0/tooling/sobjects/CustomField" -o <org> --method POST --body '{
  "FullName": "ContactProfile__c.Email__c",
  "Metadata": {"type": "Email", "label": "Email", "required": false}
}'

# Bulk load data (CSV → Bulk API 2.0)
sf data import bulk -o <org> -f data.csv -s ContactProfile__c
```

### Option C: Use Bulk API 2.0 directly
```bash
# Create job
sf api request rest "/services/data/v64.0/jobs/ingest" -o <org> --method POST --body '{
  "object": "ContactProfile__c",
  "operation": "insert",
  "contentType": "CSV"
}'

# Upload CSV data to the job
# Close job to process
```

### Grant Field Level Security (if custom object):
```bash
# Find the admin profile's permission set ID
sf data query -q "SELECT Id FROM PermissionSet WHERE Profile.Name = 'System Administrator' AND IsOwnedByProfile = true" -o <org> --json

# Grant FLS for each field
sf api request rest "/services/data/v64.0/sobjects/FieldPermissions" -o <org> --method POST --body '{
  "ParentId": "<PERMISSION_SET_ID>",
  "SobjectType": "ContactProfile__c",
  "Field": "ContactProfile__c.Email__c",
  "PermissionsRead": true,
  "PermissionsEdit": true
}'
```

### How to verify:
```bash
sf data query -q "SELECT COUNT() FROM ContactProfile__c" -o <org> --json
```

---

## Step 2: Create Data Streams (API — programmatic)

**What**: Data streams pull data from CRM objects into Data Lake Objects (DLOs).

### From existing CRM object:
```bash
sf data360 data-stream create-from-object -o <org> --object ContactProfile__c --connection SalesforceDotCom_Home 2>/dev/null
```

### From JSON definition (more control):
```bash
sf data360 data-stream create -o <org> -f stream-definition.json 2>/dev/null
```

### Stream definition template:
```json
{
  "name": "ContactProfile",
  "label": "Contact Profile",
  "datasource": "SalesforceDotCom_Home",
  "datastreamType": "CONNECTORSFRAMEWORK",
  "connectorInfo": {
    "connectorType": "SalesforceDotCom",
    "connectorDetails": {
      "name": "SalesforceDotCom_Home",
      "sourceObject": "ContactProfile__c"
    }
  },
  "dataLakeObjectInfo": {
    "label": "Contact Profile",
    "name": "ContactProfile__dll",
    "category": "Profile",
    "dataspaceInfo": [{"name": "Default"}],
    "dataLakeFieldInputRepresentations": [
      {"name": "Id", "label": "Record ID", "dataType": "Text", "isPrimaryKey": true},
      {"name": "Email_c", "label": "Email", "dataType": "Text", "isPrimaryKey": false},
      {"name": "FirstName_c", "label": "First Name", "dataType": "Text", "isPrimaryKey": false},
      {"name": "LastName_c", "label": "Last Name", "dataType": "Text", "isPrimaryKey": false}
    ]
  },
  "sourceFields": [
    {"name": "Id", "dataType": "Text"},
    {"name": "Email__c", "dataType": "Text"},
    {"name": "FirstName__c", "dataType": "Text"},
    {"name": "LastName__c", "dataType": "Text"}
  ],
  "mappings": [],
  "refreshConfig": {
    "isAccelerationEnabled": true,
    "refreshMode": "UPSERT",
    "frequency": {"frequencyType": "HOURLY"}
  }
}
```

### Stream categories:
| Category | Use for | Requirement |
|----------|---------|-------------|
| `Profile` | Person/entity records (Contacts, Accounts) | Primary key |
| `Engagement` | Time-based events (clicks, purchases) | Primary key + event time |
| `Other` | Reference/config data | Primary key |

### How to verify:
```bash
sf data360 data-stream list -o <org> 2>/dev/null
```

### Pitfalls:
- DLO field names transform `__c` → `_c` (double underscore becomes single)
- Stream creation succeeds but data won't flow until Step 3 (manual sync)
- The `SalesforceDotCom_Home` connection name is standard in SDOs — verify with `sf data360 connection list -o <org> --connector-type SalesforceDotCom 2>/dev/null`

---

## Step 3: Trigger Data Stream Sync (AGENT-EXECUTABLE via CLI — no UI, no human)

> **The preferred path is now fully programmatic: flip the stream's `RefreshFrequency` off `NONE` and let the platform's own scheduler run it — zero UI clicks, zero human action.** On a freshly Q-Brix'd SDO expect a couple dozen dormant CRM pull streams sitting at `RefreshFrequency=NONE` / `ImportRunStatus=NONE` (fresh SDOs ship periodic refresh OFF to save credits). Per-org stream counts and result numbers go in `org-state/<alias>.md`; the method below is identical on any org.

**The immediate-*run* trigger is hard-blocked; the *schedule* is not.** The SalesforceDotCom connector rejects on-demand runs:
```
"Connector type SalesforceDotCom is not allowed to run in non-interactive mode"
```
This is a **by-design server-side policy on the run action** (`POST /ssot/data-streams/<name>/actions/run`) — confirmed dead ends, don't re-test: `sf data360 data-stream run`, that REST endpoint, an Apex callout, and the `ssot` `refreshConfig` PATCH. The on-demand-run-via-API fix is unshipped future work. **BUT** the block guards only the manual-run trigger — it does **not** guard *schedule configuration*. Setting a refresh schedule on the `DataStream` sObject turns on the platform's own scheduler, which then syncs the stream in batch mode without ever calling the blocked action. This is how an agent hydrates CRM streams with no browser at all.

### Method A — programmatic schedule (PREFERRED — no UI, no human)

On a fresh SDO the IDs/counts differ but every step is identical.

**① Find which streams need running** — the signal is `ImportRunStatus` (NOT the always-`ACTIVE` status field, and NOT `RefreshFrequency`). `DataStream` is a queryable standard object:
```bash
sf data query -o <org> -q "SELECT Id, Name, RefreshFrequency, RefreshMode, ImportRunStatus, LastRefreshDate FROM DataStream WHERE ImportRunStatus='NONE' ORDER BY Name" --json
# IDs look like 1dsKa000000D1pVIAS. RefreshFrequency=NONE → no schedule set; ImportRunStatus=NONE → never synced.
```

**② Set a short-interval schedule** on each stream you want to hydrate. `RefreshFrequency` and `RefreshMode` are updateable picklists; `ImportRunStatus`/`LastRefreshDate` are platform-set (read-only). Use a short interval so the first cycle fires within minutes and you can reset quickly:
```bash
sf data update record -s DataStream -i <streamId> -o <org> -v "RefreshFrequency=MINUTES_15"
# RefreshMode is already UPSERT on fresh CRM streams — leave it. Against an empty DLO, UPSERT loads every
# record as new (equivalent to the UI's "Full Refresh" for a first sync). Valid RefreshFrequency values:
# MINUTES_5, MINUTES_15, MINUTES_30, HOURLY, EVERY_4_HOURS, EVERY_12_HOURS, DAILY, WEEKLY, MONTHLY (NONE = off).
```

**③ Wait for the platform scheduler to fire** (~5–10 min for the first cycle), polling read-only until `ImportRunStatus` moves off `NONE`:
```bash
sf data query -o <org> -q "SELECT Name, ImportRunStatus, LastRefreshDate FROM DataStream WHERE Id='<streamId>'" --json
# NONE → SUCCESS (a stream may pass briefly through PENDING / IN_PROGRESS / EXTRACTING). FAILURE / ERROR = investigate.
```

**④ RESET the schedule to `NONE` once one cycle has landed** — CRITICAL. A live `MINUTES_15` schedule re-runs every 15 min and keeps spending Data Cloud credits. For one-time demo hydration you want exactly one cycle, so turn it back off the moment `ImportRunStatus=SUCCESS`:
```bash
sf data update record -s DataStream -i <streamId> -o <org> -v "RefreshFrequency=NONE"
# Then verify ALL targeted streams read RefreshFrequency=NONE — that is what stops ongoing credit spend.
```

> **Credit note:** each refresh cycle consumes Data Cloud credits (same cost as a manual UI run). The **set → let-one-cycle-land → reset-to-`NONE`** pattern bounds it to a single cycle per stream. Get explicit go-ahead before running, and never leave a demo stream on a live schedule.
>
> **Canary first when doing many streams:** schedule ONE stream, confirm the write persists and a cycle actually fires + hydrates its DMOs, then batch the rest. This de-risks the write and caps credit exposure if anything is off.

### Method B — browser UI (FALLBACK — only if Method A is ever blocked)

Use this only if the sObject schedule write is rejected in some future org. On a fresh SDO the numbers/IDs differ but every step is identical. The general browser techniques used here (frontdoor auth, record-ID navigation, a11y-tree clicking) are documented once in **`reference/browser-automation-tips.md`** — this section is the worked Data-Cloud application of them. Get the stream IDs from Method A ① first.

**③ Authenticate the browser (THE KEY TRICK).** The `browser` MCP is NOT logged into the org — navigating to a Lightning URL just bounces to the login screen. Bridge the CLI's existing auth into the browser with a frontdoor URL:
```bash
sf org open -o <org> --path "/lightning/o/DataStream/home" --url-only
# → https://<instance>/secur/frontdoor.jsp?otp=<token>&startURL=%2Flightning%2Fo%2FDataStream%2Fhome&cshc=...
```
`browser_navigate` (tab_id `research`) to that **entire frontdoor URL**. It plants the session cookie and lands you authenticated on the Data Streams tab. **After this one navigation, you can go directly to `https://<instance>.lightning.force.com/...` URLs for the whole session** — no need to re-mint a token per page.

**④ Find the right URL — don't guess.** The correct location is the standard object `DataStream`:
- List view: `/lightning/o/DataStream/home`
- Stream detail: `/lightning/r/DataStream/<Id>/view`  ← this is where the Run button lives

  Wrong guesses that cost time (avoid): `/lightning/setup/CdpDataStreams/home` → **404**; `/lightning/n/Datastream` → **redirects to Home**. If ever unsure of a tab's URL, query it: `SELECT Name, Label FROM TabDefinition WHERE Label LIKE '%Data Stream%'` → returns `standard-DataStream`. (The Data Cloud app itself is `Audience360` in the App Launcher.)

**⑤ Run each stream** with this exact click sequence. Drive by the **a11y tree** (node-ID clicks), not screenshots — the viewport can render narrow but node clicks work regardless, and screenshots are large:
1. `browser_navigate` → `/lightning/r/DataStream/<Id>/view`
2. `browser_wait` ~10s. *(A "Timeout waiting for DOM ready" message is harmless here — the page is usually up; just proceed and confirm at the next step.)*
3. `browser_a11y_tree` preset=`interactive`, query=`Refresh Now` → returns the ONE page-level **Refresh Now** button → `browser_click` it
4. `browser_wait` ~3s (modal opens)
5. `browser_a11y_tree` preset=`interactive`, query=`(Full Refresh|Refresh Now)` → returns 2 nodes: the **Full Refresh** radio + the modal's **Refresh Now** button
6. `browser_click` the **Full Refresh** radio → then `browser_click` the modal **Refresh Now** button → submits (status → `PENDING`)

> **Critical gotchas:**
> - **Node IDs change on every page load.** Re-query the a11y tree for each stream — never reuse an ID across pages.
> - **Full vs Incremental:** use **Full Refresh** for a first-ever sync (empty DLO — delete+insert all). Use **Incremental** for routine re-syncs later (insert new + update existing).
> - **This is repetitive but fast** — ~6 tool calls per stream, ~15 min for all 26. Just power through them one at a time; there is no working bulk "refresh all" in this release.
> - A `tools-*` **subagent cannot help** — those agent types don't have the `browser` MCP. Do it in the main session yourself.
> - **The page-level `Refresh Now` button flickers in/out of the a11y tree** on the DataStream Lightning record page — a re-render timing quirk, not an auth/permission block. Symptom: `browser_wait --selector "Refresh Now"` returns *Found*, yet `browser_a11y_tree query="Refresh Now"` returns 0 nodes and `browser_click` reports *Not found* moments later. On the record-detail page the record-action bar also frequently collapses its buttons into TWO generic **`More`** overflows (highlights-panel + feed), neither of which is the record action menu — so the detail-page path can be unreliable end-to-end. Verify the run actually started via the API (`lastRunStatus` → `PENDING`/`RUNNING`), not the UI — a failed/no-op click leaves it at `NONE`.
> - **PREFER the list-view row-action menu over the record-detail button — it's markedly more stable.** From `/lightning/o/DataStream/home`, each row has a **`Show Actions`** caret button (one per row, e.g. `role=button name="Show Actions"` inside the row's last `gridcell`). Click it → a stable `role=menu` opens containing a `role=menuitem name="Refresh Now"` (alongside Add Source Fields / Edit Data Stream / Delete Data Stream / etc.). This menu does NOT flicker the way the detail-page button does. Click the `Refresh Now` menuitem → the Full/Incremental refresh modal follows. Gotchas on this path: (1) the list defaults to **"Recently Viewed"** and **re-sorts on every reload** — locate the target row by its accessible name (`Select item <Stream>_Home`) rather than a fixed position, and note Recently-Viewed may not list every stream (switch to the **All** list view if a stream is missing); (2) after clicking the menuitem, `browser_wait` ~3s and re-query for the modal (`Full Refresh|Incremental|Refresh Now|Cancel`) before asserting it opened — the menuitem node detaches once clicked, so a stale re-read of it does NOT confirm the click landed. Always confirm via API `lastRunStatus`, never by UI appearance.

### How to verify:
```bash
# 1. Every stream should be off NONE (expect SUCCESS, a few briefly PENDING):
sf data360 data-stream list -o <org> --json 2>/dev/null | python3 -c "
import json,sys,collections
d=json.load(sys.stdin); rows=d.get('result',d)
if isinstance(rows,dict): rows=rows.get('data',[])
print(dict(collections.Counter(r.get('lastRunStatus') for r in rows)))"

# 2. Profile DMOs should be populated (REST /ssot/query — SQL, not SOQL, no table quotes needed):
for t in ssot__Individual__dlm ssot__Account__dlm ssot__Lead__dlm ssot__ContactPointEmail__dlm; do
  sf api request rest "/services/data/v64.0/ssot/query" -o <org> --method POST \
    --body "{\"sql\": \"SELECT COUNT(*) FROM $t\"}" 2>/dev/null \
    | python3 -c "import json,sys;print('$t',list(json.load(sys.stdin)['data'][0].values())[0])"
done
```

**Expected shape of success:** after running the dormant streams, every stream is off `NONE` (mostly `SUCCESS`, a few briefly `PENDING`) and the profile DMOs go from 0 to populated — Individual, Account, Lead, ContactPointEmail, ContactPointPhone, ContactPointAddress all `> 0`. Note that both Contact and Lead map into `ssot__Individual__dlm`, so Individual ≈ Contact + Lead counts. Contact-point DMOs populate automatically on sync — no separate mapping step needed. Record the actual per-DMO counts in `org-state/<alias>.md`.

> **Empty DMO ≠ missing mapping — check `lastRunStatus` first.** If a profile DMO reads `0` after a
> sync, the usual cause is that its **source pull stream never ran** (`lastRunStatus=NONE`), not a
> mapping gap. Classic case: `Account` and `ContactPointAddress` sit at `0` because
> `Account_Home` / `Contact_Home` / `Lead_Home` are dormant — the mappings exist, the data just
> hasn't been pulled. Confirm the mapping layer (`sf data360 dmo mapping-list` or the
> `/ssot/data-model-object-mappings?dmoDeveloperName=…` endpoint) before concluding a DMO lacks a source.

### Pitfalls:
- After creating a NEW stream you must run it via this browser flow — it won't auto-sync.
- SDO "standard" streams look done (`status: ACTIVE`) but are often never synced — always check `lastRunStatus`, and expect ~26 in `NONE` on a fresh Q-Brix'd SDO.
- Counts propagate DLO → DMO in seconds-to-minutes; large history objects (e.g. CaseHistory2 ≈ 9,467 rows) and a couple streams may sit `PENDING` a few minutes. Re-poll rather than assuming failure.
- If a stream shows `SUCCESS` with `records=0`, that's fine when the source object is genuinely empty (e.g. some Survey objects).

---

## Step 4: Configure DMO Mappings (usually pre-configured in SDOs)

**What**: Maps DLO fields to standard Data Model Objects (DMOs). Two sources populate the mapping layer, and **neither is a manual step you normally perform:**
- **Q-Brix** pre-configures the standard CRM mappings (Contact → Individual, Account → Account, etc.).
- **An MCE+ connector-bundle deploy** lands its `sfmc_*` DLOs in the **canonical** `ssot__*` DMOs on deploy — no separate mapping configuration is required for MCE+ sources (observed behavior; verify, don't assume).

The mapping layer therefore stays unified whether the org is CRM-only or CRM + MCE+. See
`guides/data-cloud/data-model.md` for the full source→DMO map. You only create mappings by hand for
genuinely new/custom sources.

### Check existing mappings:
```bash
sf data360 dmo list -o <org> 2>/dev/null
sf data360 dmo mapping-list -o <org> --source Contact_Home__dll --target ssot__Individual__dlm 2>/dev/null
```

### If you need to create custom mappings:
```bash
sf data360 dmo mapping-create -o <org> -f mapping.json 2>/dev/null
```

### Standard DMO mapping (Contact → Individual):
| CRM Field | DLO Field | DMO Field |
|-----------|-----------|-----------|
| Id | Id | ssot__ExternalRecordId__c |
| FirstName | FirstName | ssot__FirstName__c |
| LastName | LastName | ssot__LastName__c |
| Email | Email | (goes to ContactPointEmail DMO) |
| Title | Title | ssot__TitleName__c |

### How to verify:
```bash
# After sync completes, query the DMO directly
sf data360 query sql -o <org> --sql 'SELECT * FROM "ssot__Individual__dlm" LIMIT 5' 2>/dev/null
```

### Pitfalls:
- Not all DLO fields map to DMO fields — some need custom field creation on the DMO
- SDOs typically have standard mappings pre-built; check before creating duplicates
- Custom DMOs (e.g., ContactProfile__dlm) exist but may not be segmentable even if marked as such

---

## Step 5: Identity Resolution (API — fully programmatic)

**What**: Links records from multiple sources into unified profiles. Creates a unified identity graph that powers accurate segments and activations.

> ⚠️ **If MCA is (or will be) enabled on this org, do NOT publish an IR ruleset here.** MCA
> establishes the org's **canonical** Identity Resolution ruleset (see `guides/MASTER-SETUP.md`
> Phase 2). Publishing a DC-native ruleset during Phase 1 mints a **parallel** ruleset and fragments
> unified identity — the identity-fragmentation anti-pattern. You may *define* match rules here, but leave
> publishing to the single canonical MCA pass. Confirm MCA status (Setup → Marketing Cloud → Basic
> Settings) before proceeding; if MCA is in play, coordinate the publish into that one pass.

> **Full deep-dive**: See [identity-resolution.md](identity-resolution.md) for match types, reconciliation options, and troubleshooting.

### Check if IR is already configured:
```bash
sf api request rest "/services/data/v66.0/ssot/identity-resolutions" -o <org> 2>/dev/null
# Empty "identityResolutions": [] means none configured yet
```

### Create an IR ruleset (USE REST API — NOT the CLI):

**WARNING**: `sf data360 identity-resolution create` has a bug where it uses `${suffix}` as a literal string in the rulesetId. Use the REST API directly.

```bash
sf api request rest "/services/data/v66.0/ssot/identity-resolutions" -o <org> --method POST --body '{
  "label": "Main",
  "description": "Primary identity resolution - email and phone matching",
  "configurationType": "individual",
  "doesRunAutomatically": true,
  "matchRules": [
    {
      "label": "Exact Email",
      "criteria": [{
        "entityName": "ssot__ContactPointEmail__dlm",
        "fieldName": "ssot__EmailAddress__c",
        "matchMethodType": "exactnormalized",
        "caseSensitiveMatch": false,
        "shouldMatchOnBlank": false
      }]
    },
    {
      "label": "Exact Phone",
      "criteria": [{
        "entityName": "ssot__ContactPointPhone__dlm",
        "fieldName": "ssot__FormattedE164PhoneNumber__c",
        "matchMethodType": "exactnormalized",
        "caseSensitiveMatch": false,
        "shouldMatchOnBlank": false
      }]
    }
  ],
  "reconciliationRules": [{
    "entityName": "ssot__Individual__dlm",
    "ruleType": "lastupdated",
    "shouldIgnoreEmptyValue": true,
    "sources": [],
    "fields": []
  }]
}' 2>/dev/null
```

**What happens automatically after creation:**
1. System runs IDR immediately (status goes PUBLISHING → PUBLISHED)
2. Creates unified DMOs: `UnifiedIndividual__dlm`, `UnifiedContactPointEmail__dlm`, etc.
3. Creates identity link DMOs: `IndividualIdentityLink__dlm`, etc.
4. Auto-adds reconciliation rules for ALL mapped contact point DMOs (even if you only specify Individual)

### Run IR manually (if `doesRunAutomatically` is false, or to force a re-run):
```bash
sf data360 identity-resolution run -o <org> --name Main
# Output: "Identity resolution job started."
```

### Update the ruleset (add/change match rules):
```bash
# MUST use PATCH, NOT PUT. MUST NOT include configurationType.
sf api request rest "/services/data/v66.0/ssot/identity-resolutions/<RULESET_ID>" -o <org> --method PATCH --body '{
  "label": "Main",
  "description": "Updated description",
  "doesRunAutomatically": true,
  "matchRules": [...],
  "reconciliationRules": [...]
}' 2>/dev/null
```

### How to verify:
```bash
# Check ruleset status and stats
sf api request rest "/services/data/v66.0/ssot/identity-resolutions/<RULESET_ID>" -o <org> 2>/dev/null
# Look for: rulesetStatus=PUBLISHED, lastJobStatus=SUCCESS, totalUnifiedProfiles > 0

# Query unified profiles
sf api request rest "/services/data/v64.0/ssot/query" -o <org> --method POST --body '{"sql": "SELECT COUNT(*) FROM UnifiedIndividual__dlm"}' 2>/dev/null

# Check identity links (source → unified mapping)
sf api request rest "/services/data/v64.0/ssot/query" -o <org> --method POST --body '{"sql": "SELECT SourceRecordId__c, UnifiedRecordId__c FROM IndividualIdentityLink__dlm LIMIT 5"}' 2>/dev/null
```

### Match Method Types:
| Type | Best for | Example |
|------|----------|---------|
| `exact` | IDs, codes | Exact character match |
| `exactnormalized` | Email, phone | Lowercase + trim whitespace first |
| `fuzzy` | Names with typos | Levenshtein-like tolerance |
| `normalized` | Names, addresses | Applies transformation rules |

### Pitfalls:
- **DO NOT use `sf data360 identity-resolution create`** — has `${suffix}` bug. Use REST API.
- **PATCH rejects `configurationType`** — omit it from update payloads
- **GET by name doesn't work** — must use the ruleset record ID (a `1ir…`-prefixed ID; your org's value is in `org-state/<alias>.md`, or list rulesets to find it)
- **Use `--body "@/path/file.json"`, NOT `--file`** — `sf api request rest --file` errors with `No 'mode' found in 'body' entry` (it expects a full request-definition wrapper). For a raw JSON body, write it to a file and pass `--body "@file"`. Avoids all shell-escaping pain with big match-rule payloads.
- **Phone match rules ONLY work on `ssot__FormattedE164PhoneNumber__c`** — a rule on `ssot__TelephoneNumber__c` (or other phone fields) fails with `INVALID_INPUT: Match method type 'EXACT_NORMALIZED' is not allowed to use for the field`, even if that field has MORE data populated. Always use the E164 field for phone matching; records without an E164 value simply match via email instead.
- **PATCH auto-publishes** — on a `NEW` ruleset, adding match rules via PATCH flips it `NEW → PUBLISHING → PUBLISHED` with no separate publish call, and (if `doesRunAutomatically: true`) starts the identity job immediately. The first-ever job typically populates unified profiles in ~1 min at demo-data scale.
- IR requires ContactPointEmail (or Phone/Address) data mapped with `PartyId` → Individual relationship
- If no contact point data exists, skip IDR — segments still work on non-unified DMOs
- Consolidation DOES happen with real demo data: overlapping email/phone across source records merges them into fewer unified profiles (unified count < source count). 0% consolidation is only expected with genuinely single-source, dup-free data. Record your org's source→unified numbers in `org-state/<alias>.md`.
- With `doesRunAutomatically: true`, IDR re-runs after each data ingestion

---

## Step 6: Create Segments (API — programmatic)

**What**: Defines audiences based on DMO data. Segments are what get activated to downstream platforms.

### Create a segment:
```bash
sf data360 segment create -o <org> -f segment.json --api-version 64.0 2>/dev/null
```

### Segment definition template:
```json
{
  "displayName": "High Value Accounts",
  "developerName": "High_Value_Accounts",
  "segmentType": "Dbt",
  "includeDbt": {
    "models": {
      "models": [
        {
          "name": "HighValueAccounts",
          "sql": "SELECT ssot__Account__dlm.ssot__Id__c, ssot__Account__dlm.KQ_Id__c FROM ssot__Account__dlm WHERE ssot__Account__dlm.ssot__AnnualRevenueAmount__c > 10000000"
        }
      ]
    }
  }
}
```
> **⚠️ Use FULLY-QUALIFIED table names in the SQL — NEVER a table alias.** `SELECT a.ssot__Id__c ... FROM ssot__Account__dlm a` fails with `Error - Need api name of DMO`: the server parses the target DMO out of the fully-qualified table name, and an alias defeats that parser. Always write `ssot__Account__dlm.ssot__Id__c`, not `a.ssot__Id__c`.
> **Do NOT add `dataSpace` or `segmentOnApiName` to the CREATE body** — those fields appear only in the GET response; adding them throws `Unrecognized field`. Base fields only (proven working shape: the plugin's own test fixtures at `~/.sf-community-tools/datacloud/sf-cli-plugin-data360/test/workshop/definitions/`).

### Publish the segment:
```bash
sf data360 segment publish -o <org> --name High_Value_Accounts 2>/dev/null
```

### Check member count:
```bash
sf data360 segment count -o <org> --name High_Value_Accounts 2>/dev/null
```

### How to verify:
```bash
sf data360 segment list -o <org> 2>/dev/null
sf api request rest "/services/data/v64.0/ssot/segments" -o <org> 2>/dev/null
```

### Critical rules for segment SQL:
- **MUST include the Key Qualifier field** (`KQ_Id__c`) in SELECT alongside the primary key (`ssot__Id__c`)
- **Only PROFILE category DMOs** that are `isSegmentable: true` can be segmented
- **NO JOINs** — segment SQL can only reference the single `segmentOn` DMO
- **NO subqueries** referencing other DMOs
- **Only standard DMOs work** (`ssot__Account__dlm`, `ssot__Individual__dlm`) — custom DMOs return "Object not found"
- **Column names must match materialized columns**, not the full DMO schema. Discover with:
  ```bash
  sf data360 query sql -o <org> --sql 'SELECT * FROM "ssot__Individual__dlm" LIMIT 1' 2>/dev/null
  ```
- **Must use `--api-version 64.0`** — segment creation fails on some versions without this

### Pitfalls:
- **`Need api name of DMO`** = SQL uses a table alias. Use fully-qualified `DMO.column` names (see template warning above). This is the #1 segment-create failure.
- **After create, segment is `PROCESSING` for ~30s** — `publish` fails with `Illegal Segment state: PROCESSING. Segment must be in ACTIVE state` until it flips to `ACTIVE`. Poll `segment list` first, then publish. (Not an error — just timing.)
- **`segmentStatus: ACTIVE` + `publishStatus: PUBLISHING` is fine** — `lastSegmentMemberCount` resolves within ~20s even while the membership table finishes materializing. (Member counts for the segments a given org has built are recorded in `org-state/<alias>.md`.)
- Segments will show 0 members if the underlying DMO has no data (Step 3 not done)
- Publishing is often asynchronous — wait and re-check count
- `segment members` returns opaque IDs; use SQL joins for human-readable details

---

## Step 7 (Optional): Calculated Insights (API — fully programmatic)

**What**: Computed metrics aggregated from DMO data. Think materialized SQL views that produce per-entity scores, counts, or sums.

> **Full deep-dive**: See [calculated-insights.md](calculated-insights.md) for examples, SQL patterns, and troubleshooting.

### Create a Calculated Insight:
```bash
sf api request rest "/services/data/v66.0/ssot/calculated-insights" -o <org> --method POST --body '{
  "apiName": "Web_Engagement_Score",
  "displayName": "Web Engagement Score",
  "description": "Counts web activities per contact",
  "definitionType": "CALCULATED_METRIC",
  "expression": "SELECT WebActivity_Home__dlm.RelatedContact_c_c__c AS contact_id__c, COUNT(WebActivity_Home__dlm.Id_c__c) AS visit_count__c FROM WebActivity_Home__dlm GROUP BY WebActivity_Home__dlm.RelatedContact_c_c__c",
  "publishScheduleInterval": "0"
}' 2>/dev/null
```

### Run it:
```bash
sf data360 calculated-insight run -o <org> --name Web_Engagement_Score__cio
```

### Query results:
```bash
sf api request rest "/services/data/v64.0/ssot/query" -o <org> --method POST --body '{"sql": "SELECT * FROM Web_Engagement_Score__cio LIMIT 10"}' 2>/dev/null
```

### Critical rules:
- `publishScheduleInterval` is REQUIRED — use `"0"` for on-demand (avoids the broken schedule start date field)
- Column aliases MUST end in `__c` (e.g., `visit_count__c`)
- System auto-appends `__cio` suffix to the apiName
- The CLI `run` command requires the full name with `__cio` suffix
- JOINs ARE supported in CI expressions (unlike segment SQL)

### Pitfalls:
- Scheduled CIs (`publishScheduleInterval` > 0) cannot be created via API — the schedule start date field name is undocumented
- Results take 1-5 minutes to materialize after running
- Empty results after run = still processing, wait and retry query

---

## DMO Column Reference

Segment and CI SQL can only reference **materialized** columns, and must SELECT the primary key
plus its Key Qualifier (`ssot__Id__c` + `KQ_Id__c`). The standard `ssot__Individual__dlm` and
`ssot__Account__dlm` column lists — plus the "discover columns on any DMO" recipe — live in
**`reference/dmo-column-reference.md`** (they're the same across orgs, so they're reference, not
procedure). Quick discovery when you need it mid-flow:

```bash
# REST API (most reliable; no table quotes needed) — "metadata" key shows real columns + types
sf api request rest "/services/data/v64.0/ssot/query" -o <org> --method POST \
  --body '{"sql": "SELECT * FROM <dmo_name> LIMIT 1"}' 2>/dev/null
```

---

## Discovering Key IDs (per org)

Every org has its own Data Cloud IDs. Run these to find yours:

```bash
# Data Space ID
sf data query -q "SELECT Id, DeveloperName FROM DataSpace" -o <org> --json 2>/dev/null

# CRM Connection name (usually "SalesforceDotCom_Home" in SDOs)
sf data360 connection list -o <org> --connector-type SalesforceDotCom 2>/dev/null

# Admin Permission Set ID (for FLS grants)
sf data query -q "SELECT Id FROM PermissionSet WHERE Profile.Name = 'System Administrator' AND IsOwnedByProfile = true" -o <org> --json 2>/dev/null

# Existing segments
sf api request rest "/services/data/v64.0/ssot/segments" -o <org> 2>/dev/null
```

### Where the concrete values for *your* org live

Every value the discovery commands above return — Data Space ID, CRM connection name, admin
permission-set ID, IR ruleset ID + status + unified-profile count, per-DMO record counts,
Calculated Insight names + row counts — is **org-state**, not procedure. Run the commands,
then record the results in **`org-state/<alias>.md`** under the Data Cloud section. That file
is where this org's recorded values live (advisory); the **org itself is the source of truth**,
and this guide only tells you how to (re-)derive it. Never copy another org's numbers — re-run
the VERIFY blocks instead.

---

## Troubleshooting

| Error | Cause | Fix |
|-------|-------|-----|
| `"Connector type SalesforceDotCom is not allowed to run in non-interactive mode"` | Hit the on-demand **run** action (`POST .../actions/run`) on an SFDC stream — that trigger is hard-blocked | **Not a dead end.** The block guards only the manual-run trigger, not schedule config. Use **Step 3 Method A** — set `RefreshFrequency` off `NONE` and let the platform scheduler sync it (no UI). Method B (browser) is the fallback. |
| `"Object not found"` in segment SQL | Using a custom DMO or wrong table name | Use only standard DMOs (`ssot__Account__dlm`, `ssot__Individual__dlm`) |
| `Ruleset ID '${suffix}' is already in use` | CLI `sf data360 identity-resolution create` bug | Use REST API directly (POST `/ssot/identity-resolutions`) |
| `Unrecognized field "configurationType"` | Including `configurationType` in PATCH/PUT to IDR | Only use in POST (create). Omit from PATCH (update) |
| `Identity Resolution not found: Main` | GET by name doesn't work | Use GET by ID (the `1irg...` record ID) |
| `Schedule start date is required` | CI with `publishScheduleInterval` > "0" | Use `"0"` for on-demand, then run manually |
| `Calculated Insight api name must end in __cio` | Using base name in CLI run command | Append `__cio`: `--name My_Name__cio` |
| `METHOD_NOT_ALLOWED` on IDR PUT | Tried PUT instead of PATCH | Use PATCH for IDR updates |
| Segment has 0 members | DMO has no data | Complete Step 3 stream sync (Method A — programmatic schedule) so the DMO hydrates |
| `"Couldn't find CDP tenant ID"` | Query-plane not ready or Data Cloud not provisioned | Run org diagnostic, wait, or check provisioning |
| DC licensed but not enabled on a fresh SDO (`DataSpace` type missing, `FUNCTIONALITY_NOT_ENABLED: [CdpDataStreams]`, 0 streams) | **Expected, not a bug.** SDO templates ship DC *licensed* but **not enabled**; DC enablement (`QBrix-6-SDO-DataCloud-PostSpin`) is **opt-in per org** and **async** by design (capacity control) — a Q-Brix that "completed" may never have kicked it off | Run/re-run the DC enablement brix (see `../00-prerequisites/qbrix-programmatic-execution.md`); it's a long async op. **Verify enablement via the `DataSpace` type test + `sf data360 data-stream list`**, NOT the Demo Boost tracking log (async enablement bypasses it) — see `../00-prerequisites/qbrix-verify-provisioning.md` |
| Stream creation succeeds but DLO has 0 rows | Stream was never synced | Sync it via Step 3 Method A (set `RefreshFrequency`, let one cycle land, reset to `NONE`). UI Run is the Method B fallback. |
| `--api-version` errors on segment create | Wrong or missing API version | Always use `--api-version 64.0` |
| IR run fails | No ContactPointEmail data exists | Ensure Contact.Email is mapped to ssot__ContactPointEmail__dlm and synced |

---

## What Cannot Be Automated (and why)

| Step | Why it needs UI |
|------|-----------------|
| Data Cloud enablement (PostSpin) | Org-level, async, opt-in per org — kicked off by the enablement Q-Brix, not scriptable inline. See the troubleshooting row above. |
| Initial DMO mapping setup | Usually pre-configured in SDOs. If missing, may require UI for complex multi-object mappings. |
| Scheduled Calculated Insights (`publishScheduleInterval` > 0) | The schedule start-date field name is undocumented; create with `"0"` (on-demand) and run manually. |

> **Data stream sync is NOT on this list.** The SalesforceDotCom connector blocks the on-demand *run*
> action, but Step 3 **Method A** hydrates streams programmatically via the `RefreshFrequency`
> schedule — no UI. Only fall back to Method B (browser) if that sObject write is ever rejected.

---

## Quick Reference: Full Pipeline Commands

```bash
# 1. Check what exists
sf data360 data-stream list -o <org> 2>/dev/null
sf data360 dmo list -o <org> 2>/dev/null
sf data360 segment list -o <org> 2>/dev/null
sf api request rest "/services/data/v66.0/ssot/identity-resolutions" -o <org> 2>/dev/null

# 2. Create stream from CRM object
sf data360 data-stream create-from-object -o <org> --object Account --connection SalesforceDotCom_Home 2>/dev/null

# 3. [MANUAL] Go to UI → Data Streams → Run

# 4. Verify data flowed
sf api request rest "/services/data/v64.0/ssot/query" -o <org> --method POST --body '{"sql": "SELECT COUNT(*) FROM ssot__Individual__dlm"}' 2>/dev/null
sf api request rest "/services/data/v64.0/ssot/query" -o <org> --method POST --body '{"sql": "SELECT COUNT(*) FROM ssot__ContactPointEmail__dlm"}' 2>/dev/null

# 5. Create Identity Resolution (REST API — NOT CLI)
sf api request rest "/services/data/v66.0/ssot/identity-resolutions" -o <org> --method POST --body '{
  "label": "Main", "configurationType": "individual", "doesRunAutomatically": true,
  "matchRules": [{"label": "Exact Email", "criteria": [{"entityName": "ssot__ContactPointEmail__dlm", "fieldName": "ssot__EmailAddress__c", "matchMethodType": "exactnormalized", "caseSensitiveMatch": false, "shouldMatchOnBlank": false}]}],
  "reconciliationRules": [{"entityName": "ssot__Individual__dlm", "ruleType": "lastupdated", "shouldIgnoreEmptyValue": true, "sources": [], "fields": []}]
}' 2>/dev/null

# 6. Create segment
sf data360 segment create -o <org> -f segment.json --api-version 64.0 2>/dev/null
sf data360 segment publish -o <org> --name My_Segment 2>/dev/null
sf data360 segment count -o <org> --name My_Segment 2>/dev/null

# 7. Create Calculated Insight (on-demand)
sf api request rest "/services/data/v66.0/ssot/calculated-insights" -o <org> --method POST --body '{
  "apiName": "My_Insight", "displayName": "My Insight", "definitionType": "CALCULATED_METRIC",
  "expression": "SELECT dim AS dim__c, COUNT(field) AS cnt__c FROM some_dmo__dlm GROUP BY dim",
  "publishScheduleInterval": "0"
}' 2>/dev/null
sf data360 calculated-insight run -o <org> --name My_Insight__cio

# 8. Verify unified profiles
sf api request rest "/services/data/v64.0/ssot/query" -o <org> --method POST --body '{"sql": "SELECT COUNT(*) FROM UnifiedIndividual__dlm"}' 2>/dev/null
```

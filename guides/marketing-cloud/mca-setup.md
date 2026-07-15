# Setup Guide: Marketing Cloud Advanced (MC Next / Unified Marketing App)

> **What this does**: Enables native CRM-embedded marketing capabilities — email campaigns,
> journeys, forms, promotions, communication capping, and AI-powered marketing — all within
> the Salesforce core platform (no separate MC login required). Powered by Data Cloud segments.

---

## Overview

```
Data Cloud Segments → MCA Campaigns → Emails / Journeys / Forms / Promotions
                                            ↓
                              Native CRM UI (no MC login needed)
```

Marketing Cloud Advanced (MCA) runs entirely inside Salesforce Core. Unlike traditional MC
(which uses a separate domain + REST API), MCA uses standard Salesforce objects, permission
sets, and the Lightning UI. It's the "next gen" marketing platform built on Data Cloud.

**Source of Truth**: Internal Slack Canvas — "Spring '26 Marketing Cloud Advanced Setup Guide" (F07QUSDQ79T)

> **This is org-agnostic procedure.** Whether a given org has completed these steps — and its
> concrete IDs/counts/dates — lives in `org-state/<alias>.md`, never here. Re-derive state with
> each step's VERIFY block against the org you're actually pointed at.

---

## Sequencing: do MCA BEFORE MCE+ (colleague-confirmed)

The correct global order is **Data Cloud → MCA (to completion + verification) → MCE+**. MCA
establishes the **canonical** Identity Resolution ruleset and Data Graph; MCE+ then integrates
*into* those rather than standing up parallel identity objects. If you set up MCE+ first, you get
identity-model fragmentation (two unified-individual DMOs, two rulesets). See
`guides/marketing-cloud/mce-plus-setup.md` and `guides/MASTER-SETUP.md`.

---

## Heads-up: a Q-Brix'd SDO pre-provisions most of MCA

On an SDO provisioned from a recent Q-Brix Demo Boost image, much of this guide is **already
done for you** — licenses granted, MCA/Data Cloud permission sets assigned, Marketing App present,
data kits deployed, Marketing Cloud enabled on a data space. On such an org this guide becomes a
**verification checklist** (run each step's VERIFY block; skip the action if it already passes)
rather than a from-scratch build. On a bare (non-Q-Brix) org, execute every step. Either way,
record what you find in `org-state/<alias>.md`.

The per-component status for the current org is a table in `org-state/<alias>.md` — this guide
does not track it.

> **VERIFY "is MCA already enabled?" the RIGHT way — do NOT probe a guessed sObject list.**
> The authoritative signal is the **Basic Settings page** itself: Setup → Marketing Cloud →
> Assisted Setup → **Basic Settings** → the "Enable Marketing Cloud" tile reads **Enabled** (with
> its sub-tasks Completed and a Data Space bound). Do **not** conclude "MCA not enabled" from
> `INVALID_TYPE` on names like `MarketingCampaign` / `MarketingEmail` / `ScheduledCommunication` —
> **MC-Next / on-core does not create those objects**, so their absence proves nothing. If you must
> probe by type, use the objects MC-Next actually provisions on an enabled org: **`MarketingForm`**,
> **`BroadcastCommunication`**, and **`ContactPointConsent`** are reliable positives. (Type-existence
> is a valid provisioning test only when you probe the *right* type — a TYPE-MISSING result on a
> guessed name is not evidence.)
>
> ⚠️ **Do NOT use `MarketingConfiguration` as the sentinel.** It comes back TYPE-MISSING even on
> orgs where MCA is fully enabled, so a 404 on it is a false negative — it will make you conclude
> "not enabled" when it is. The Basic Settings page (above) is the authoritative check; type probes
> are only a secondary signal and only with the reliable names.

---

## Setup Steps (in order)

### Step 1: Request MCA Licenses (Slack Workflow — manual)

> **Q-Brix note:** a Q-Brix'd SDO usually already has MCA licenses — verify (below) before requesting. This step is for bare orgs.

**Why manual**: Standard SDOs do NOT come with Marketing Cloud Advanced licenses.
You must request them via a Slack workflow. The agent can draft the message, but the
human must submit it through the workflow form (bot-submitted requests aren't accepted).

### Where to request:

- **Slack Channel**: `#q-branch-xdo-license-extension-requests`
- **Channel ID**: `C0477BVNSB1`
- **Method**: Click the workflow button ("Extensions-Licenses-BT Requests") in the channel

### What to include in the request:

```
Org ID: <YOUR_ORG_ID>
Username: <YOUR_SDO_USERNAME>

License Requested: Marketing Cloud Advanced (MC Next)

Reason: Setting up a Data Cloud + Marketing Cloud Advanced demo environment
to showcase native CRM-embedded marketing capabilities (email, campaigns,
journeys powered by Data Cloud segments).

If the Distributed Marketing and Alerts license is also available to add,
that would be greatly appreciated as well.
```

### Turnaround time:
- Typical: 1-3 business days (a weekend-spanning request has been fulfilled in ~2-3 days)

### Pitfalls:
- **Must use the workflow button** — you can't just type a message in the channel
- **Agent cannot submit** — the workflow form requires interactive browser input
- **Agent CAN draft the message** — copy/paste the text into the workflow form
- After completion, add a check reaction to the original post to mark it as done

### Licenses to request (the full MCA bundle):

| Category | License Keys |
|----------|-------------|
| Core MCA | `UnifiedMarketingAppStandalone`, `UnifiedMarketingAppStandaloneAdvanced`, `UnifiedMarketingAppStandaloneUser`, `MCE_Setup_on_Core`, `MCEngagementJourneysOnCoreAddOn` |
| Channels | `E360EmailAddOn`, `E360PushAddOn`, `E360SMSAddOn`, `E360MobileAppMessagingAddOn`, `E360MAMAddOn` |
| AI/Copilot | `ContentBuilderCopilotAddOn`, `MarketingCloudCopilotAddOn`, `MarketingGenerativePlanningAddOn`, `EinsteinGPTGroundingStructuredDataAddOn`, `TableauEinsteinIncludedAppMultiUserAddOn` |
| Platform | `GenieDataPlatformServicesCard`, `GenieDataStorage`, `MCETAgentActions`, `UMAFormsRecaptchaAddOn` |
| Distributed Marketing | `DistributedMarketingAndAlerts`, `DistributedMarketingConnect` |

---

### Step 2: Assign Marketing Cloud Admin Permission Set (API — programmatic)

> **Q-Brix note:** usually pre-assigned. Run the VERIFY query first; assign only if missing.

**Why it matters**: MCA UI features won't appear without this. The internal guide lists this as Step 1.

**Skill**: `dx-org-permission-set-assign`

```bash
# Assign MarketingCloudAdmin
sf org assign permset --name MarketingCloudAdmin -o <org> --json

# Assign MarketingCloudManager
sf org assign permset --name MarketingCloudManager -o <org> --json
```

### Verify:
```bash
# Use your org's admin username (from `sf org display -o <org>` or org-state/<alias>.md)
sf data query -q "SELECT PermissionSet.Name, PermissionSet.Label FROM PermissionSetAssignment WHERE Assignee.Username = '<username>' AND PermissionSet.Label LIKE '%Marketing Cloud%'" -o <org> --json 2>/dev/null
# Shape of success: MarketingCloudAdmin (and ideally MarketingCloudManager) present.
```

### Agent Execution Notes:
- **Method**: Fully programmatic via SF CLI (`sf org assign permset`)
- **No browser needed**: Direct CLI command, returns JSON confirmation
- **Time**: < 5 seconds per assignment
- **Critical follow-up**: After assigning, you MUST get a fresh browser session (new front-door URL via `sf org open --url-only`) before the "Marketing Cloud" section appears in the Setup sidebar

### Pitfalls:
- Without `MarketingCloudAdmin`, the Basic Settings page may show incomplete or blocked sections
- The existing `SDO_Marketing_Cloud_All_Permissions` is a legacy connector perm set — it's NOT the same as MCA admin

---

### Step 3: Enable Marketing Cloud on Basic Settings Page (UI — mixed)

> **Q-Brix note:** usually already enabled on a data space. Confirm on the Basic Settings page before acting.

**Why UI**: The "Enable Marketing Cloud" button and data space selection have no API equivalent. However, you can navigate directly once logged in.

### Setup Page Navigation:
**Path**: Setup → Platform Tools → Marketing Cloud → Assisted Setup → **Basic Settings**

**Direct URL**: `https://<INSTANCE>.my.salesforce.com/lightning/setup/SetupOneHome/home`
then navigate: Marketing Cloud → Assisted Setup → Basic Settings
(No direct URL slug exists for this page — must navigate from Setup tree)

### Sub-steps on the Basic Settings page:

**3a. Select a Data Space** (one-time, permanent):
1. Select "default" from the Data Space dropdown
2. Click "Confirm"
3. Confirm in the modal ("This action is permanent and can't be undone")

**3b. Enable Marketing Objects**: Auto-completed if licenses are provisioned. Shows green ✅.

**3c. Enable Marketing Cloud** (one-click, triggers 3 auto-tasks):
1. Click the "Enable" button
2. System automatically:
   - Creates CMS Workspace and CMS Site
   - Configures Communication Subscription and Preference Page
   - Adds data space access to marketing permission sets
3. Wait ~1-2 minutes for completion (blue spinner → green checkmark)

### What IS programmatic here:
- ✅ Permission set assignment (Step 2) — must be done BEFORE this page works
- ❌ Data space selection — no API, but agent can do it via browser automation
- ❌ "Enable Marketing Cloud" button — no API, but agent can do it via browser automation

### Agent Execution Notes:
- **Method**: Browser automation via MCP browser tools (no human clicks needed). See `reference/browser-automation-tips.md`.
- **Exact agent workflow**:
  1. `sf org open -o <org> --url-only` → get front-door OTP URL
  2. `browser_navigate` to front-door URL (authenticates browser session)
  3. `browser_navigate` to `https://<INSTANCE>.my.salesforce.com/lightning/setup/SetupOneHome/home`
  4. `browser_a11y_tree` with query "Marketing Cloud" → find the treeitem node
  5. `browser_click` on Marketing Cloud treeitem → expands sidebar
  6. `browser_a11y_tree` with query "Assisted Setup" → find node
  7. `browser_click` on Assisted Setup → expands sub-tree
  8. `browser_a11y_tree` with query "Basic Settings" → find link node
  9. `browser_click` on Basic Settings link → page loads
  10. `browser_a11y_tree` with query "Data Space|default" → find dropdown
  11. `browser_click` on dropdown → select "default" → click Confirm
  12. `browser_click` on modal Confirm button (permanent action)
  13. `browser_a11y_tree` with query "Enable" → find Enable button
  14. `browser_click` on Enable button → triggers 3 auto-tasks
  15. `browser_wait` + `browser_a11y_tree` to confirm green checkmarks appear
- **Time**: ~3 minutes (including wait for Enable sub-tasks)
- **Key pitfall**: After perm set assignment (Step 2), the browser MUST be on a fresh session. If you reuse an old tab, "Marketing Cloud" won't appear in sidebar. Get a NEW front-door URL.

### Important:
- Use TOP-LEVEL Setup navigation, NOT Data Cloud sub-nav
- If the "Marketing Cloud" section doesn't appear in Setup sidebar, you need a fresh session (log out/in or use `sf org open` front-door URL) after assigning the perm sets
- If sections are NOT green, the Data Kits step (next) will fail

---

### Step 4: Install Data Kits & Deploy Data Streams (UI — manual, ONE CLICK)

> **Q-Brix note:** data kits are usually pre-deployed. Run the verify block below; skip the click if the streams already exist. Deployment takes ~30-55 min from scratch.

**Why manual**: The Data Kit installation is a one-click operation on the Basic Settings page. No public API exists to trigger it. The internal guide confirms this is UI-only.

### What to do:
1. Setup → Marketing Cloud → Basic Settings (scroll down)
2. Find the "Install the Marketing Data Kits" section
3. Click **"Update"** button
4. A modal pops — Click **"Update"** again
5. Wait ~20 minutes for deployment to complete
6. Status changes: "Not Deployed" → "In Progress" → "Deployed"

### What this installs (all 9 kits deploy together):
1. Sales Data Kit
2. Marketing Setup Objects Data Kit
3. Consent Objects Data Kit
4. Flows Integration Data Kit
5. Email Channel Data Kit
6. SMS Channel Data Kit
7. WhatsApp Channel Data Kit
8. Mobile App Messaging Data Kit
9. (One additional kit — name obscured in a11y tree, likely "Marketing Setup Objects")

### What this deploys (automatically):
- Marketing-specific data streams into Data Cloud
- Consent-related DMO structures
- Flow integration objects

### How to verify:
```bash
# Check for new data streams
sf data360 data-stream list -o <org> 2>/dev/null | grep -i "marketing\|consent\|messaging\|channel\|flow"

# Check DataKitDeploymentLog
sf data query -q "SELECT Id, CreatedDate FROM DataKitDeploymentLog ORDER BY CreatedDate DESC LIMIT 5" -o <org> --json 2>/dev/null

# Check installed packages
sf api request rest "/services/data/v64.0/tooling/query?q=SELECT+Id,SubscriberPackageName+FROM+InstalledSubscriberPackage+ORDER+BY+SubscriberPackageName" -o <org> 2>/dev/null
```

### Agent Execution Notes:
- **Method**: Browser automation via MCP browser tools (no human clicks needed). See `reference/browser-automation-tips.md`.
- **Exact agent workflow**:
  1. Already on Basic Settings page from Step 3 (same browser session)
  2. `browser_a11y_tree` with query "Deploy Data|Update" → find the "Update" button
  3. `browser_click` on Update button → modal appears
  4. `browser_a11y_tree` with query "Update" → find modal's Update confirmation button
  5. `browser_click` on modal Update button → deployment starts
  6. Status changes to "In Progress" immediately
  7. Agent can poll periodically: `browser_a11y_tree` with query "In Progress|Complete|Deploy" to check status
- **Time**: ~2 clicks + 20-30 min waiting for deployment
- **Actual section heading on page**: "Deploy Data Streams" (not "Install Marketing Data Kits" as some docs say)
- **Actual button text**: "Update" (not "Install")

### Pitfalls:
- If Flow Data Kit errors occur, it does NOT block the demo — click "Retry" (runs only failed kits)
- The "Update" button may say "Install" if this is the first time
- If the button is greyed out or shows "complete prerequisites", check that Step 2 (perm set) and Step 3 (green checkmarks) are done
- Timeout messages during CRM connector install are safe to ignore

---

### Step 5: Create Identity Resolution Rulesets (API — programmatic)

> **This is the CANONICAL identity model.** The Individual ruleset you establish here (and its
> unified DMO, typically `UnifiedIndividual__dlm`) is what MCE+ must integrate *into* later — do
> NOT let MCE+ stand up a parallel ruleset. See the sequencing note at the top of this guide.
>
> **Q-Brix note:** an Individual ruleset from Data Cloud setup often already exists — reuse it
> rather than creating a second one. You typically only need to add the **Account** ruleset here.

> **VERIFY (shape of success):** both a PUBLISHED Individual ruleset and a PUBLISHED Account
> ruleset exist, each producing a unified DMO with `COUNT(*) > 0`. The concrete ruleset IDs,
> unified DMO names, and profile counts for the current org live in `org-state/<alias>.md`.

**Why programmatic**: The SSOT REST API (`/ssot/identity-resolutions` POST) handles creation. The Basic Settings page auto-detects the unified objects in its dropdowns. Browser automation confirms the selection.

**Skill**: `data360-harmonize`

**Prerequisite**: Step 4 complete (Data Kits deployed, consent streams flowing)

### Create Individual Ruleset:
```bash
sf data360 identity-resolution create -o <org> -f ir-individual-ruleset.json 2>/dev/null
```

### Individual ruleset definition (Fuzzy Name + Normalized Email):
```json
{
  "label": "MCAI",
  "description": "MCA Individual identity resolution - fuzzy name and normalized email",
  "configurationType": "individual",
  "rulesetId": "MCAI",
  "doesRunAutomatically": false,
  "matchRules": [
    {
      "label": "Fuzzy Name and Normalized Email",
      "criteria": [
        {
          "entityName": "ssot__ContactPointEmail__dlm",
          "fieldName": "ssot__EmailAddress__c",
          "matchMethodType": "exactnormalized",
          "caseSensitiveMatch": false,
          "shouldMatchOnBlank": false
        }
      ]
    }
  ],
  "reconciliationRules": [
    {
      "entityName": "ssot__Individual__dlm",
      "ruleType": "sourcepriority",
      "shouldIgnoreEmptyValue": true,
      "sources": [],
      "fields": []
    }
  ]
}
```

### Run the ruleset:
```bash
sf data360 identity-resolution run -o <org> --name MCAI 2>/dev/null
```

### Verify Unified Individual exists:
```bash
sf data360 query sql -o <org> --sql 'SELECT COUNT(*) FROM "UnifiedssotIndividualMCAI__dlm"' 2>/dev/null
```

### Create Account Ruleset (what we ACTUALLY used):
```bash
sf api request rest "/services/data/v66.0/ssot/identity-resolutions" -o <org> --method POST --body '{
  "label": "AccountMain",
  "rulesetId": "Acct",
  "description": "Account identity resolution for MCA",
  "configurationType": "account",
  "doesRunAutomatically": true,
  "matchRules": [
    {
      "label": "Exact Account Name",
      "criteria": [{
        "entityName": "ssot__Account__dlm",
        "fieldName": "ssot__Name__c",
        "matchMethodType": "exact",
        "caseSensitiveMatch": false,
        "shouldMatchOnBlank": false
      }]
    }
  ],
  "reconciliationRules": [
    {
      "entityName": "ssot__Account__dlm",
      "ruleType": "lastupdated",
      "shouldIgnoreEmptyValue": true,
      "sources": [],
      "fields": []
    }
  ]
}' 2>/dev/null
```

### Then select in Basic Settings (browser automation):
1. Navigate to Basic Settings page (same as Step 3)
2. Find "Unified Account Object" combobox → click it
3. Select `UnifiedssotAccountAcct__dlm` from the dropdown

### Agent Execution Notes:
- **Key discovery**: you usually do NOT need to create a new "MCAI" Individual ruleset — an Individual ruleset created during Data Cloud setup already produces a `UnifiedIndividual__dlm` with unified profiles. Reuse it; create only the Account ruleset here.
- **Account IR**: create via SSOT REST API with `matchMethodType: "exact"` on account name. Publishes in ~15 seconds; first run typically completes in ~30 seconds.
- The Basic Settings page auto-detects both unified objects in its dropdowns.
- Confirm both dropdowns are selected via browser automation.
- **Page status badge**: may show "Not Started" even after both are selected — this appears to be a cosmetic issue or an async process that resolves on its own.
- **Method**: Hybrid — Account IR creation via API (programmatic), dropdown selection via browser automation.

### Pitfalls:
- **rulesetId max 4 characters** — API rejects anything longer
- **matchMethodType**: `exactnormalized` does NOT work for Account Name field — use `exact` instead
- **"Ruleset ID is already in use"** error with `${suffix}` — happens when you omit `rulesetId` field and the system tries to auto-generate one that conflicts. Always specify `rulesetId` explicitly.
- IR runs are asynchronous — may take minutes to complete
- The unified table name includes the ruleset ID: `UnifiedssotIndividual<RULESET_ID>__dlm`
- If you already have a working IR ruleset from Data Cloud setup, you do NOT need to create a second one for MCA — it reuses the existing `UnifiedIndividual__dlm`

---

### Step 6: Create Data Graph (PROGRAMMATIC — CLI works)

> **This is the CANONICAL Data Graph** for MCA personalization. MCE+ should reuse it rather than
> creating its own (see sequencing note at the top). Its concrete name/ID/status for the current
> org lives in `org-state/<alias>.md`.
>
> **⚠️ The single source of truth for building this graph is now `mce-plus-setup.md` Step 7** — it
> documents the working, verified programmatic path (`sf data360 data-graph create -f <def.json>` →
> `status: ready`) with all payload gotchas and the shipped definition file. Follow that; this
> section is retained only for the field-schema reference and the legacy UI recipe below.

> **⚠️ CORRECTION — the batch-graph API is NOT broken. `sf data360 data-graph create` works.**
> An earlier version of this guide reported a server-side NPE on `type: 1` (batch) graphs and told
> you to build via the UI. That is **no longer accurate**: a batch graph was created programmatically
> to `status: ready` (see `mce-plus-setup.md` Step 7 and `org-state/<alias>.md`). The NPE seen earlier
> traced to a **malformed payload** (a node missing its `type` field — see the MCE+ Step 7
> gotchas), not a platform bug. **Build via the CLI path in `mce-plus-setup.md` Step 7.** The schema
> notes below remain useful reference; the "confirmed broken / do not re-attempt" framing does not.

**Prerequisite**: Step 5 complete (Unified Individual exists)

### API field-name reference (from reverse-engineering the payload):

The correct field names for the API were reverse-engineered by probing. **Note the `type`-field
requirement on every node** — its earlier absence, not the endpoint, caused the NPE:
```json
{
  "label": "Marketing Content Personalization",
  "name": "Mktg_Content_Personal",
  "dataspaceName": "default",
  "type": 1,
  "primaryObjectName": "UnifiedIndividual__dlm",
  "sourceObject": {
    "name": "UnifiedIndividual__dlm",
    "fields": [{"sourceFieldName": "ssot__Id__c"}],
    "relatedObjects": []
  }
}
```

**What was discovered**:
| Field | Correct Key | Notes |
|-------|-------------|-------|
| Graph label | `label` | Display name |
| Graph API name | `name` | Max 30 characters |
| Data space | `dataspaceName` | NOT `dataSpaceName` (capital S fails!) |
| Graph type | `type` | Integer: 0=realtime, 1=batch. String values rejected. |
| Root entity | `primaryObjectName` | DMO API name |
| Source object name | `sourceObject.name` | Same DMO API name |
| Field selector | `sourceFieldName` | Inside field objects array |

**What DOES NOT work (confirmed rejects)**:
- `developerName`, `displayName`, `apiName` → "Unrecognized field"
- `dataSpaceName` (capital S) → "Unrecognized field"
- `type: "INDIVIDUAL"` or any string → "Value does not match expected type"
- Field objects with `name`, `fieldName`, `apiName` → "Unrecognized field"
- ~~Type 1 always returns `INTERNAL_ERROR: null`~~ — **RESOLVED.** The NPE
  (`CdpDataGraphSourceInputRepresentation.getFields().stream()`) fired because a node was **missing
  its `type` field**, not because `type: 1` is unsupported. Give every node (root + relateds) a
  `type` (`derived`/`bridge`/`standard`/`custom`/`calculated`) and the batch graph builds. See
  `mce-plus-setup.md` Step 7 payload gotchas.
- Type 0 (real-time) requires `prefetchPreference` but that field name is unknown (batch is what MCA
  personalization needs anyway)

### Manual UI Creation (FALLBACK ONLY — prefer the CLI path in `mce-plus-setup.md` Step 7):

Use this legacy UI recipe only if the CLI create is ever rejected on some future org.

**Direct URL** (log in first, then navigate):
```
Login:   sf org open -o <org> --url-only
         (paste the OTP URL into browser to authenticate)

Page:    https://<instance>.my.salesforce.com/lightning/o/DataGraph/home
```

**Alternative navigation** (if direct URL doesn't work):
1. Navigate to Data Cloud app: `https://<instance>.lightning.force.com/lightning/app/standard__LightningDataCloudManagement`
2. Click "Show more navigation items" in the top nav bar
3. Click "Data Graphs" from the expanded menu

**Wizard Steps**:
1. Click **"New"** button on the Data Graphs list view
2. Select **"Start from Scratch"** (not "Use a Data Kit") → click **Next**
3. Select **"Standard Data Graph"** (NOT Real-Time) → click **Next**
4. Fill form:
   - **Data Graph Name**: `MCA Personalization`
   - **Data Graph API Name**: `MCA_Personalization`
   - **Data Space**: `default` (pre-filled)
   - **Primary Data Model Object**: type "Unified Individual" → select `Unified Individual (UnifiedIndividual__dlm)` from dropdown
5. Click **Next** → confirmation page → click **Next** again
6. Arrives at the **field/object selection builder** (full-page view)

**Builder Page Interface**:
- **Top buttons**: Edit Properties | Preview | Save Draft | Save and Build
- **Left panel**: Search combobox + object tree + counters (X/25 objects, Y/200 fields)
- **Right panel**: Fields tab (grid of fields with checkboxes) | Filters tab
- **"Add" button**: Appears next to each object in the tree — click to expand and show related objects that can be added

### Required Data Graph Shape (from Salesforce Article 005166888):

> **⚠️ Guide conflict — raw vs. UNIFIED contact points (read before following the tree below).** This
> section (UI path) relates the graph to **raw** `ssot__ContactPointEmail__dlm` / `ssot__ContactPointPhone__dlm`
> plus **Individual** + **Unified Link Individual** nodes. The MCE+ guide (`mce-plus-setup.md` Step 7)
> and the shipped, verified definition file (`data-cloud-setup/artifacts/data-graph-individual-360.json`)
> instead relate to the **UNIFIED** contact points (`Unifiedssot…ContactPoint…<suffix>__dlm`) joined
> `ssot__PartyId__c → ssot__Id__c`, and **omit** the raw Individual + link nodes. For a graph rooted on
> the **unified** Individual, the unified-contact-point shape is the higher-confidence one — relating to
> raw contact points attaches source-level duplicates. **Recommended: build via the programmatic MCE+
> path** (that JSON built to `status: ready` on a live org, with both edge joins pre-verified to
> resolve). Treat the raw-DMO tree below as the older UI recipe.
>
> ✅ **Acceptance PROVEN (2026-07-14):** the unified-shape graph built via the programmatic path
> **does appear in the Basic Personalization "Data Graph" dropdown** (Setup → Reporting and
> Optimization → Customer Engagement) and was successfully selected. The unified-contact-point shape
> is the confirmed-good one; the raw-DMO tree below is retained only as the legacy UI reference.

**CRITICAL**: A Data Graph for MCA personalization needs MULTIPLE related objects, not just fields on the primary object. The required structure is:

```
Unified Individual (Primary DMO)
├── Unified Link Individual
├── Individual
│   └── MUST include: Individual ID
├── Contact Point Email
│   └── MUST include: Email Address
└── Contact Point Phone
    └── MUST include: Telephone Number
```

**Source**: https://help.salesforce.com/s/articleView?id=005166888&type=1
**Slack confirmation**: Jordy Letainturier (#help-csg-marketingcloud-next, 2026-01-08) — explicitly says you need Contact Point Email and Contact Point Phone as related objects.

### Steps in the Builder (EXACT click-by-click):

**Part A — Add Related Objects** (left panel):

| # | Action | What to click/interact with |
|---|--------|---------------------------|
| 1 | Click the **"Add"** button (+ icon) next to "Unified Individual (Primary Data Model Object)" | This should expand to show related objects available via direct relationships |
| 2 | Add **Unified Link Individual** | Select `IndividualIdentityLink__dlm` from the expanded list |
| 3 | Add **Individual** | Select `ssot__Individual__dlm` from the expanded list |
| 4 | Add **Contact Point Email** | Select `ssot__ContactPointEmail__dlm` from the expanded list |
| 5 | Add **Contact Point Phone** | Select `ssot__ContactPointPhone__dlm` from the expanded list |

> **NOTE**: If the "Add" button doesn't show a dropdown, try the Search combobox at the top-left — type the object name and select from results. The Slack thread (#d360-data-graphs, 2026-06-03) confirms both methods work for directly-related objects.

**Part B — Select Fields** (right panel — Fields tab):

Click each object in the left tree to load its fields in the right panel, then select:

| Object (click in tree) | Fields to SELECT (click in grid) |
|------------------------|----------------------------------|
| **Unified Individual** | `First Name`, `Last Name` (key field "Unified Individual Id" is auto-selected) |
| **Unified Link Individual** | Key fields auto-included — no additional needed |
| **Individual** | `Individual Id` ← **REQUIRED for MCA** |
| **Contact Point Email** | `Email Address` ← **REQUIRED for MCA** |
| **Contact Point Phone** | `Telephone Number` ← **REQUIRED for MCA** |

> **Field selection mechanism**: Click the row in the fields grid. If clicking a row doesn't toggle selection, try: (a) click the field label text directly, (b) try pressing Space while a row is focused, (c) look for a checkbox column that may not be visible initially.

**Part C — Save and Build**:

| # | Action | Button |
|---|--------|--------|
| 1 | Click **"Save and Build"** (top-right area) | This saves AND triggers the build process |
| 2 | Wait for build to complete | Status should change from "Building" → "Built" |
| 3 | Verify in the Data Graphs list | Should show "MCA Personalization" with status "Built" |

> **DO NOT** click just "Save Draft" — that saves without building. The graph must be in "Built" status for Step 7 to work.

### UI Builder Notes:
- The builder page has: "Edit Properties", "Preview", "Save Draft", "Save and Build" buttons
- Left panel shows object tree with "Add" button for related objects
- Right panel shows "Fields" tab and "Filters" tab for the selected object
- Counter at top: "X/25 objects selected" and "Y/200 non-key fields selected"
- Primary Key (Unified Individual Id) is auto-selected (1/18 shown in field counter)
- **KNOWN ISSUE**: The "Add" button click does NOT produce a visible popup in the accessibility tree. This blocks browser automation. The interaction works visually but the custom Lightning Web Component doesn't expose the resulting UI to assistive technology properly.
- **Workaround that works for others** (per Slack #d360-data-graphs): Navigate through the relationship path by clicking "+" icons that appear on each object in the tree to traverse to its child relationships

### Then wire the graph into Basic Personalization (do AFTER graph shows "ready"/"Built" status):

> ✅ **VERIFIED PATH (2026-07-14).** The exact page is **Setup → Reporting and Optimization →
> Customer Engagement**, whose setup node is **`UnifiedMarketingCustomerEngagement`** (note this is
> served from the **`.my.salesforce-setup.com`** setup domain, not `.my.salesforce.com`):
>
> **URL**: `https://<instance>.my.salesforce-setup.com/lightning/setup/UnifiedMarketingCustomerEngagement/home`
>
> ⚠️ The older guide value `MCNextSetup/home` (Setup → Marketing Cloud → Basic Settings) was
> **wrong** — do not use it. Do **not** confuse this with the standalone *Salesforce Personalization*
> product's "Data Graph Defaults" tab (`SalesforcePersonalizationSetupHome`) — that is a different
> surface and is **not** how MCA Basic Personalization is wired.
>
> 🔑 **ONE graph serves BOTH MCA and MCE+.** There is a single Basic Personalization graph selection
> on this Customer Engagement page, and it applies to **both** Marketing Cloud Advanced and
> Engagement+. Do **not** build or wire a second personalization graph for MCE+ — the canonical
> Individual graph selected here extends to both products. (This is why the modeling rule is "one
> canonical IR + one Data Graph, never parallel objects.")

1. Go to the URL above (Setup → Reporting and Optimization → Customer Engagement)
2. Find the **"Configure Basic Personalization"** section
3. Under **"Data Graph"**, open the dropdown and select the graph you built (the canonical
   Individual graph — its name is recorded in `org-state/<alias>.md`)
4. Save

> **Automation status:** on the 2026-07-14 pass this selection was completed by a **human UI click**
> (the human confirmed the dropdown lists the built graph and selecting it wires personalization).
> **Browser automation of this dropdown is NOT yet proven** — on the next setup pass, attempt to
> drive this dropdown via the `browser` MCP and, if it works, record the click-by-click here;
> otherwise this stays a documented manual step. (Hard-Stop rule applies: 2 failures → hand to human.)

> The Data Graph MUST be in "Built" status (not just Draft) for it to appear in the dropdown.

### Verify:
```bash
sf data360 data-graph metadata -o <org> 2>/dev/null
# Should show the graph name and status
```

### Pitfalls:
- **Every node needs a `type` field** — omitting it triggers the NPE that was long mistaken for a
  broken type-1 API. With `type` set on all nodes, the CLI builds type-1 (batch) graphs fine (see
  `mce-plus-setup.md` Step 7).
- Data Graph requires Unified Individual to exist (Step 5 must complete first)
- The correct unified DMO name follows your canonical ruleset (e.g. `UnifiedssotIndividual<suffix>__dlm`, or `UnifiedIndividual__dlm`) — match what your published IR ruleset produced
- `name` field max 30 characters
- The graph refresh is ~30 minutes by default (configurable to daily/weekly)
- Full MCA personalization needs the graph linked in Basic Settings (UI step after creation)
- **MUST include related objects** (Individual, Contact Point Email, Contact Point Phone) for personalization to work — just having the primary object is insufficient
- The Data Graph UI page does NOT have a direct Setup URL slug — navigate via Data Cloud app → "Show more navigation items" → "Data Graphs"
- Grid field selection mechanism is unclear from a11y tree — rows don't expose checkboxes. May need to try clicking row text, or use keyboard Space/Enter after focusing

---

### Step 7: Create + Publish the Scoring Model (UI — 🙋 HUMAN-REQUIRED)

**Why manual**: No known API for creating/publishing a scoring model. The wizard's ruleset
picker is the blocker — see the automation note below.

> 🙋 **HUMAN-REQUIRED STEP (2026-07-15).** The wizard runs fine via browser automation *up to the
> last screen*, but the two Identity-Resolution ruleset dropdowns render as `lightning-combobox`
> inside shadow DOM and **do not surface in the accessibility tree** — there is no clickable handle
> to open/type into them. An agent should drive the wizard as far as it can, then **hand the last
> screen to the human** to pick the rulesets and click Create. It's a ~15-second click. Retry
> automation next release in case the combobox becomes reachable; until then, treat this as manual.

✅ **VERIFIED PATH (2026-07-15):**

**URL:** `https://<instance>.my.salesforce-setup.com/lightning/setup/ScoreRuleConfigurationSetup/home`
(the `.my.salesforce-setup.com` **setup** domain — `<instance>` is this org's host, in
`org-state/<alias>.md`). This is a direct slug — **do NOT** try to reach it via the Customer
Engagement page's "Go to Scoring Setup" button; that button does not navigate reliably (fails under
automation). Go straight to the slug.

### What to do:
1. Navigate to the `ScoreRuleConfigurationSetup/home` URL above → the **Scoring Models** list page.
2. Click **New** → the "Add a Scoring Model" wizard opens.
3. **Screen 1** — enter a **Model Name** (+ optional Description), then under "Choose which objects
   to score on" click **both** cards: **People** and **Account** (both turn green/checked). Click **Next**.
4. **Screen 2 — Identity Resolution Ruleset** (🙋 human does this part):
   - **Identity Resolution for Unified Individual** → select the canonical **Individual** IR ruleset.
   - **Identity Resolution for Unified Account** → select the canonical **Account** IR ruleset.
   - ⚠️ The wizard warns: *"Selected identity resolution rulesets in this Scoring Model can't be
     changed after they're created."* Confirm both are the canonical rulesets before proceeding — no undo.
   - Click **Create**.
5. **Publish**: after Create, open the new Scoring Model and click **Publish** (creation alone does
   not publish it — the model must be published to be active).

### Prerequisites (both must exist before the wizard will let you pick rulesets):
- **Unified Individual** IR ruleset PUBLISHED (Step 5 — the canonical Individual IDR)
- **Unified Account** IR ruleset PUBLISHED (build it if missing — same
  `POST /ssot/identity-resolutions` recipe with `configurationType: account`; see
  `data-cloud/identity-resolution.md`). Both ruleset IDs for *this* org live in `org-state/<alias>.md`.

---

### Step 8: Install Marketing Performance (UI — manual)

**Why manual**: One-click install button, no API equivalent.

> ⚠️ The Install button may consume org credits / have billing impact. Do NOT re-click it if
> Marketing Performance is already installed — verify first via the Marketing Features page.

### What to do:
1. Setup → Marketing Cloud → Marketing Features → Marketing Performance
2. Verify prerequisites are completed
3. Click "Install"
4. Wait ~10 minutes (the guide says 3–5, but real installs have run ~10)
5. Once installed → Click "Go to Permission Set" → assign to users (API name
   `TableauEinsteinIncludedAppBusinessUser` — NOT what the UI label suggests)

> ⚠️ **The install status display is misleading — read it carefully before assuming failure:**
> - The main-page **progress bar can appear stale / stuck** (e.g. frozen at ~65%). Switch to the
>   "Marketing Performance" tab (or refresh / click into the "Create Marketing Performance" event
>   row) to see real progress — do NOT re-click Install because the bar looks stuck (re-clicking is
>   the credit-consuming action).
> - A **successful install does not report 100% of tasks** — expect a handful of **non-blocking
>   warnings** (a completed run has landed with ~9 warnings and a couple percent of tasks not
>   "successful"). Near-100% with only warnings = success; it does not need a redo.
> - Full progress-signal detail and the completion landmarks are in
>   `reference/mca-official-guide-reference.md` (Step 7). This is a **billing-impacting** click —
>   verify it isn't already installed first (see the ⚠️ note above), then a human confirms it.

### What it creates:
- "Marketing Performance" tab in the Marketing app
- "Performance" tab within campaigns and content
- OOTB reporting dashboards

---

### Step 9: Enable Einstein Features (UI — manual)

> On a Q-Brix'd SDO, Agentforce/Einstein may already be partly enabled — verify each toggle
> before flipping it.

### 9a: Enable Einstein Generative AI
1. Setup → Einstein Setup
2. Toggle ON: Einstein, Global Language Support, Deploy Prompt Templates
3. Refresh page

### 9b: Create Campaign Creation Agent
1. Setup → Agentforce Agents
2. Click "+ New Agent"
3. "Create from a Template" → Select "Campaign Creation"
4. Verify "Marketing Campaigns" topic added
5. Click "Activate"

**Alternative (programmatic)**: Use `agentforce-generate` skill to create the agent via Agent Script CLI.

### 9c: Enable Einstein Segment Creation
1. Setup → Feature Manager
2. Find "Einstein Segment Creation" → Click "Enable"

### 9d: Enable Send Time Optimization
1. Setup → Search "Send Time"
2. Click "Einstein Send Time Optimization"
3. Click "Enable" (remains "In Progress" for 72 hours)

---

### Step 10: Create Agentforce Marketing Campaign Agent (API — programmatic)

**Why programmatic**: The `agentforce-generate` skill supports full Agent Script lifecycle.

**Skill**: `agentforce-generate`

### Process:
1. Design Agent Spec (Campaign Creation agent with marketing topics)
2. Generate authoring bundle via CLI
3. Write Agent Script
4. Validate and deploy
5. Publish

**Alternative**: If the Campaign Creation template is available (Step 9b), just activate it via UI.

---

## Key IDs — where they live and how to discover them

The concrete IDs for the org you're working in (org ID, username, DataSpaceId, MCA perm-set
IDs, ruleset IDs, Data Graph ID) belong in `org-state/<alias>.md`, not here. Discover them:

```bash
# Org ID + username + instance
sf org display -o <org> --json

# Data space ID
sf data query -q "SELECT Id, DeveloperName FROM DataSpace WHERE DeveloperName = 'default'" -o <org> --json

# MCA permission-set IDs
sf data query -q "SELECT Id, Name FROM PermissionSet WHERE Name IN ('MarketingCloudAdmin','MarketingCloudManager','MCETAgentActionsPermSet')" -o <org> --json
```

Record the results in `org-state/<alias>.md`. Re-derive per org — never inherit another org's IDs.

### Org-agnostic references (same for everyone)

| Reference | Value |
|-----------|-------|
| License request channel | `#q-branch-xdo-license-extension-requests` (`C0477BVNSB1`) |
| MCA Setup Guide Canvas | `F07QUSDQ79T` |
| Help — MC Next | `#help-sell-mc-next` (`C06HPPANTRQ`) |
| Help — CSG Marketing Cloud | `#help-csg-marketingcloud-next` (`C06HPDKP6Q7`) |

---

## Available Skills for MCA Setup

| Skill | What it does for MCA |
|-------|---------------------|
| `dx-org-permission-set-assign` | Assign MarketingCloudAdmin/Manager perm sets |
| `data360-harmonize` | Create Identity Resolution rulesets + Data Graphs |
| `automation-flow-generate` | Generate marketing Flow metadata (segment/event/scheduled triggers) |
| `agentforce-generate` | Create Campaign Creation agent via Agent Script |
| `platform-metadata-deploy` | Deploy Flow XML, perm sets, custom metadata |
| `platform-permission-set-generate` | Create new custom permission sets if needed |
| `platform-data-manage` | Insert consent records (CommSubscription, DataUsePurpose) |

---

## Execution Summary

### How an agent accomplishes each step

Steps 1-6 can be done with essentially zero human UI interaction (Step 1's Slack form is the one
exception). Here's exactly how:

#### Step 1: License Request — HUMAN REQUIRED (Slack workflow)
- **Method**: Human submitted via Slack workflow button in `#q-branch-xdo-license-extension-requests`
- **Why not automated**: The workflow form is interactive-only (bot submissions rejected)
- **Agent assist**: Agent drafted the request text, human copy-pasted into the form

#### Step 2: Permission Sets — FULLY PROGRAMMATIC (SF CLI)
- **Method**: `sf org assign permset --name MarketingCloudAdmin -o <org> --json`
- **Time**: < 5 seconds per assignment
- **Key finding**: After assigning, the "Marketing Cloud" section does NOT immediately appear in Setup sidebar. You must start a fresh session (use `sf org open --url-only` to get a front-door URL)

#### Step 3: Enable Marketing Cloud — AGENT VIA BROWSER AUTOMATION
- **Method**: Browser control (MCP browser tools)
- **Why not CLI**: No API/metadata type exists for "Enable Marketing Cloud" or data space selection
- **Exact sequence**:
  1. Get front-door login URL: `sf org open -o <org> --url-only` → navigate browser to that URL
  2. Navigate to Setup home: `https://<INSTANCE>.my.salesforce.com/lightning/setup/SetupOneHome/home`
  3. In the left sidebar tree, click **Marketing Cloud** → **Assisted Setup** → **Basic Settings**
  4. On the page, click the "Data Space" dropdown → select "default" → click "Confirm" → confirm modal
  5. "Enable Marketing Objects" was auto-green (no action needed)
  6. Click the **"Enable"** button next to "Enable Marketing Cloud"
  7. Wait ~60 seconds for 3 sub-tasks to complete (CMS Workspace, Comm Subscription, Data Space access)
- **Key finding**: The "Select a Data Space" step appears ABOVE "Enable Marketing Cloud" — you must confirm the data space FIRST, then the Enable button becomes active
- **Key finding**: No direct URL slug exists for the Basic Settings page (unlike most Setup pages). You MUST navigate via the tree: Marketing Cloud → Assisted Setup → Basic Settings

#### Step 4: Deploy Data Kits — AGENT VIA BROWSER AUTOMATION
- **Method**: Browser control (MCP browser tools)
- **Why not CLI**: No API exists to trigger Data Kit deployment
- **Exact sequence**:
  1. On the same Basic Settings page (after Step 3), scroll to "Deploy Data Streams" section
  2. Click **"Update"** button
  3. Confirm in the modal ("Update marketing data kits?") → click **"Update"**
  4. Status changes to "In Progress" — takes ~20-30 minutes
- **Key finding**: The button says "Update" (not "Install") even for first-time deployment
- **Key finding**: The Data Kits listed are: Sales Data Kit, Marketing Setup Objects Data Kit, Marketing Setup Objects, SMS Objects

#### Step 5: Identity Resolution — FULLY PROGRAMMATIC (SF CLI + browser for Basic Settings)
- **Method**: `sf api request rest "/services/data/v66.0/ssot/identity-resolutions" --method POST`
- **Shape of success**: a PUBLISHED Individual ruleset + a PUBLISHED Account ruleset, each with unified profiles > 0 (counts in `org-state/<alias>.md`)
- **Key finding**: the Individual IR ruleset is usually already created during Data Cloud setup — it gets auto-detected by the Basic Settings page
- **Key finding**: Account IR requires `rulesetId` max 4 chars (e.g., "Acct") and `matchMethodType: "exact"` (NOT `exactnormalized` for account name fields)
- **Browser step**: After IR runs successfully, navigate to Basic Settings → Configure Identity Resolution Rulesets section → select both unified objects from dropdowns

#### Step 6: Data Graph — PROGRAMMATIC (CLI works)
- **Method**: `sf data360 data-graph create -f <def.json>` → builds to `status: ready`
- **The earlier "NPE / API broken" report was a misdiagnosis**: the NPE came from a node missing its
  `type` field, not the endpoint. Give every node a `type` and type-1 (batch) graphs build fine.
- **Canonical build path + payload gotchas**: `mce-plus-setup.md` Step 7. **Fallback** (only if the
  CLI is ever rejected): browser UI (Data Cloud app → Data Graphs → New).
- **Key finding**: the correct API field names were reverse-engineered (see Step 6 section above) but the server crashes with `INTERNAL_ERROR: null` regardless of payload for type 1 graphs

---

### Automation Classification

| Step | Human Required? | Agent Can Do It? | Method |
|------|----------------|-----------------|--------|
| 1. License Request | YES (Slack workflow) | Draft text only | Slack workflow form |
| 2. Permission Sets | NO | YES | `sf org assign permset` CLI |
| 3. Enable Marketing Cloud | NO | YES | Browser automation (MCP) |
| 4. Deploy Data Kits | NO | YES | Browser automation (MCP) |
| 5. Identity Resolution | NO | YES | `sf api request rest` + browser for Basic Settings |
| 6. Data Graph | NO | YES (CLI) | ✅ `sf data360 data-graph create -f <def.json>` (every node needs `type`); UI is fallback. See `mce-plus-setup.md` Step 7 |
| 7. Scoring Model | PARTIAL (🙋 last screen) | Wizard YES, ruleset picker NO | Agent drives wizard to Screen 2; ruleset comboboxes are shadow-DOM (invisible to a11y tree) → **human picks rulesets + clicks Create/Publish** |
| 8. Marketing Performance | NO | VERIFY-then-HUMAN | Verify not-already-installed first; the **Install** click is billing-impacting → hand to a human (see Step 8 warning) |
| 9. Einstein Features | NO | LIKELY YES | Browser automation (MCP) — TBD |
| 10. Campaign Agent | NO | YES | `agentforce-generate` skill |

**Key Insight**: With browser automation, the agent can do almost everything. Known exceptions that
still need a human: Step 1 (license request), the Step 7 Scoring Model **ruleset picker** (shadow-DOM
comboboxes the a11y tree can't reach), and the Step 8 Marketing Performance **Install** click
(billing-impacting). The rest of the "manual UI steps" are NOT manual when the agent has browser control.

---

### Browser Automation Prerequisites

For the agent to perform UI steps, it needs:
1. **MCP browser tools** loaded (`mcp__plugin_browser_browser__*`)
2. **Front-door login URL** from `sf org open -o <alias> --url-only` (no password needed, uses CLI auth token)
3. **Accessibility tree navigation** — use `browser_a11y_tree` to find elements, `browser_click` to interact
4. **Session refresh awareness** — after permission set changes, you MUST get a new front-door URL for the browser session to pick up the new permissions

---

### Browser Automation Tips and Tricks (Learned the Hard Way)

These are critical lessons for any agent doing Salesforce UI automation:

#### 1. NEVER guess URLs — always navigate via the sidebar tree
Salesforce Setup page URLs are NOT predictable. Patterns like `/lightning/setup/CdpDataGraph/home` or `/lightning/setup/MCAdvancedBasicSettings/home` do NOT work. **Always**:
1. Navigate to Setup Home: `https://<INSTANCE>.lightning.force.com/lightning/setup/SetupOneHome/home`
2. Find the Quick Find searchbox OR expand the left sidebar tree
3. Click through the tree hierarchy to reach your target page

#### 2. Use the accessibility tree, not screenshots, for navigation
- `browser_a11y_tree` with `query` parameter is the fastest way to find clickable elements
- Screenshots are for visual confirmation ONLY — don't use them to find elements
- Tree items have `backendDOMNodeId` — use these for `browser_click`
- Use `root_id` parameter to drill into a subtree without loading the full page tree

#### 3. The Setup sidebar tree structure (confirmed 2026-06-30)
```
Platform Tools
  └── Marketing Cloud
      └── Assisted Setup
          ├── Assistant Home
          ├── Basic Settings          ← IR, Data Kits, Enable MC
          ├── Channels
          ├── Einstein & Agentforce
          ├── Marketing Cloud Engagement
          ├── Reporting and Optimization  ← Scoring Rules, Data Graph personalization
          └── User Access
      └── Marketing Features          ← Marketing Performance install
  └── Data Cloud                      ← Data Graphs might live here
  └── Personalization                 ← May also have Data Graph config
```

#### 4. Quick Find searchbox has two IDs — use the RIGHT one
The Setup page has TWO search boxes:
- "Search Setup" (top bar, combobox role) — searches ALL of Setup globally
- "Quick Find" (left sidebar, searchbox role) — filters the sidebar tree only
Use the sidebar Quick Find (role: `searchbox`, name: `Quick Find`) to filter the tree. Use its `backendDOMNodeId` (changes per page load — always re-query with `browser_a11y_tree`).

#### 5. Front-door URLs expire
- `sf org open --url-only` generates a one-time-use OTP URL
- If the browser session expires (hours of inactivity), you MUST generate a NEW front-door URL
- After navigating to the front-door URL, wait for redirect to `lightning.force.com` domain before proceeding
- Navigation to `.my.salesforce.com` after login may cause ERR_ABORTED — always use the Lightning domain: `https://<INSTANCE>.lightning.force.com/...`

#### 6. Page load timing
- After clicking a Setup tree item, the right panel loads asynchronously
- Use `browser_wait` with a `selector` matching expected content (e.g., `"Basic Settings"`)
- Set timeout to 10-15 seconds — some Setup pages are slow
- If timeout hits, check `browser_a11y_tree` — the content may have loaded but under a different label

#### 7. The "Page not found" trap
If you navigate directly to a Setup URL slug and get "Page not found":
- The page either doesn't exist in this org/edition
- Or the URL slug is wrong (Salesforce changes these between releases)
- **NEVER keep guessing URL variations** — go back to Setup Home and navigate via the tree
- Use Quick Find to search for the feature name in the sidebar

#### 8. Accessibility tree quirks with Salesforce
- "Not Started" / "Not Deployed" text in a11y tree may be stale — always verify with a screenshot
- Green checkmarks show as "Completed" in heading roles
- Buttons inside collapsible sections may not appear in the tree until the section is expanded
- Lightning components load lazily — wait 2-3 seconds after navigation before querying the tree

#### 9. Instance domain format
- Setup pages: `https://<INSTANCE>.lightning.force.com/lightning/setup/<SLUG>/home`
- App pages: `https://<INSTANCE>.lightning.force.com/lightning/o/<OBJECT>/home`  
- This org's instance: `<instance>`
- NEVER navigate to `.my.salesforce.com` URLs after login — they redirect and may fail

---

## Troubleshooting

| Error | Cause | Fix |
|-------|-------|-----|
| MCA objects not found (`NOT_FOUND`) | Licenses not provisioned | Submit license request (Step 1) |
| Permission denied on MCA objects | PSL active but no permission set assigned | Assign MarketingCloudAdmin (Step 2) |
| Basic Settings shows incomplete sections | Missing perm set or Data Cloud not fully provisioned | Check Step 2 + Step 3 |
| Data Kits "Update" button greyed out | Prerequisites not met on Basic Settings | Complete all prior green checkmarks first |
| Data Kit deployment errors on Flow kit | Known intermittent issue | Click "Retry" — it only reruns failed kits |
| Identity Resolution returns empty | ContactPointEmail has no data | Verify `ssot__ContactPointEmail__dlm` has records |
| Data Graph creation fails (API) | No Unified Individual exists | Complete IR (Step 5) first |
| Data Graph API returns `INTERNAL_ERROR: null` | A node in the payload is **missing its `type` field** (NOT a platform bug — this was long misdiagnosed as a broken type-1 API) | Add `type` to every node (root + relateds): `derived`/`bridge`/`standard`/`custom`/`calculated`. Then `sf data360 data-graph create -f <def.json>` builds. See `mce-plus-setup.md` Step 7 |
| Data Graph API "Unrecognized field" | Wrong field names (see Step 6 for correct schema) | Use: `name`, `label`, `dataspaceName` (lowercase s), `type` (integer), `primaryObjectName`, `sourceObject.name`, `sourceFieldName` |
| Data Graph API "DataspaceName required" | Using `dataSpaceName` (capital S) or omitting field | Use `dataspaceName` (all lowercase 's' in space) |
| Marketing Performance install greyed out | Data Kits not yet deployed | Wait for Step 4 to complete |
| Einstein Send Time "In Progress" forever | Normal — takes 72 hours to fully activate | Just wait |
| "This data has masking applied" on Data Graph | Known bug with DataKit-deployed graphs | Workaround: clone the graph in UI |

---

## What Cannot Be Automated (and why)

**With browser automation (MCP browser tools), the agent can drive nearly every step.** Three need a human: the license request (Step 1, a Slack workflow form that rejects bot submissions), the **ruleset picker** on the Step 7 Scoring Model wizard (shadow-DOM comboboxes the a11y tree can't reach — agent drives the wizard up to that screen, human picks the rulesets + clicks Create/Publish), and the billing-impacting **Install** click for Marketing Performance (Step 8 — the agent verifies state and drafts, but a human confirms the click).

| Step | Why it was thought to need manual UI | Agent workaround |
|------|--------------------------------------|-----------------|
| Install Data Kits (Step 4) | No public API | ✅ Agent clicks "Update" via browser automation |
| Create + Publish Scoring Model (Step 7) | No API; wizard's ruleset dropdowns are shadow-DOM | ⚠️ **Partly human** — agent drives the wizard (name, People+Account, Next); the two IR-ruleset comboboxes don't surface in the a11y tree, so a human picks the rulesets, clicks Create, then Publish |
| Install Marketing Performance (Step 8) | Package install button | ⚠️ **Human-gated** — the Install click is billing-impacting; agent VERIFIES it isn't already installed, then hands the click to a human (matches MCE+ guide Step 5). Do NOT re-click on an already-installed org. |
| Einstein Feature Manager toggles (Step 9) | Setup toggles | ✅ Agent can click via browser automation (TBD) |
| Link Data Graph in Basic Settings (Step 6 final) | Dropdown selection | ✅ Agent can select via browser automation (TBD) |

**What ACTUALLY cannot be automated:**
| Step | Why | True workaround |
|------|-----|-----------------|
| License Request (Step 1) | Slack interactive form rejects bot submissions | Human must submit; agent drafts the text |
| Scoring Model ruleset picker (Step 7) | The two IR-ruleset dropdowns are `lightning-combobox` in shadow DOM — invisible to the a11y tree, no clickable handle | Agent drives the wizard to Screen 2; human selects the Individual + Account rulesets, clicks Create, then Publish. Retry automation next release. |

---

## Quick Reference: Agent Execution Playbook

> Order of operations. On a Q-Brix'd org, VERIFY each item first and skip what already passes;
> on a bare org, execute each. Record results in `org-state/<alias>.md` — the boxes below are the
> *procedure*, not a status tracker.

```
FULL MCA SETUP — AGENT DOES EVERYTHING (except Step 1):
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

PREREQUISITES:
  • Human submitted license request via Slack (Step 1)
  • MCP browser tools available (mcp__plugin_browser_browser__*)
  • SF CLI authenticated to target org

PHASE 1 — PROGRAMMATIC (SF CLI, no browser needed):
  • sf org assign permset --name MarketingCloudAdmin -o <org> --json
  • sf org assign permset --name MarketingCloudManager -o <org> --json

PHASE 2 — BROWSER AUTOMATION (agent uses MCP browser tools):
  • Get front-door URL: sf org open -o <org> --url-only
  • Navigate browser to front-door URL (authenticates session)
  • Go to Setup → Marketing Cloud → Assisted Setup → Basic Settings
  • Select Data Space from dropdown → "default" → Confirm modal
  • Click "Enable Marketing Cloud" → wait for 3 sub-tasks
  • Click "Update" for Data Kits → confirm modal → wait 20-30 min
  • Publish Scoring Rules (Step 7 — after data kits)
  • Install Marketing Performance (Step 8 — after data kits; ⚠️ verify-first, then HUMAN clicks Install — billing-impacting)
  • Enable Einstein Segment Creation (Step 9c)
  • Enable Send Time Optimization (Step 9d)
  • Link Data Graph in personalization dropdown (Step 6 final)

PHASE 3 — PROGRAMMATIC (SF CLI, after data kits deployed):
  • sf api request rest /ssot/identity-resolutions --method POST (Step 5 - Individual + Account)
  • Verify Unified Individual + Account rulesets PUBLISHED with profiles > 0
  • Create Data Graph via browser automation (Step 6 — API broken)
  • Create Campaign Agent via agentforce-generate (Step 10)

TOTAL HUMAN INTERACTION NEEDED: Step 1 only (Slack form submission)
TOTAL AGENT TIME: ~5 min active + 30 min waiting for Data Kits
```

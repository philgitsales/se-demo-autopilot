# Setup Guide: Marketing Cloud Engagement+ (MCE+)

> **What this does**: Stands up Marketing Cloud Engagement+ on a Q-Brix'd SDO — connects MC Engagement to Data Cloud, ingests MC data (bundles, data kits, MC data streams), installs Marketing Performance dashboards, and configures the Identity Resolution + Data Graph needed for personalization and Flow decisioning.
>
> **Source**: Winter '26 Marketing Cloud Engagement+ Setup Guide (internal, Slack file `F09BLQQ71FB`).
> **Companion**: `data-cloud-to-marketing-cloud.md` covers the *outbound* path (DC segments → MC Data Extensions). This guide covers *setup + inbound* (MC Engagement data → Data Cloud).
> **Org**: `qbrix_sdo` — `00DKa00000feW6HMAU`

---

## Status Legend
- ✅ Done & verified on `qbrix_sdo`
- 🔲 Not yet executed
- ⚠️ UI-gated (cannot be fully automated) — reason noted

---

## Prerequisites

- Q-Brix'd SDO provisioned **after Mon Nov 10, 2025** (earlier SDOs lack the MCE+ licenses).
- Data Cloud provisioned & populated (see `data-cloud.md` + `post-data-cloud-deployment-optimizations.md`).
- An MC Engagement user with: **Marketing Cloud Admin** role, **Administrator** role, **API User** enabled, **Enterprise 2.0** account type. (Verify in MC Engagement > Setup > Users.)

---

## Step-by-Step

### Step 1 — Apply Permission Sets  ✅ (pre-done by Q-Brix)

Required perm sets: **Marketing Cloud Admin**, **Data Cloud Architect**, **Tableau Next Included App Business User**.

**Programmatic method** (if not already assigned):
```bash
sf org assign permset -o <org> -n MarketingCloudAdmin GenieAdmin TableauEinsteinIncludedAppBusinessUser
```

**Verify:**
```bash
sf data query -o <org> -q "SELECT PermissionSet.Label FROM PermissionSetAssignment WHERE Assignee.Username = '<user>'"
```

**What we actually did (2026-07-06):** Nothing needed — Q-Brix pre-assigned all three (`MarketingCloudAdmin`, `GenieAdmin` = Data Cloud Architect, `TableauEinsteinIncludedAppBusinessUser`), plus ~15 more MC/DC/Tableau sets. Fully programmable if ever required. **UI not needed.**

---

### Step 2 — Setup Data Cloud  ✅ (done in prior workstream)

Guide says: Setup gear → Data Cloud Setup → Get Started (~20 min async).

**What we actually did:** Already complete via the `qbrix-audit` workstream Phases 1–4 — streams run, profile DMOs populated (Individual 521, Account 91, Lead 377), IR ruleset `IND1` published (501 unified profiles), proof segments built. See `docs/post-data-cloud-deployment-optimizations.md`. Note: our `IND1` ruleset is email/phone matching; **Step 6 below adds a *separate* MC-Subscriber-Key ruleset** the guide calls for.

---

### Step 3 — Connect MC Engagement  ✅ (credentials done 2026-07-06)  ⚠️ ONE manual login required

**Why UI-gated:** OAuth handshake between the SF org and the MCE business unit — a browser credential entry + MFA that can't be replicated via API. **This is one-time per org**, not per-demo; once the connection + refresh token exist, the platform is usable programmatically thereafter.

#### THE FAST PATH (proven 2026-07-06 — do NOT waste time navigating the Assistant Home card tree)

The guide's prose route (Assistant Home → "Connect Data and Start Setup" card → Go to Setup → Go to Data Cloud Setup) is a maze of nested cards that dead-ends on a *Marketing Cloud Next email/SMS readiness* page (`UmaMarketingCloudEngagement` / `Connect Data`), which is the WRONG page. **Skip all of it.** The actual connector page — the one with the **New** button — is a direct URL:

```
https://<instance>.my.salesforce-setup.com/lightning/setup/MultipleMcSetup/home
```
(for qbrix_sdo: `https://storm-87f555d72a0e6b.my.salesforce-setup.com/lightning/setup/MultipleMcSetup/home`)

> ⚠️ **Wrong pages that look right (do not use):**
> - `/lightning/setup/UnifiedMarketingAssistantHome/home` → the Assistant Home card maze
> - `/lightning/setup/UmaMarketingCloudEngagement/home` (aka "Connect Data") → MC-Next email/SMS **domain-sharing** readiness (two "Manage" buttons for domains/SMS codes) — NOT the connector
> - `/lightning/setup/CDPSetupHome/home` → Data Cloud Setup Home; its "Marketing Cloud Engagement" link also lands on the readiness page
> The ONLY page with the connection **New** button is `MultipleMcSetup/home`.

**EXACT STEPS (proven):**

1. **Bridge CLI auth into the browser** (browser MCP is not logged into the org). Mint a frontdoor URL and navigate to it:
   ```bash
   sf org open -o <org> --path "/lightning/setup/MultipleMcSetup/home" --url-only
   ```
   `browser_navigate` to the returned `https://<instance>/secur/frontdoor.jsp?otp=...&startURL=...` URL → lands authenticated directly on the connector page.
2. On the connector page, click **New** (a11y: `preset=interactive query="New"`). A modal **"Add a Connection"** opens with a single **Connection Name** textbox.
3. Type a name (we used `MCE Connection`) → click **Save**. Connection record is created immediately; the page now shows a 4-step wizard list.
4. The wizard has 4 rows: **1. Enter Credentials** (required), 2. Data Source Setup (optional), 3. Allow Profile BU Mapping (optional, locked), 4. Select Business Units to Activate (optional). Click **Manage** on **row 1 (Enter Credentials)**.
5. ⚠️ **MANUAL STEP — hand off to the human here.** The credential dialog is where the MC login + MFA happens. The agent cannot complete MFA. **The human enters MC Engagement user/password and completes the authenticator prompt.** (Our creds: MC user `mcdo-philip.kopp`, account "MedVet", MID 523019897.)
   - *Note:* clicking "Manage" via browser automation did not reliably surface the credential modal in our run — the human may need to click Manage themselves once on the page. Either way, **this whole row-1 credential step is the single manual touch in the entire MCE+ setup.**

**Prereqs the MC login user MUST meet (verify BEFORE the handshake — see verification block below):**
- Marketing Cloud **Admin** role + **Administrator** role
- **API User** enabled
- Account type **Enterprise 2.0**

#### Verify the MC user's prereqs PROGRAMMATICALLY (before the manual login)

Using the MC API creds in `config/.env` (`MC_CLIENT_ID/SECRET/AUTH_URL/REST_URL/SUBDOMAIN`), 3 of the 4 are checkable via SOAP; the two admin roles are not exposed and are confirmed implicitly (the handshake fails without them):
```bash
set -a; source config/.env; set +a
TOKEN=$(curl -s -X POST "${MC_AUTH_URL%/}/v2/token" -H "Content-Type: application/json" \
  -d "{\"grant_type\":\"client_credentials\",\"client_id\":\"$MC_CLIENT_ID\",\"client_secret\":\"$MC_CLIENT_SECRET\"}" \
  | python3 -c "import json,sys;print(json.load(sys.stdin).get('access_token',''))")
SOAP="${MC_SUBDOMAIN}.soap.marketingcloudapis.com"
# Account type → expect ENTERPRISE_2
# (Retrieve ObjectType=Account, Properties: ID, AccountType, Name, IsActive)
# AccountUser for the login user → expect IsAPIUser=true, ActiveFlag=true
# (Retrieve ObjectType=AccountUser, Properties: AccountUserID, UserID, Name, Email, IsAPIUser, ActiveFlag, DefaultBusinessUnit)
```
> **SOAP gotchas:** `IsActive` is NOT a valid AccountUser property (use `ActiveFlag`). Roles do NOT come back via `Roles.Role.Name` on AccountUser retrieve — don't chase it; the two admin roles are validated by the handshake itself.

**Verify the connection succeeded (after the manual login):**
```bash
# The definitive check — SSOT connection with connectorType filter:
sf api request rest "/services/data/v64.0/ssot/connections?connectorType=SalesforceMarketingCloud" -o <org>
# MktDataConnection count also jumps (0 → 2 in our run):
sf data query -o <org> -q "SELECT Id, Name, ConnectionType FROM MktDataConnection"
```

#### What we actually did (2026-07-06) ✅

- Verified MC user `mcdo-philip.kopp` (Phil Kopp) prereqs via SOAP: **IsAPIUser=true, ActiveFlag=true, Enterprise_2 account "MedVet" (MID 523019897)**. Admin roles unconfirmable via API but validated by the successful handshake.
- Navigated straight to `MultipleMcSetup/home` via frontdoor URL → **New** → named it **"MCE Connection"** → **Save** → wizard appeared.
- Clicked **Manage** on row 1; **the human completed the MC login + MFA manually** (the one manual step).
- **Connection confirmed:**

| Field | Value |
|---|---|
| SSOT Connection label / name | `MCE Connection` / `MCE_Connection` |
| SSOT Connection ID | `1WMKa000000Gpx3OAC` (1WM prefix) |
| EID | `523019897` (MedVet) |
| connectorType | `SalesforceMarketingCloud` |
| `MktDataConnection` count | 0 → **2** |

- **Still empty after auth** (the wizard's optional rows 2–4): `businessUnitsToDataSpaces: []`, `ingestionBusinessUnits: []`, `activationBusinessUnits: []`.

#### BU mapping — PROGRAMMATIC via connection PATCH (proven 2026-07-06) ✅ (activation) / ⚠️ (ingestion is UI/data-source-gated)

The wizard's row 4 ("Select Business Units to Activate") is **fully scriptable** through the SSOT connections PATCH endpoint. Row 2 ("Data Source Setup" = ingestion) is **not** reachable via this endpoint.

**Endpoint & schema (the 400 errors self-document it — each rejection names the next field):**
```bash
sf api request rest "/services/data/v64.0/ssot/connections/<CONNECTION_ID>" \
  --method PATCH --body "@patch.json" -o <org>
```
The PATCH input class is `MarketingCloudConnectionPatchInputRepresentation`. It does **NOT** accept the bare read field names (`ingestionBusinessUnits`, `businessUnitsToDataSpaces`) — those are GET-only. It accepts exactly these 8 write verbs:
`addBusinessUnitsToDataSpaces`, `removeBusinessUnitsToDataSpaces`, `addIngestionBusinessUnits`, `removeIngestionBusinessUnits`, `addActivationBusinessUnits`, `removeActivationBusinessUnits`, `connectorType`, `createProfileBuMappings`.
The `add*BusinessUnitsToDataSpaces` objects take `{ "mid": "<MID>", "dataspaceName": "<name>" }` (class `McBuToDataSpaceInputRepresentation` — NOT `businessUnit`/`dataSpace`).

**Activation BU — WORKS programmatically:**
```json
{ "connectorType": "SalesforceMarketingCloud",
  "addIngestionBusinessUnits": ["523019897"] }
```
→ Response provisions the BU under `activationBusinessUnits`:
`{ "id": "3khKa0000008OL8IAM", "label": "MedVet_523019897", "mid": "523019897", "name": "sfmc_523019897" }`.
This activation BU record is what a **DC→MC activation target** needs (the original "Phase 5" goal). ✅

**Ingestion BU + data-space mapping — BLOCKED via this endpoint (⚠️ UI / data-source-gated):**
- `addIngestionBusinessUnits` populates `activationBusinessUnits`, but `ingestionBusinessUnits` stays `[]` (the enterprise/parent MID resolves only as an activation BU here).
- `addBusinessUnitsToDataSpaces` returns `BAD_REQUEST — "No business unit configured for ingestion, Please add business unit/s for ingestion"` regardless of order. Same error twice → hard stop.
- **Why:** ingestion is registered through the wizard's **row 2 "Data Source Setup"** and the **Step 4 Marketing Data Kits**, not the connection record. The connection PATCH governs the *outbound/activation* side; ingestion/inbound is a separate guided-setup flow. Deferred to Step 4.

> **Bottom line for a fresh SDO:** after the one manual OAuth login, the **activation** BU can be set with a single PATCH (no UI). Ingestion/data-space mapping waits for Step 4 (data kits), so there's no extra manual touch here for the outbound activation path.

---

### Step 4 — Select Data Space + Install Marketing Data Kits  🔲

Guide: MC Engagement guided setup → **Basic Settings** → confirm a Data Space → Marketing Cloud app auto-installs → **Install** the Marketing Data Kits (one-click; auto-deploys data streams; ~20 min; retry on errors — flow data kit errors are non-blocking).

**Programmatic hypothesis:** Test whether data-kit install / stream deploy can be triggered via API or `sf data360`. Likely UI one-click.

**What we actually did:** _(to be filled in)_

---

### Step 4 — Select Data Space + Install Marketing Data Kits  🔲

Guide: MC Engagement guided setup → **Basic Settings** → confirm a Data Space → Marketing Cloud app auto-installs → **Install** the Marketing Data Kits (one-click; auto-deploys data streams; ~20 min; retry on errors — flow data kit errors are non-blocking).

**Programmatic hypothesis:** Test whether data-kit install / stream deploy can be triggered via API or `sf data360`. Likely UI one-click.

**What we actually did:** _(to be filled in)_

---

### Step 5 — Install Marketing Performance  🔲

Guide: Setup → Marketing Cloud → Marketing Features → **Marketing Performance** → Go to Data Streams → New → Marketing Cloud → map MC BUs to Data Space(s) → select **Email Studio start** bundle + **SFMC Journey Activity Run**; repeat for **MobileConnect** (required for SDO). Then **Install** the Marketing Performance app (3–5 min) → assign the permission set.

> ⚠️ Per guide "Demo Considerations": existing Data Cloud orgs with MCE-ingested data won't show in the new Reports/Dashboards until the 260 release.

**What we actually did:** _(to be filled in)_

---

### Step 6 — Create Identity Resolution Ruleset "MC Subscriber Key"  🔲

Distinct from any email/phone ruleset. Guide steps: Identity Resolutions → New → Create New Ruleset → Data Space + Primary DMO = **Individual** → name "MC Subscriber Key" → Configure Match Rules → Custom Rule → DMO = **Party Identification**, Field = **Identification Number**, Method = **Exact** → Party Identification Type = **Person Identifier**, Name = **MC Subscriber Key** → Save.

**Programmatic hypothesis:** We proved IR rulesets can be created/published via REST PATCH (see `data-cloud.md` Step 5 + `post-data-cloud-deployment-optimizations.md` Phase 3). Attempt REST first; the match criterion here is Party Identification / Identification Number rather than email/phone.

**What we actually did:** _(to be filled in)_

---

### Step 7 — Create Data Graph for Personalization  🔲

Guide: Setup → "Reporting and Optimization" → Customer Engagement → Configure Basic Personalization → **Go to Data Graphs** → Start From Scratch → Name "Marketing Content Personalization", Primary DMO = **Unified Individual** → add fields → add related objects (Unified Link Individual → Individual, Contact Point Email [Email Address], Contact Point Phone [Telephone Number], optionally Email/Message Engagement, Marketing Journey Activity Run) → **Save and Build** (Daily/Weekly refresh). Then back to Customer Engagement → check **Configure Basic Personalization** → select the new Data Graph.

**Programmatic hypothesis:** Test Data Graph creation via metadata/REST. May be UI-only.

**What we actually did:** _(to be filled in)_

---

## Programmatic vs. UI — Summary

| Step | Automatable? | Method | Notes |
|---|---|---|---|
| 1 Permission Sets | ✅ Yes | CLI `sf org assign permset` | Q-Brix pre-did it |
| 2 Data Cloud Setup | ⚠️ Partial | streams UI-gated, rest CLI/REST | done in prior workstream |
| 3 Connect MC Engagement | ⚠️ 1 manual login | direct URL `MultipleMcSetup/home` + New/Save programmatic; row-1 credential login is manual; **activation BU set via PATCH** | one-time per org; MFA. Activation BU ✅ scriptable; ingestion BU + data-space mapping defer to Step 4 (data kits) |
| 4 Data Kits | ❓ TBD | | |
| 5 Marketing Performance | ❓ TBD | | |
| 6 IR "MC Subscriber Key" | ❓ likely REST | | |
| 7 Data Graph | ❓ TBD | | |

---

## Troubleshooting

| Error / Symptom | Cause | Fix |
|---|---|---|
| Assistant Home cards / `UmaMarketingCloudEngagement` never show a connection "New" button | Those are MC-Next readiness pages, not the connector | Go directly to `/lightning/setup/MultipleMcSetup/home` |
| PATCH `JSON_PARSER_ERROR: Unrecognized field "ingestionBusinessUnits"` | GET read-field names aren't valid PATCH input | Use the `add*`/`remove*` write verbs (see BU-mapping block) |
| PATCH `JSON_PARSER_ERROR: Unrecognized field "businessUnit"` | Wrong nested key in data-space object | Use `{ "mid": ..., "dataspaceName": ... }` |
| PATCH `BAD_REQUEST — No business unit configured for ingestion` | Data-space mapping requires an *ingestion* BU, which this endpoint won't set for the enterprise MID | Do ingestion/data-space mapping via wizard row 2 / Step 4 data kits, not the connection PATCH |
| SOAP `The Request Property(s) IsActive do not match ... AccountUser` | Wrong property name | Use `ActiveFlag` |

---

## What We Actually Did (chronological)

- **2026-07-06** — Guide created. Verified Steps 1 (perm sets) & 2 (Data Cloud) already satisfied. Confirmed Step 3 not started (`MktDataConnection` = 0). Paused before Step 3 OAuth for credential handling.
- **2026-07-06** — Step 3 credentials **DONE**. Key discovery: the connector "New" button lives at `/lightning/setup/MultipleMcSetup/home`, NOT the Assistant Home card maze or the `UmaMarketingCloudEngagement` readiness page. Created connection "MCE Connection" (`1WMKa000000Gpx3OAC`); human did the one manual MC login + MFA. Verified MC user prereqs via SOAP first. Connection confirmed via `/ssot/connections?connectorType=SalesforceMarketingCloud`.
- **2026-07-06** — Step 3 BU mapping investigated. MC side has one BU: enterprise `MedVet` (MID 523019897). **Activation BU is fully programmable** via connection PATCH (`addIngestionBusinessUnits: ["523019897"]` → provisions activation BU `sfmc_523019897` / `3khKa0000008OL8IAM`) — this satisfies the DC→MC activation-target need. **Ingestion BU + data-space mapping is NOT settable via this endpoint** (returns "No business unit configured for ingestion"); it belongs to wizard row 2 / Step 4 data kits. Reverse-engineered the full PATCH schema from the 400 errors (documented above).

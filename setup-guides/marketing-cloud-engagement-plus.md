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

## ⚠️ Recommended Sequencing — do MCA FIRST, then MCE+ (learned 2026-07-07)

**The correct order is: fully set up Marketing Cloud Advanced (MCA) first, THEN install MCE+ and integrate it into MCA's existing Data Graph and Identity Resolution — not the other way around.** (Confirmed by colleagues 2026-07-07.)

**We built this org backwards** — Data Cloud → MCE+ (including the Step 6 IR ruleset and Step 7 Data Graph) *before* MCA was verified complete. That's acceptable for the current demo, but it's why we have an open **identity-model fragmentation** concern (two unified-individual DMOs, two rulesets — see below and the workstream Notes). MCE+ should have *added its match keys and related objects into MCA's canonical graph + IDR*, not stood up parallel ones.

**For a fresh SDO / next dev round, the intended order is:**
1. **Data Cloud** to completion & verification (streams run, DMOs populated).
2. **MCA** fully set up & verified — this establishes the **canonical** Identity Resolution ruleset and Data Graph.
3. **MCE+** installed and integrated *into* MCA's existing graph + IDR (add subscriber-key match rule to MCA's ruleset; add MC engagement relateds to MCA's graph) — rather than creating separate MCE+-specific identity objects.

**Consequence for this org:** the Step 6 ruleset (`MC Subscriber Key`) and Step 7 Data Graph (`Individual_360_Personalization`, rooted on the IND1 email/phone unified individual) may need to be **folded into MCA's canonical objects** during the MCA workstream. Treat them as provisional until the MCA audit settles the canonical identity model.

---

## 🚩 KNOWN ISSUE — Connection configured, but NO Marketing Cloud data streams exist (open, 2026-07-06)

**Symptom:** After completing Step 3 (connection + ingestion BU + data-space mapping ALL confirmed via API) AND Step 4/5 showing "Create Data Streams for MCE = Completed," Data Cloud still shows **72 data streams, all `SalesforceDotCom`/`IngestApi` (CRM) — ZERO from the Marketing Cloud / ExactTarget connector.** No MCE engagement data is flowing.

**What we verified is fully configured:**
- `ingestionBusinessUnits`: `sfmc_523019897` ✅ (set by the UI wizard "select BUs to ingest")
- `businessUnitsToDataSpaces`: `X523019897_default` → data space `0wSKa000000kCrmMAE` ✅ (set via API PATCH — see note below)
- `activationBusinessUnits`: `sfmc_523019897` ✅

**Key finding:** Configuring the connection (BU + bundles + data-space mapping) is **necessary but NOT sufficient** — it does **not** create or run the actual data streams. Stream *creation* from the selected bundles, and stream *running*, are separate steps that did not happen automatically. The Marketing-Performance page's "**Create Data Streams for Marketing Cloud Engagement = Completed**" checkmark is **misleading**: it reports the prereq as satisfied while producing zero streams.

**Ordering discovery (important):** the data-space mapping PATCH (`addBusinessUnitsToDataSpaces`) that hard-failed earlier with *"No business unit configured for ingestion"* **succeeded immediately once the UI had set the ingestion BU.** So the dependency chain is: **UI sets ingestion BU → THEN data-space mapping works (API or UI) → THEN streams must still be created + run separately.**

**MCA vs. MCE — why this is confusing (per user, correct):**
- The July 2 Q-Brix run installed **Marketing Cloud Advanced (MCA)** — "Marketing Cloud on Core," running natively on the SDO on Data Cloud. The **data kits** (Step 4) are MCA's *on-core Data Cloud model* (DMOs/fields/mappings) — that's why they show "Deployed July 2" even though the MCE connection is brand new. They're empty model scaffolding.
- **Marketing Cloud Engagement (MCE / ExactTarget)** is a *separate platform* (`mc.exacttarget.com`, MID 523019897 "MedVet"). **MCE+ (Step 3) is the bridge** that pipes ExactTarget data into that on-core model.
- So "kits deployed" (model ready) ≠ "MCE data flowing." The missing MC streams are the gap between the two.

**Next actions to investigate (deferred):**
1. Find where MCE bundle → data stream *creation* actually happens (Marketing Performance "Go to Data Streams → New → Marketing Cloud" may be the real creator, distinct from the "Completed" checkmark; or a data-kit deploy tied to the ingestion BU).
2. Once streams exist, run them (async, likely UI — same as the CRM streams in the DC-optimization Phase 1).
3. Re-verify: `sf data360 data-stream list` should then show `MarketingCloud`/`ExactTarget`-connector streams populating engagement DMOs.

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

**Ingestion BU — must be set via the UI wizard (⚠️):**
- `addIngestionBusinessUnits` via PATCH populates `activationBusinessUnits` only — `ingestionBusinessUnits` stays `[]` (the enterprise/parent MID resolves as an activation BU via API). **The UI wizard's "select BUs to ingest data from" is what actually sets `ingestionBusinessUnits`** (confirmed 2026-07-06: after the human clicked through Data Source Setup + BU selection, `ingestionBusinessUnits` showed `sfmc_523019897`).

**Data-space mapping — programmatic, but ONLY after the ingestion BU is set (✅ ordering matters):**
- `addBusinessUnitsToDataSpaces` returns `BAD_REQUEST — "No business unit configured for ingestion"` if attempted *before* the ingestion BU exists (this blocked us initially).
- **Once the UI set the ingestion BU, the same PATCH succeeded** → `businessUnitsToDataSpaces` = `X523019897_default` → data space `0wSKa000000kCrmMAE`:
```json
{ "connectorType": "SalesforceMarketingCloud",
  "addBusinessUnitsToDataSpaces": [ { "mid": "523019897", "dataspaceName": "default" } ] }
```

> **Dependency chain:** UI sets ingestion BU → THEN data-space mapping works (API PATCH or UI). **BUT** even with all three (ingestion BU + data-space mapping + activation BU) configured, **no MC data streams are created/running** — see the 🚩 KNOWN ISSUE at the top of this guide. Connection config ≠ data flowing.

---

### Step 4 — Select Data Space + Install Marketing Data Kits  ✅ (pre-done by Q-Brix)

Guide: MC Engagement guided setup → **Basic Settings** → confirm a Data Space → Marketing Cloud app auto-installs → **Install** the Marketing Data Kits (one-click; auto-deploys data streams; ~20 min; retry on errors — flow data kit errors are non-blocking).

#### The page (proven 2026-07-06)

Frontdoor to the guided-setup hub, then the left nav: **Marketing Cloud → Assisted Setup → Basic Settings**.
```bash
sf org open -o <org> --path "/lightning/setup/UnifiedMarketingAssistantHome/home" --url-only
```
`browser_navigate` to the frontdoor URL → in the left nav click **Basic Settings** (NOT the "Go to Basic Settings" external-link button on the hub card — that one didn't navigate for us).

Basic Settings has three cards:
1. **Enable Marketing Cloud** — button shows **"Enabled"** (already on).
2. **Deploy Data Streams** (the Marketing Data Kits) — a progress ring + **"Update"** button. Clicking the card body opens a panel listing every kit with a per-kit status (`Deployed` / `Update Available` / `Not Deployed`).
3. **Configure Identity Resolution Rulesets** — has a **"Generate Ruleset"** shortcut (this is the Step 6 entry point; see Step 6).

#### Programmatic check first

- `sf data360 data-kit` CLI exists but only exposes `status` / `dependencies` / `undeploy` — **no `install`/`deploy` verb**. So triggering a kit install is UI-only.
- No SSOT REST list endpoint for kits (`/ssot/marketing-data-kits` → `NOT_FOUND`; `/ssot/data-kits` hangs). Kits are packaged metadata (`DataKitObjectTemplate`/`DataKitObjectDependency`), not an SSOT resource.
- `sf data360 data-stream list` confirms current streams: **72 total, all `SalesforceDotCom`/`IngestApi` connectors** (the CRM kit); the MC-connector streams are created by these kits.

#### What we actually did (2026-07-06) ✅

**Q-Brix already did Step 4.** On Basic Settings for `qbrix_sdo`:
- **Data Space** combobox already = **`default`** (our data space) — no change needed.
- **Marketing Cloud** already **Enabled**.
- **Marketing Data Kits: 12 of 13 show `Deployed` / `Complete`** — Sales, Marketing Setup Objects, Consent Objects, Flows Integration, SMS Channel, WhatsApp Channel, Mobile App Messaging, RCS Channel, + 4 more — all "Last updated July 02, 2026" (the Q-Brix provisioning date). Progress ring = **96.15%**.
- The **Email Channel Data Kit** is also deployed (status `Complete`) but flags **`Update Available`** — a newer kit *version*, not a failed/missing install. Clicking **Update** once did not visibly trigger a redeploy (row stayed `Update Available`); per the hard-stop rule we did not re-click. **This is a non-blocking cosmetic version bump.**

> **Bottom line for a fresh SDO:** Step 4 is effectively **pre-provisioned by Q-Brix** — data space confirmed, MC enabled, all required kits deployed. No manual action required. (If a kit ever shows `Not Deployed`, the manual fix is: Basic Settings → Deploy Data Streams card → **Update**, then retry on error — up to ~30 min async.)

---

### Step 5 — Install Marketing Performance  ✅ (prereqs pre-done by Q-Brix; Install click done by human, confirmed 2026-07-07)

Guide: Setup → Marketing Cloud → Marketing Features → **Marketing Performance** → Go to Data Streams → New → Marketing Cloud → map MC BUs to Data Space(s) → select **Email Studio start** bundle + **SFMC Journey Activity Run**; repeat for **MobileConnect** (required for SDO). Then **Install** the Marketing Performance app (3–5 min) → assign the permission set.

> ⚠️ Per guide "Demo Considerations": existing Data Cloud orgs with MCE-ingested data won't show in the new Reports/Dashboards until the 260 release.

#### The page (proven 2026-07-06)

From the guided-setup hub (`/lightning/setup/UnifiedMarketingAssistantHome/home`), left nav: **Marketing Cloud → Assisted Setup → Marketing Features → Marketing Performance**. The panel has three sections:
1. **Prerequisites** — a checklist. On `qbrix_sdo` **all items showed `Completed`**, including the guide's "**Create Data Streams for Marketing Cloud Engagement**" (the Email Studio start / SFMC Journey / MobileConnect bundles) — **Q-Brix already deployed these**, so the guide's "Go to Data Streams → New → select bundles" sub-flow was not needed. (Optional: Personalization, Web Tracking, Flow Performance — also `Completed`; Email/SMS Conversion Reporting toggles = Off.)
2. **Install Marketing Performance** — an **`Install`** button. ⚠️ On-screen warning: *"Using the Marketing Performance feature consumes Data Cloud credits, which can increase your bill."* This is the one deliberate action.
3. **Assign Marketing Performance Permissions** — needs **Tableau Next Included App Business User** perm set → **already assigned** (Step 1). ✅

#### Programmatic vs UI

The prereq data streams and permission set are already in place (both scriptable / pre-done). The **Install click itself is UI-gated** — no CLI/REST verb found for triggering the Marketing Performance app install.

> ⚠️ **Browser-automation caveat (proven 2026-07-06):** clicking the **Install** button via browser MCP (both by node ID and by aria-label) reported success but the button did **not** visibly change state — same friction pattern as the connection "Manage" button in Step 3. **Reliable path: the human clicks Install** while authenticated (they're already logged in from Step 3). After clicking, the install runs 3–5 min async; watch the Setup notifications (bell) for a Marketing Performance / Data Cloud completion notice.

**What we actually did (2026-07-06):** Navigated to the Marketing Performance panel; confirmed **all prerequisites `Completed`** (incl. MCE data-stream bundles — Q-Brix pre-deployed) and the **permission set already assigned**. Attempted the **Install** click via automation twice — button unresponsive to CDP clicks (hard-stop honored). **Handed the single Install click to the human.**

**✅ CONFIRMED COMPLETE (2026-07-07):** Returned to the Marketing Cloud setup assistant hub → Channels and Analytics. The **Marketing Performance card now shows a green checkmark + "1 of 1 Steps Completed"** (was pending/unconfirmed last session) — Salesforce's own guided-setup completion indicator. The human clicked Install between sessions. **Do NOT click Install again — it's already installed; re-clicking would be the credit-consuming action.** The "Update Available" badge persists but is the same non-blocking cosmetic flag as the Email kit (not a blocker).
> ⚠️ Verification caveat: could not drill *into* the panel to see the button literally read "Installed" — the "Set Up Marketing Performance" button is the same UI element that's unresponsive to browser automation (documented). The green check + 1/1 on the hub card is the authoritative completion signal used instead.

---

### Step 6 — Create Identity Resolution Ruleset "MC Subscriber Key"  ✅ FULLY PROGRAMMATIC (REST, 2026-07-06)

Distinct from any email/phone ruleset. Guide steps: Identity Resolutions → New → Create New Ruleset → Data Space + Primary DMO = **Individual** → name "MC Subscriber Key" → Configure Match Rules → Custom Rule → DMO = **Party Identification**, Field = **Identification Number**, Method = **Exact** → Party Identification Type = **Person Identifier**, Name = **MC Subscriber Key** → Save.

**✅ Done end-to-end via REST — no UI needed.** Created ruleset `MC Subscriber Key` (`1irKa0000008Pw5IAE`) and it **auto-published + auto-ran** (job went to `IN_PROGRESS` within ~20s, same behavior as `IND1`). `doesRunAutomatically: true`.

**The working POST** (`POST /services/data/v64.0/ssot/identity-resolutions`):
```json
{
  "label": "MC Subscriber Key",
  "description": "Identity Resolution for MC Engagement Subscriber Key (Party Identification / Person Identifier)",
  "configurationType": "individual",
  "doesRunAutomatically": true,
  "matchRules": [{
    "label": "MC Subscriber Key",
    "criteria": [{
      "entityName": "ssot__PartyIdentification__dlm",
      "fieldName": "ssot__IdentificationNumber__c",
      "matchMethodType": "exact",
      "caseSensitiveMatch": false,
      "shouldMatchOnBlank": false,
      "partyIdentificationInfo": { "partyName": "MC Subscriber Key" }
    }]
  }],
  "reconciliationRules": [{
    "entityName": "ssot__Individual__dlm", "ruleType": "lastupdated",
    "shouldIgnoreEmptyValue": true, "sources": [], "fields": []
  }]
}
```

**Schema discovery (the errors self-documented it, like the connection PATCH):**
- A Party-Identification match criterion **requires** a nested **`partyIdentificationInfo.partyName`** (this is the guide's "Party Identification Type Name = MC Subscriber Key"). Omitting it → `INVALID_INPUT: partyIdentificationInfo.partyName ... is empty`.
- Do **NOT** add `partyIdentificationType` inside it → `JSON_PARSER_ERROR: Unrecognized field "partyIdentificationType"`. `partyName` alone is accepted.
- Use `matchMethodType: "exact"` (not `exactnormalized`, which is for email/phone).
- Field names: `ssot__PartyIdentification__dlm` / `ssot__IdentificationNumber__c`.

**Verify:**
```bash
sf api request rest "/services/data/v64.0/ssot/identity-resolutions/1irKa0000008Pw5IAE" -o <org>
# lastJobStatus: NEW → IN_PROGRESS → SUCCESS (auto)
```

> ⚠️ **Data caveat:** `ssot__PartyIdentification__dlm` currently has **0 rows** (no MC Subscriber Key data — tied to the 🚩 KNOWN ISSUE: no MCE data flowing). The ruleset config is correct and live, but it will resolve 0 profiles until MC engagement data lands in the PartyIdentification DMO. This is expected scaffolding, not a failure.

**What we actually did (2026-07-06):** POSTed the ruleset via REST (3 attempts — the first two surfaced the `partyName` requirement and the rejected `partyIdentificationType` key). Ruleset `1irKa0000008Pw5IAE` created, auto-published, job `IN_PROGRESS`. Both rulesets now coexist: `Individual Identity Resolution` (`IND1`, email/phone, SUCCESS/501 profiles) + `MC Subscriber Key` (new).

---

### Step 7 — Create Data Graph for Personalization  ✅ FULLY PROGRAMMATIC (CLI, 2026-07-07)

Guide (UI path, for reference): Setup → "Reporting and Optimization" → Customer Engagement → Configure Basic Personalization → **Go to Data Graphs** → Start From Scratch → Name "Marketing Content Personalization", Primary DMO = **Unified Individual** → add fields → add related objects (Unified Link Individual → Individual, Contact Point Email [Email Address], Contact Point Phone [Telephone Number], optionally Email/Message Engagement, Marketing Journey Activity Run) → **Save and Build** (Daily/Weekly refresh). Then back to Customer Engagement → check **Configure Basic Personalization** → select the new Data Graph.

**What we actually did — NOT UI-only. `sf data360 data-graph create` works.**

```bash
sf data360 data-graph create -o qbrix_sdo -f data-cloud-setup/data-graph-individual-360.json --json
```

Created graph **`Individual_360_Personalization`** (`0g7Ka000000GoynIAC`), returned `status: "ready"` on the first try. Rooted on `UnifiedssotIndividualInd1__dlm` (501 profiles) with two unified contact-point relateds (Email, Phone). Definition file: `data-cloud-setup/data-graph-individual-360.json`.

**Verified:**
- `sf data360 data-graph get -o qbrix_sdo -n Individual_360_Personalization --json` → `status: ready`, both relationships intact (join `ssot__PartyId__c` → `ssot__Id__c`).
- Underlying joins resolve with data (SQL): email edge **501/501**, phone edge **521** rows across 501 individuals.

**⚠️ CRITICAL payload gotchas (the repo template `skills/data360-orchestrate/assets/definitions/data-graph.template.json` is a BROKEN stub — do not use it as-is):**
| Wrong (old template) | Correct (real `POST /ssot/data-graphs` body) |
|---|---|
| `developerName` + `displayName` | `name` + `label` |
| _(missing)_ | `type` (e.g. `"NONE"`), `primaryObjectName` (= root DMO), `dataspaceName: "default"` |
| field = `{"name": "ssot__Id__c"}` | field = `{"isKeyColumn", "sourceFieldName", "dataType", "isProjected", "keyQualifierName", "usageTag"}` |
| relatedObjects: `[]` (no join model) | each related node: `type` + `path: [{"fieldName","parentFieldName"}]` + `jsonPath` |
- `dataspaceName` (camelCase, lowercase `s`) in the graph body — NOT `dataSpaceName` like the activation payload uses.
- Every node needs `type` ∈ {`derived`,`bridge`,`standard`,`custom`,`calculated`}; a missing `type` makes create *succeed but silently fail to build*. `derived` = unified DMO, `bridge` = unified-link DMO, `calculated` = CI.
- `create --help` shows NO flags (oclif help stripped). Real flags come from the shared base: `-o` (required), `-f` (JSON file), `--api-version` (default 66.0). Authoritative flag docs: `sf data360 man data-graph create`.

**⚠️ Engagement not yet in the graph (v2):** `ssot__EmailEngagement__dlm` (6,243 rows) and `ssot__MessageEngagement__dlm` (12,247 rows) DO have data — this **corrects the "0 MC engagement" assumption** elsewhere in this guide. But their `ssot__IndividualId__c` joins to the **source** individual (`ssot__Individual__dlm`), NOT the unified root — proven 6,243/6,243 to source, 0/6,243 to unified. To attach them to a unified-rooted graph you must bridge-hop through `UnifiedLinkssotIndividualInd1__dlm` (`SourceRecordId__c` → `UnifiedRecordId__c` → unified `ssot__Id__c`, chain verified 6,243/6,243). Deferred to a v2 graph revision.

**Retrieval commands have a plugin gap (documented, hard-stopped):** `data-graph data` returns `400 "No request param provided"` and `data-graph data-by-id` only exposes `--name` while its endpoint needs two path params (`:dataGraphEntityName/:id`) — no way to pass the id. Use `get` + `metadata` for structure, and `query sql` joins to verify data resolution, until the plugin fixes these.

**⚠️ Identity-model note (ties to the open architectural concern):** this graph is rooted on the `IND1` (email/phone) unified individual, NOT the `MC Subscriber Key` ruleset's `UnifiedIndividual__dlm` (521 profiles, Step 6). If the canonical identity model changes during MCA setup, this graph's root may need to change too. See workstream Notes 2026-07-06.

---

## Programmatic vs. UI — Summary

| Step | Automatable? | Method | Notes |
|---|---|---|---|
| 1 Permission Sets | ✅ Yes | CLI `sf org assign permset` | Q-Brix pre-did it |
| 2 Data Cloud Setup | ⚠️ Partial | streams UI-gated, rest CLI/REST | done in prior workstream |
| 3 Connect MC Engagement | ⚠️ 1 manual login | direct URL `MultipleMcSetup/home` + New/Save programmatic; row-1 credential login is manual; **activation BU set via PATCH** | one-time per org; MFA. Activation BU ✅ scriptable; ingestion BU + data-space mapping defer to Step 4 (data kits) |
| 4 Data Kits | ✅ pre-done by Q-Brix | UI-only if ever needed (no CLI install verb) | data space `default` confirmed, MC enabled, 12/13 kits deployed; Email kit has cosmetic "Update Available" |
| 5 Marketing Performance | ⚠️ 1 UI click (done) | prereqs pre-done (streams + perm set); Install button is UI-only & unresponsive to automation | human clicked Install; ✅ confirmed complete 2026-07-07 (hub card green check, 1/1) |
| 6 IR "MC Subscriber Key" | ✅ Yes — REST | `POST /ssot/identity-resolutions` | fully programmatic; auto-publishes+runs; needs `partyIdentificationInfo.partyName`; `1irKa0000008Pw5IAE` |
| 7 Data Graph | ✅ Yes — CLI | `sf data360 data-graph create -o <org> -f <def.json>` | NOT UI-only. `Individual_360_Personalization` (`0g7Ka000000GoynIAC`) status `ready`. Repo template is a broken stub — see Step 7 payload gotchas |

---

## Troubleshooting

| Error / Symptom | Cause | Fix |
|---|---|---|
| Assistant Home cards / `UmaMarketingCloudEngagement` never show a connection "New" button | Those are MC-Next readiness pages, not the connector | Go directly to `/lightning/setup/MultipleMcSetup/home` |
| PATCH `JSON_PARSER_ERROR: Unrecognized field "ingestionBusinessUnits"` | GET read-field names aren't valid PATCH input | Use the `add*`/`remove*` write verbs (see BU-mapping block) |
| PATCH `JSON_PARSER_ERROR: Unrecognized field "businessUnit"` | Wrong nested key in data-space object | Use `{ "mid": ..., "dataspaceName": ... }` |
| PATCH `BAD_REQUEST — No business unit configured for ingestion` | Data-space mapping attempted before the ingestion BU exists | Set the ingestion BU FIRST via the UI wizard ("select BUs to ingest"), THEN the `addBusinessUnitsToDataSpaces` PATCH succeeds |
| Connection fully configured but **0 Marketing Cloud data streams** in Data Cloud | Connection config (BU + bundles + data-space map) does not create/run streams; the "Create Data Streams = Completed" checkmark is misleading | OPEN — see 🚩 KNOWN ISSUE at top of guide. Stream creation + run is a separate step still being investigated |
| SOAP `The Request Property(s) IsActive do not match ... AccountUser` | Wrong property name | Use `ActiveFlag` |
| `sf data360 data-graph create` — unsure of flags (`create --help` shows none) | oclif auto-help is stripped for all `create` subcommands | Flags come from shared base: `-o` (req), `-f` (JSON def), `--api-version` (default 66.0). Read `sf data360 man data-graph create` |
| Data graph `create` succeeds but never builds / stays empty | A node is missing its `type` field | Every node (root + relateds) needs `type` ∈ derived/bridge/standard/custom/calculated. Missing `type` = silent build failure |
| `sf data360 data-graph data` → `400 BAD_REQUEST "No request param provided"` | Plugin doesn't send the required query param for that endpoint | Plugin gap. Use `data-graph get -n <name>` for structure + `query sql` joins to verify data resolution |
| `sf data360 data-graph data-by-id --id ...` → `Nonexistent flag: --id` | Command only exposes `--name`, but endpoint needs two path params (`:dataGraphEntityName/:id`) — no id flag exists | Plugin gap; single-record graph fetch not possible via this command. Use `query sql` joins instead |

---

## What We Actually Did (chronological)

- **2026-07-06** — Guide created. Verified Steps 1 (perm sets) & 2 (Data Cloud) already satisfied. Confirmed Step 3 not started (`MktDataConnection` = 0). Paused before Step 3 OAuth for credential handling.
- **2026-07-06** — Step 3 credentials **DONE**. Key discovery: the connector "New" button lives at `/lightning/setup/MultipleMcSetup/home`, NOT the Assistant Home card maze or the `UmaMarketingCloudEngagement` readiness page. Created connection "MCE Connection" (`1WMKa000000Gpx3OAC`); human did the one manual MC login + MFA. Verified MC user prereqs via SOAP first. Connection confirmed via `/ssot/connections?connectorType=SalesforceMarketingCloud`.
- **2026-07-06** — Step 5 (Marketing Performance): all **prerequisites `Completed`** on `qbrix_sdo` — incl. the MCE data-stream bundles (Q-Brix pre-deployed) and the Tableau perm set (Step 1). Remaining = one **Install** click (warns it consumes Data Cloud credits). Automation clicks on the Install button were unresponsive (same as the Step 3 Manage button); handed the click to the human. Install completion pending.
- **2026-07-06** — Step 4 (Data Space + Marketing Data Kits) found **already provisioned by Q-Brix** (July 02). Basic Settings shows data space `default` confirmed, Marketing Cloud enabled, 12/13 kits `Deployed` (96.15% ring). Email Channel kit shows non-blocking `Update Available`. `sf data360 data-kit` CLI has no install verb → install is UI-only, but no install was needed. No manual touch for a fresh SDO.
- **2026-07-06** — Step 3 BU mapping investigated. MC side has one BU: enterprise `MedVet` (MID 523019897). **Activation BU is fully programmable** via connection PATCH (`addIngestionBusinessUnits: ["523019897"]` → provisions activation BU `sfmc_523019897` / `3khKa0000008OL8IAM`) — this satisfies the DC→MC activation-target need. **Ingestion BU + data-space mapping is NOT settable via this endpoint** (returns "No business unit configured for ingestion"); it belongs to wizard row 2 / Step 4 data kits. Reverse-engineered the full PATCH schema from the 400 errors (documented above).
- **2026-07-07** — Step 7 (Data Graph) **DONE — fully programmatic via CLI**, disproving the "may be UI-only" hypothesis. Ran a 4-agent read-only recon first (CLI invocation, canonical DMO, related objects, real payload schema) to author the definition right on the first `create`. Created `Individual_360_Personalization` (`0g7Ka000000GoynIAC`), `status: ready` on first attempt, rooted on `UnifiedssotIndividualInd1__dlm` (501) + unified Email/Phone contact points. Verified via `get` (structure) + `query sql` joins (email 501/501, phone 521). Key discoveries: the repo `data-graph.template.json` is a broken stub (wrong keys/field shape); every node needs a `type` or build silently fails; `dataspaceName` (not `dataSpaceName`); engagement DMOs DO have data (6,243 email / 12,247 message — corrects the stale "0 engagement" note) but need a bridge-hop to attach to a unified root (deferred to v2). Also found two plugin gaps in `data-graph data` / `data-by-id` (documented in troubleshooting). Definition saved at `data-cloud-setup/data-graph-individual-360.json`.

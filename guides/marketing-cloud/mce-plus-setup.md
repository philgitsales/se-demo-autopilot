# Setup Guide: Marketing Cloud Engagement+ (MCE+)

> **What this does**: Stands up Marketing Cloud Engagement+ on a Q-Brix'd SDO — connects MC Engagement to Data Cloud, ingests MC data (bundles, data kits, MC data streams), installs Marketing Performance dashboards, and configures the Identity Resolution + Data Graph needed for personalization and Flow decisioning.
>
> **Source**: Winter '26 Marketing Cloud Engagement+ Setup Guide (internal, Slack file `F09BLQQ71FB`).
> **Companion**: `data-cloud-to-marketing-cloud.md` covers the *outbound* path (DC segments → MC Data Extensions). This guide covers *setup + inbound* (MC Engagement data → Data Cloud).

> **This is org-agnostic procedure.** Whether a given org has completed these steps — and its
> concrete IDs (connection ID, activation-BU ID, ruleset IDs, data-graph ID, data-space ID),
> MC BU MID, MC login user, and profile counts — lives in `org-state/<alias>.md`, never here.
> Re-derive state with each step's VERIFY block against the org you're actually pointed at.

---

## ⚠️ Recommended Sequencing — do MCA FIRST, then MCE+ (colleague-confirmed)

**The correct order is: fully set up Marketing Cloud Advanced (MCA) first, THEN install MCE+ and integrate it into MCA's existing Data Graph and Identity Resolution — not the other way around.**

MCA establishes the **canonical** Identity Resolution ruleset and Data Graph. MCE+ should *add its match keys and related objects into MCA's canonical graph + IDR* rather than standing up parallel identity objects. If you build in the wrong order (MCE+'s Step 6 ruleset and Step 7 Data Graph *before* MCA is verified complete), you get **identity-model fragmentation** — two unified-individual DMOs, two rulesets — see the Known Issue below.

**Intended order for a fresh SDO:**
1. **Data Cloud** to completion & verification (streams run, DMOs populated).
2. **MCA** fully set up & verified — this establishes the **canonical** Identity Resolution ruleset and Data Graph. See `guides/marketing-cloud/mca-setup.md`.
3. **MCE+** installed and integrated *into* MCA's existing graph + IDR (add the subscriber-key match rule to MCA's ruleset; add MC engagement relateds to MCA's graph) — rather than creating separate MCE+-specific identity objects.

See `guides/MASTER-SETUP.md` for the full cross-product order.

---

## 🚩 KNOWN ISSUE — Configuring the connection does NOT create Marketing Cloud data streams

**Symptom:** After completing Step 3 (connection + ingestion BU + data-space mapping all confirmed via API) AND Step 4/5 showing "Create Data Streams for MCE = Completed," Data Cloud still shows **only `SalesforceDotCom`/`IngestApi` (CRM) streams — ZERO from the Marketing Cloud / ExactTarget connector.** No MCE engagement data is flowing.

**Key finding:** Configuring the connection (BU + bundles + data-space mapping) is **necessary but NOT sufficient** — it does **not** create or run the actual data streams. Stream *creation* from the selected bundles, and stream *running*, are separate steps that do not happen automatically. The Marketing-Performance page's "**Create Data Streams for Marketing Cloud Engagement = Completed**" checkmark is **misleading**: it reports the prereq as satisfied while producing zero streams.

**Ordering discovery (important):** the data-space mapping PATCH (`addBusinessUnitsToDataSpaces`) hard-fails with *"No business unit configured for ingestion"* if attempted before the ingestion BU is set. It **succeeds immediately once the UI has set the ingestion BU.** So the dependency chain is: **UI sets ingestion BU → THEN data-space mapping works (API or UI) → THEN streams must still be created + run separately.**

**MCA vs. MCE — why this is confusing:**
- A Q-Brix run installs **Marketing Cloud Advanced (MCA)** — "Marketing Cloud on Core," running natively on the SDO on Data Cloud. The **data kits** (Step 4) are MCA's *on-core Data Cloud model* (DMOs/fields/mappings) — that's why they can show "Deployed" (the Q-Brix provisioning date) even though the MCE connection is brand new. They're empty model scaffolding.
- **Marketing Cloud Engagement (MCE / ExactTarget)** is a *separate platform* (`mc.exacttarget.com`). **MCE+ (Step 3) is the bridge** that pipes ExactTarget data into that on-core model.
- So "kits deployed" (model ready) ≠ "MCE data flowing." The missing MC streams are the gap between the two.

**How to VERIFY whether streams are flowing (any org):**
```bash
# Shape of a problem: only CRM connectors, none from the MC/ExactTarget connector
sf data360 data-stream list -o <org> 2>/dev/null | grep -i "marketing\|exacttarget"
```

**Next actions to investigate when this bites:**
1. Find where MCE bundle → data stream *creation* actually happens (Marketing Performance "Go to Data Streams → New → Marketing Cloud" may be the real creator, distinct from the "Completed" checkmark; or a data-kit deploy tied to the ingestion BU).
2. Once streams exist, run them (async, likely UI — same as the CRM streams in the DC-optimization Phase 1).
3. Re-verify: `sf data360 data-stream list` should then show `MarketingCloud`/`ExactTarget`-connector streams populating engagement DMOs.

---

## Prerequisites

- Q-Brix'd SDO provisioned **after Mon Nov 10, 2025** (earlier SDOs lack the MCE+ licenses).
- Data Cloud provisioned & populated (see `guides/data-cloud/data-cloud.md` + `docs/post-data-cloud-deployment-optimizations.md`).
- An MC Engagement user with: **Marketing Cloud Admin** role, **Administrator** role, **API User** enabled, **Enterprise 2.0** account type. (Verify in MC Engagement > Setup > Users. Record the MC user, account name, and BU MID in `org-state/<alias>.md`.)

---

## Step-by-Step

### Step 1 — Apply Permission Sets

> **Q-Brix note:** usually pre-assigned. Run the VERIFY query first; assign only what's missing.

Required perm sets: **Marketing Cloud Admin**, **Data Cloud Architect** (`GenieAdmin`), **Tableau Next Included App Business User** (`TableauEinsteinIncludedAppBusinessUser`).

**Programmatic method** (if not already assigned):
```bash
sf org assign permset -o <org> -n MarketingCloudAdmin GenieAdmin TableauEinsteinIncludedAppBusinessUser
```

**Verify:**
```bash
sf data query -o <org> -q "SELECT PermissionSet.Label FROM PermissionSetAssignment WHERE Assignee.Username = '<username>'"
# Shape of success: all three sets present. A Q-Brix'd org typically has these + ~15 more MC/DC/Tableau sets.
```

Fully programmable if ever required — no UI needed.

---

### Step 2 — Setup Data Cloud

> **Prerequisite:** completed via the Data Cloud workstream — streams run, profile DMOs populated, an Individual IR ruleset published. See `guides/data-cloud/data-cloud.md` and `docs/post-data-cloud-deployment-optimizations.md`.

Guide says: Setup gear → Data Cloud Setup → Get Started (~20 min async).

> **Identity-model note:** the Data Cloud Individual ruleset is typically email/phone matching.
> **Step 6 below adds a *separate* MC-Subscriber-Key ruleset** the guide calls for — see the
> architectural concern in the sequencing section about folding it into MCA's canonical ruleset.

---

### Step 3 — Connect MC Engagement  (⚠️ ONE manual login required)

**Why UI-gated:** OAuth handshake between the SF org and the MCE business unit — a browser credential entry + MFA that can't be replicated via API. **This is one-time per org**, not per-demo; once the connection + refresh token exist, the platform is usable programmatically thereafter.

#### THE FAST PATH (do NOT waste time navigating the Assistant Home card tree)

The guide's prose route (Assistant Home → "Connect Data and Start Setup" card → Go to Setup → Go to Data Cloud Setup) is a maze of nested cards that dead-ends on a *Marketing Cloud Next email/SMS readiness* page (`UmaMarketingCloudEngagement` / `Connect Data`), which is the WRONG page. **Skip all of it.** The actual connector page — the one with the **New** button — is a direct URL:

```
https://<instance>.my.salesforce-setup.com/lightning/setup/MultipleMcSetup/home
```

> ⚠️ **Wrong pages that look right (do not use):**
> - `/lightning/setup/UnifiedMarketingAssistantHome/home` → the Assistant Home card maze
> - `/lightning/setup/UmaMarketingCloudEngagement/home` (aka "Connect Data") → MC-Next email/SMS **domain-sharing** readiness (two "Manage" buttons for domains/SMS codes) — NOT the connector
> - `/lightning/setup/CDPSetupHome/home` → Data Cloud Setup Home; its "Marketing Cloud Engagement" link also lands on the readiness page
> The ONLY page with the connection **New** button is `MultipleMcSetup/home`.

**EXACT STEPS** (browser automation — see `reference/browser-automation-tips.md`):

1. **Bridge CLI auth into the browser** (browser MCP is not logged into the org). Mint a frontdoor URL and navigate to it:
   ```bash
   sf org open -o <org> --path "/lightning/setup/MultipleMcSetup/home" --url-only
   ```
   `browser_navigate` to the returned `https://<instance>/secur/frontdoor.jsp?otp=...&startURL=...` URL → lands authenticated directly on the connector page.
2. On the connector page, click **New** (a11y: `preset=interactive query="New"`). A modal **"Add a Connection"** opens with a single **Connection Name** textbox.
3. Type a name (e.g. `MCE Connection`) → click **Save**. Connection record is created immediately; the page now shows a 4-step wizard list.
4. The wizard has 4 rows: **1. Enter Credentials** (required), 2. Data Source Setup (optional), 3. Allow Profile BU Mapping (optional, locked), 4. Select Business Units to Activate (optional). Click **Manage** on **row 1 (Enter Credentials)**.
5. ⚠️ **MANUAL STEP — hand off to the human here.** The credential dialog is where the MC login + MFA happens. The agent cannot complete MFA. **The human enters the MC Engagement user/password and completes the authenticator prompt.**
   - *Note:* clicking "Manage" via browser automation may not reliably surface the credential modal — the human may need to click Manage themselves once on the page. Either way, **this whole row-1 credential step is the single manual touch in the entire MCE+ setup.**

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
# MktDataConnection count also jumps (0 → 2 in a fresh setup):
sf data query -o <org> -q "SELECT Id, Name, ConnectionType FROM MktDataConnection"
```

**Shape of success:** an SSOT connection with `connectorType: SalesforceMarketingCloud`, tied to your MC BU's EID/MID, and `MktDataConnection` count > 0. Record the connection label/name, connection ID (`1WM…` prefix), and BU MID in `org-state/<alias>.md`. Right after auth, the wizard's optional rows 2–4 are typically still empty (`businessUnitsToDataSpaces: []`, `ingestionBusinessUnits: []`, `activationBusinessUnits: []`) — you set them next.

#### BU mapping — PROGRAMMATIC via connection PATCH (activation scriptable; ingestion is UI-gated)

The wizard's row 4 ("Select Business Units to Activate") is **fully scriptable** through the SSOT connections PATCH endpoint. Row 2 ("Data Source Setup" = ingestion) is **not** reachable via this endpoint.

**Endpoint & schema (the 400 errors self-document it — each rejection names the next field):**
```bash
sf api request rest "/services/data/v64.0/ssot/connections/<CONNECTION_ID>" \
  --method PATCH --body "@patch.json" -o <org>
```
The PATCH input class is `MarketingCloudConnectionPatchInputRepresentation`. It does **NOT** accept the bare read field names (`ingestionBusinessUnits`, `businessUnitsToDataSpaces`) — those are GET-only. It accepts exactly these 8 write verbs:
`addBusinessUnitsToDataSpaces`, `removeBusinessUnitsToDataSpaces`, `addIngestionBusinessUnits`, `removeIngestionBusinessUnits`, `addActivationBusinessUnits`, `removeActivationBusinessUnits`, `connectorType`, `createProfileBuMappings`.
The `add*BusinessUnitsToDataSpaces` objects take `{ "mid": "<MID>", "dataspaceName": "<name>" }` (class `McBuToDataSpaceInputRepresentation` — NOT `businessUnit`/`dataSpace`).

**Activation BU — the write verb is `addActivationBusinessUnits`, and it needs the ingestion BU FIRST:**
```json
{ "connectorType": "SalesforceMarketingCloud",
  "addActivationBusinessUnits": ["<MID>"] }
```
→ Provisions the BU under `activationBusinessUnits` as a record named `sfmc_<MID>` (with a `3kh…`-prefixed ID). **This activation BU record is what a DC→MC activation target needs** (the original "connect DC to MC" goal). ✅ Record the activation-BU name + ID in `org-state/<alias>.md`.

> ⚠️ **Ordering + verb (confirmed 2026-07-11 on a v64 org — corrects an earlier note):** on a
> *brand-new* connection with no ingestion BU yet, **`addActivationBusinessUnits` no-ops** (the PATCH
> returns all BU arrays still `[]`) — and `addIngestionBusinessUnits` does **not** provision an
> activation BU either. **The ingestion BU must exist first** (set via the UI wizard, below). Once it
> does, `addActivationBusinessUnits` succeeds immediately. If your first activation PATCH returns
> empty arrays, that's the missing-ingestion-BU precondition, not a bad payload — set the ingestion BU,
> then re-PATCH (this is a legitimate re-attempt, not a blind retry). (An earlier build reported
> `addIngestionBusinessUnits` alone provisioning the activation BU; that was not reproducible here —
> prefer the explicit `addActivationBusinessUnits` verb + ingestion-BU-first ordering.)

**Ingestion BU — must be set via the UI wizard (⚠️):**
- The connection PATCH does **not** set `ingestionBusinessUnits` (no working write path found via the API). **The UI wizard's row-2 "select BUs to ingest data from" is what actually sets it** — after the human clicks through Data Source Setup (bundles) + BU selection, `ingestionBusinessUnits` shows `sfmc_<MID>` and the wizard tracker jumps (e.g. → 75%). This is the precondition that unblocks *both* the data-space mapping and the activation PATCH below.

**Data-space mapping — programmatic, but ONLY after the ingestion BU is set (✅ ordering matters):**
- `addBusinessUnitsToDataSpaces` returns `BAD_REQUEST — "No business unit configured for ingestion"` if attempted *before* the ingestion BU exists.
- **Once the UI has set the ingestion BU, the same PATCH succeeds** → maps `X<MID>_default` to your `default` data space:
```json
{ "connectorType": "SalesforceMarketingCloud",
  "addBusinessUnitsToDataSpaces": [ { "mid": "<MID>", "dataspaceName": "default" } ] }
```

> **Dependency chain:** UI sets ingestion BU → THEN data-space mapping works (API PATCH or UI). **BUT** even with all three (ingestion BU + data-space mapping + activation BU) configured, **no MC data streams are created/running** — see the 🚩 KNOWN ISSUE at the top of this guide. Connection config ≠ data flowing.

---

### Step 4 — Select Data Space + Install Marketing Data Kits

> **Q-Brix note:** usually pre-provisioned (data space confirmed, MC enabled, kits deployed). Verify on Basic Settings; act only if something shows `Not Deployed`.

Guide: MC Engagement guided setup → **Basic Settings** → confirm a Data Space → Marketing Cloud app auto-installs → **Install** the Marketing Data Kits (one-click; auto-deploys data streams; ~20 min; retry on errors — flow data kit errors are non-blocking).

#### The page

Frontdoor to the guided-setup hub, then the left nav: **Marketing Cloud → Assisted Setup → Basic Settings**.
```bash
sf org open -o <org> --path "/lightning/setup/UnifiedMarketingAssistantHome/home" --url-only
```
`browser_navigate` to the frontdoor URL → in the left nav click **Basic Settings** (NOT the "Go to Basic Settings" external-link button on the hub card — that one may not navigate).

Basic Settings has three cards:
1. **Enable Marketing Cloud** — button shows **"Enabled"** when on.
2. **Deploy Data Streams** (the Marketing Data Kits) — a progress ring + **"Update"** button. Clicking the card body opens a panel listing every kit with a per-kit status (`Deployed` / `Update Available` / `Not Deployed`).
3. **Configure Identity Resolution Rulesets** — has a **"Generate Ruleset"** shortcut (this is the Step 6 entry point; see Step 6).

#### Programmatic check first

- `sf data360 data-kit` CLI exists but only exposes `status` / `dependencies` / `undeploy` — **no `install`/`deploy` verb**. So triggering a kit install is UI-only.
- No SSOT REST list endpoint for kits (`/ssot/marketing-data-kits` → `NOT_FOUND`; `/ssot/data-kits` hangs). Kits are packaged metadata (`DataKitObjectTemplate`/`DataKitObjectDependency`), not an SSOT resource.
- `sf data360 data-stream list` shows current streams — on a Q-Brix'd org these are typically all `SalesforceDotCom`/`IngestApi` connectors (the CRM kit); the MC-connector streams are created by these kits.

#### What a Q-Brix'd org typically looks like

- **Data Space** combobox already = your data space (`default`) — no change needed.
- **Marketing Cloud** already **Enabled**.
- **Most Marketing Data Kits show `Deployed` / `Complete`** — Sales, Marketing Setup Objects, Consent Objects, Flows Integration, SMS Channel, WhatsApp Channel, Mobile App Messaging, RCS Channel, and more — dated to the Q-Brix provisioning date. Progress ring near 100%.
- The **Email Channel Data Kit** may be deployed (`Complete`) but flag **`Update Available`** — a newer kit *version*, not a failed/missing install. Clicking **Update** once may not visibly trigger a redeploy (row stays `Update Available`); per the hard-stop rule, do not re-click. **This is a non-blocking cosmetic version bump.**

> **Bottom line for a fresh SDO:** Step 4 is effectively **pre-provisioned by Q-Brix** — data space confirmed, MC enabled, all required kits deployed. No manual action required. (If a kit ever shows `Not Deployed`, the manual fix is: Basic Settings → Deploy Data Streams card → **Update**, then retry on error — up to ~30 min async.)

---

### Step 5 — Install Marketing Performance

> **Q-Brix note:** prerequisites (data streams + Tableau perm set) are usually pre-done. The one deliberate action is the single **Install** click.

Guide: Setup → Marketing Cloud → Marketing Features → **Marketing Performance** → Go to Data Streams → New → Marketing Cloud → map MC BUs to Data Space(s) → select **Email Studio start** bundle + **SFMC Journey Activity Run**; repeat for **MobileConnect** (required for SDO). Then **Install** the Marketing Performance app (3–5 min) → assign the permission set.

> ⚠️ Per guide "Demo Considerations": existing Data Cloud orgs with MCE-ingested data won't show in the new Reports/Dashboards until the 260 release.

#### The page

From the guided-setup hub (`/lightning/setup/UnifiedMarketingAssistantHome/home`), left nav: **Marketing Cloud → Assisted Setup → Marketing Features → Marketing Performance**. The panel has three sections:
1. **Prerequisites** — a checklist. On a Q-Brix'd org all items typically show `Completed`, including the guide's "**Create Data Streams for Marketing Cloud Engagement**" (the Email Studio start / SFMC Journey / MobileConnect bundles) — **Q-Brix pre-deploys these**, so the guide's "Go to Data Streams → New → select bundles" sub-flow is not needed. (Optional: Personalization, Web Tracking, Flow Performance — also typically `Completed`; Email/SMS Conversion Reporting toggles = Off by default.)
2. **Install Marketing Performance** — an **`Install`** button. ⚠️ On-screen warning: *"Using the Marketing Performance feature consumes Data Cloud credits, which can increase your bill."* This is the one deliberate action.
3. **Assign Marketing Performance Permissions** — needs **Tableau Next Included App Business User** perm set → assigned in Step 1.

#### Programmatic vs UI

The prereq data streams and permission set are already in place (both scriptable / pre-done). The **Install click itself is UI-gated** — no CLI/REST verb found for triggering the Marketing Performance app install.

> ⚠️ **Browser-automation caveat:** clicking the **Install** button via browser MCP (both by node ID and by aria-label) may report success while the button does **not** visibly change state — same friction pattern as the connection "Manage" button in Step 3. **Reliable path: the human clicks Install** while authenticated (already logged in from Step 3). After clicking, the install runs 3–5 min async; watch the Setup notifications (bell) for a Marketing Performance / Data Cloud completion notice.

#### How to VERIFY completion

The authoritative completion signal is on the Marketing Cloud setup assistant hub → **Channels and Analytics**: the **Marketing Performance card shows a green checkmark + "1 of 1 Steps Completed."**

> ⚠️ **Do NOT re-click Install once it's installed** — re-clicking is the credit-consuming action. The "Update Available" badge may persist but is the same non-blocking cosmetic flag as the Email kit (not a blocker). You may not be able to drill *into* the panel to see the button literally read "Installed" — the "Set Up Marketing Performance" button is the same UI element that's unresponsive to browser automation; the green check + 1/1 on the hub card is the completion signal to rely on.

---

### Step 6 — Create Identity Resolution Ruleset "MC Subscriber Key"  (FULLY PROGRAMMATIC — REST)

> **Architectural note:** this ruleset is distinct from any email/phone ruleset. Per the sequencing
> guidance, on a fresh SDO you should add this **subscriber-key match rule to MCA's canonical
> ruleset** rather than creating a separate one. The standalone-ruleset procedure below is what to
> do if you're building MCE+ independently — treat the result as provisional until the MCA audit
> settles the canonical identity model. Record the ruleset ID in `org-state/<alias>.md`.

Guide (UI path, for reference): Identity Resolutions → New → Create New Ruleset → Data Space + Primary DMO = **Individual** → name "MC Subscriber Key" → Configure Match Rules → Custom Rule → DMO = **Party Identification**, Field = **Identification Number**, Method = **Exact** → Party Identification Type = **Person Identifier**, Name = **MC Subscriber Key** → Save.

**✅ Done end-to-end via REST — no UI needed.** The ruleset **auto-publishes + auto-runs** (job goes to `IN_PROGRESS` within ~20s) when `doesRunAutomatically: true`.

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
# Use the 1ir…-prefixed ruleset ID returned on create (recorded in org-state)
sf api request rest "/services/data/v64.0/ssot/identity-resolutions/<rulesetId>" -o <org>
# lastJobStatus: NEW → IN_PROGRESS → SUCCESS (auto)
```

> ⚠️ **Data caveat:** `ssot__PartyIdentification__dlm` will have **0 rows** until MC Subscriber Key data lands (tied to the 🚩 KNOWN ISSUE: no MCE data flowing). The ruleset config is correct and live, but it resolves 0 profiles until MC engagement data reaches the PartyIdentification DMO. This is expected scaffolding, not a failure.

---

### Step 7 — Create Data Graph for Personalization  (FULLY PROGRAMMATIC — CLI)

> **Architectural note:** per the sequencing guidance, on a fresh SDO the personalization Data Graph
> should be **MCA's canonical graph**, extended with MC engagement relateds — not a separate
> MCE+-specific graph. The standalone procedure below is for independent MCE+ builds. If the
> canonical identity model changes during MCA setup, this graph's root DMO may need to change too.
> Record the graph name + ID in `org-state/<alias>.md`.

Guide (UI path, for reference): Setup → "Reporting and Optimization" → Customer Engagement → Configure Basic Personalization → **Go to Data Graphs** → Start From Scratch → Name "Marketing Content Personalization", Primary DMO = **Unified Individual** → add fields → add related objects (Unified Link Individual → Individual, Contact Point Email [Email Address], Contact Point Phone [Telephone Number], optionally Email/Message Engagement, Marketing Journey Activity Run) → **Save and Build** (Daily/Weekly refresh). Then back to Customer Engagement → check **Configure Basic Personalization** → select the new Data Graph.

**Not UI-only. `sf data360 data-graph create` works.**

```bash
sf data360 data-graph create -o <org> -f data-cloud-setup/artifacts/data-graph-individual-360.json --json
```

Creates the graph and returns `status: "ready"`. Root it on your **unified Individual** DMO (the name depends on your canonical ruleset — e.g. `UnifiedssotIndividual<suffix>__dlm` or `UnifiedIndividual__dlm`) with unified contact-point relateds (Email, Phone). A reference definition file lives at `data-cloud-setup/artifacts/data-graph-individual-360.json`.

> ⚠️ **Re-root the shipped JSON before deploying to a fresh org.** The reference file is
> rooted on a specific reference org's unified-Individual DMO (`primaryObjectName:
> UnifiedssotIndividualInd1__dlm`, which reflects that org's canonical ruleset suffix). Your
> fresh org's suffix will differ — open the JSON and repoint `primaryObjectName` (and any
> related-object DMO names) to *your* org's unified DMOs, discovered via `GET /ssot/identity-resolutions`,
> before running the create.

**Verify:**
```bash
sf data360 data-graph get -o <org> -n <graphName> --json
# → status: ready, relationships intact (join ssot__PartyId__c → ssot__Id__c)
# Confirm the joins resolve with data via query sql (count matched rows on each edge).
```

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

**⚠️ Engagement not yet in the graph (v2):** `ssot__EmailEngagement__dlm` and `ssot__MessageEngagement__dlm` DO have data (this **corrects the "0 MC engagement" assumption** elsewhere). But their `ssot__IndividualId__c` joins to the **source** individual (`ssot__Individual__dlm`), NOT the unified root. To attach them to a unified-rooted graph you must bridge-hop through the unified-link DMO (`UnifiedLinkssotIndividual<suffix>__dlm`: `SourceRecordId__c` → `UnifiedRecordId__c` → unified `ssot__Id__c`). Deferred to a v2 graph revision.

**Retrieval commands have a plugin gap (documented, hard-stopped):** `data-graph data` returns `400 "No request param provided"` and `data-graph data-by-id` only exposes `--name` while its endpoint needs two path params (`:dataGraphEntityName/:id`) — no way to pass the id. Use `get` + `metadata` for structure, and `query sql` joins to verify data resolution, until the plugin fixes these.

---

## Programmatic vs. UI — Summary

| Step | Automatable? | Method | Notes |
|---|---|---|---|
| 1 Permission Sets | ✅ Yes | CLI `sf org assign permset` | Q-Brix pre-does it |
| 2 Data Cloud Setup | ⚠️ Partial | streams UI-gated, rest CLI/REST | done in the Data Cloud workstream |
| 3 Connect MC Engagement | ⚠️ 2 manual UI touches | direct URL `MultipleMcSetup/home` + New/Save programmatic; **row-1 credential login (MFA)** manual; **row-2 ingestion-BU + bundles** manual (UI wizard); then **data-space + activation BUs set via PATCH** | one-time per org. Ordering: UI sets ingestion BU FIRST → then `addBusinessUnitsToDataSpaces` + `addActivationBusinessUnits` PATCHes both succeed (they no-op before the ingestion BU exists) |
| 4 Data Kits | ✅ pre-done by Q-Brix | UI-only if ever needed (no CLI install verb) | data space confirmed, MC enabled, kits deployed; Email kit may show cosmetic "Update Available" |
| 5 Marketing Performance | ⚠️ 1 UI click | prereqs pre-done (streams + perm set); Install button is UI-only & unresponsive to automation | human clicks Install; verify via hub card green check (1/1) |
| 6 IR "MC Subscriber Key" | ✅ Yes — REST | `POST /ssot/identity-resolutions` | fully programmatic; auto-publishes+runs; needs `partyIdentificationInfo.partyName` |
| 7 Data Graph | ✅ Yes — CLI | `sf data360 data-graph create -o <org> -f <def.json>` | NOT UI-only. Repo template is a broken stub — see Step 7 payload gotchas |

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

## Related

- `guides/marketing-cloud/mca-setup.md` — the canonical MCA build MCE+ should integrate into (do this first)
- `guides/data-cloud/data-cloud-to-marketing-cloud.md` — the outbound path (DC segments → MC Data Extensions)
- `reference/ssot-schema-gotchas.md` — IR / segment / CI / activation payload cheat sheet
- `reference/browser-automation-tips.md` — the frontdoor-auth + a11y-tree techniques used in Steps 3–5
- `org-state/<alias>.md` — the concrete connection ID, activation-BU ID, ruleset IDs, data-graph ID, BU MID, and profile counts for the org you're working in

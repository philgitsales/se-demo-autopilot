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

MCA establishes the **canonical** Identity Resolution ruleset and Data Graph. MCE+ should *add its match keys and related objects into MCA's canonical graph + IDR* rather than standing up parallel identity objects.

**The ordering rule is scoped to the identity layer — it does NOT apply to DMO mapping:**
- **DMO/mapping layer — order-independent.** Deploying the MCE+ connector bundles (Step 5a) maps the `sfmc_*` DLOs into the **canonical** `ssot__*` DMOs regardless of whether MCA ran first (observed on the reference org — every `sfmc_*` mapping targets a canonical `ssot__*__dlm`, never a parallel DMO). So doing MCE+ streams before MCA does **not** fragment the DMO layer.
- **IR-ruleset + Data-Graph layer — MCA FIRST.** This is the *only* layer the ordering protects. If you build MCE+'s Step 6 ruleset and Step 7 Data Graph *before* MCA is verified complete, you get **identity-model fragmentation** — two rulesets, two unified-individual DMOs (a ruleset/graph problem, not a DMO-mapping problem). See the Known Issue below.

**Intended order for a fresh SDO:**
1. **Data Cloud** to completion & verification (streams run, DMOs populated).
2. **MCA** fully set up & verified — this establishes the **canonical** Identity Resolution ruleset and Data Graph. See `guides/marketing-cloud/mca-setup.md`.
3. **MCE+** installed and integrated *into* MCA's existing graph + IDR (add the subscriber-key match rule to MCA's ruleset; add MC engagement relateds to MCA's graph) — rather than creating separate MCE+-specific identity objects.

See `guides/MASTER-SETUP.md` for the full cross-product order.

---

## Connecting MCE does NOT auto-create streams — deploy the OOTB bundles yourself (formerly a KNOWN ISSUE)

**Symptom (how this bites):** After completing Step 3 (connection + ingestion BU + data-space mapping all confirmed via API) AND Step 4/5 showing "Create Data Streams for MCE = Completed," Data Cloud still shows **only `SalesforceDotCom`/`IngestApi` (CRM) streams — ZERO from the Marketing Cloud / ExactTarget connector.** No MCE engagement data is flowing. This is what stalled early builds.

**Root cause:** Configuring the connection (BU + bundles + data-space mapping) is **necessary but NOT sufficient** — it does **not** create or run the actual data streams. The Marketing-Performance page's "**Create Data Streams for Marketing Cloud Engagement = Completed**" checkmark is **misleading**: it reports the prereq as satisfied while producing zero streams.

**The fix (confirmed working):** the MCE connector streams are created by manually running the **Data Cloud → Data Streams → New → Marketing Cloud** wizard **once per OOTB starter bundle** (Email Studio, MobilePush, MobileConnect). It is the *real* stream creator, distinct from (and unrelated to) the "Completed" checkmark. **Full click-path + verification: Step 5a below ("Create the MCE connector data streams").**

**Ordering discovery (still important):** the data-space mapping PATCH (`addBusinessUnitsToDataSpaces`) hard-fails with *"No business unit configured for ingestion"* if attempted before the ingestion BU is set. It **succeeds immediately once the UI has set the ingestion BU.** So the dependency chain is: **UI sets ingestion BU → data-space mapping works (API or UI) → THEN deploy the bundle streams via the New → Marketing Cloud wizard.**

**MCA vs. MCE — why this was confusing:**
- A Q-Brix run installs **Marketing Cloud Advanced (MCA)** — "Marketing Cloud on Core," running natively on the SDO on Data Cloud. The **data kits** (Step 4) are MCA's *on-core Data Cloud model* (DMOs/fields/mappings) — that's why they can show "Deployed" (the Q-Brix provisioning date) even though the MCE connection is brand new. They're empty model scaffolding.
- **Marketing Cloud Engagement (MCE / ExactTarget)** is a *separate platform* (`mc.exacttarget.com`). **MCE+ (Step 3) is the bridge** that pipes ExactTarget data into that on-core model.
- So "kits deployed" (model ready) ≠ "MCE data flowing." The missing MC streams are the gap between the two — closed by deploying the bundles (Step 5). **Deploying a bundle also maps its `sfmc_*` DLOs straight into the canonical `ssot__*` DMOs — no separate DMO-mapping step is required** (verify per the VERIFY block; confirm each maps to a canonical `ssot__*__dlm`, not a parallel DMO).
- ⚠️ **Two different "New Data Stream" cards look similar — pick the right one:** the source picker offers both **"Marketing Cloud"** ("Starter data bundles and Data Extensions") and **"Installed Data Kits & Packages."** Use **Marketing Cloud** — it rides on the SSOT MCE connection from Step 3 and creates the `sfmc_*__dll` connector DLOs. "Installed Data Kits & Packages" operates on the MCA data-kit layer and is the wrong path for MCE streams.

**How to VERIFY whether the MCE streams exist (any org):** do **NOT** rely on `sf data360 data-stream list` or the SSOT `/data-streams` REST list — right after a deploy they are **stale** (may still show the pre-deploy count) and return **`connectorType: null`** for every row. **The reliable done-signal is that the `sfmc_*__dll` Data Lake Objects exist** — enumerate `/ssot/data-lake-objects` (paginated) and filter for `sfmc_`. See `reference/ssot-schema-gotchas.md` → "Data Lake Objects" and Step 5a's verification block.

---

## Prerequisites

- Q-Brix'd SDO provisioned **after Mon Nov 10, 2025** (earlier SDOs lack the MCE+ licenses).
- Data Cloud provisioned & populated (see `guides/data-cloud/data-model.md` for the source→DMO map, plus `guides/data-cloud/data-cloud.md` + `docs/post-data-cloud-deployment-optimizations.md`).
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

> **Dependency chain:** UI sets ingestion BU → THEN data-space mapping works (API PATCH or UI). **BUT** even with all three (ingestion BU + data-space mapping + activation BU) configured, **no MC data streams are created/running** — connection config ≠ data flowing. You must deploy the OOTB starter bundles yourself in **Step 5a** (see also the "connecting MCE does NOT auto-create streams" section at the top of this guide).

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
- `sf data360 data-stream list` shows current streams — on a Q-Brix'd org these are typically all `SalesforceDotCom`/`IngestApi` connectors (the CRM kit). ⚠️ These Step 4 data kits deploy MCA's **on-core model** (DMOs/fields/mappings); they do **NOT** create the MCE `sfmc_*__dll` **connector** streams. Those come only from the separate **Step 5a** wizard (Data Streams → New → Marketing Cloud bundle) — see the resolved section at the top of this guide.

#### What a Q-Brix'd org typically looks like

- **Data Space** combobox already = your data space (`default`) — no change needed.
- **Marketing Cloud** already **Enabled**.
- **Most Marketing Data Kits show `Deployed` / `Complete`** — Sales, Marketing Setup Objects, Consent Objects, Flows Integration, SMS Channel, WhatsApp Channel, Mobile App Messaging, RCS Channel, and more — dated to the Q-Brix provisioning date. Progress ring near 100%.
- The **Email Channel Data Kit** may be deployed (`Complete`) but flag **`Update Available`** — a newer kit *version*, not a failed/missing install. Clicking **Update** once may not visibly trigger a redeploy (row stays `Update Available`); per the hard-stop rule, do not re-click. **This is a non-blocking cosmetic version bump.**

> **Bottom line for a fresh SDO:** Step 4 is effectively **pre-provisioned by Q-Brix** — data space confirmed, MC enabled, all required kits deployed. No manual action required. (If a kit ever shows `Not Deployed`, the manual fix is: Basic Settings → Deploy Data Streams card → **Update**, then retry on error — up to ~30 min async.)

---

### Step 5 — Create MCE connector streams (5a) + Install Marketing Performance (5b)

> **Q-Brix note:** the Tableau perm set is usually pre-done, but **Q-Brix does NOT deploy the MCE connector data streams** — the deliberate actions here are **(5a)** deploying the OOTB starter bundles and **(5b)** the single credit-consuming **Install** click.

Step 5 has **two distinct actions** that are easy to conflate:
- **5a — Create the MCE connector data streams** (the OOTB starter bundles). This is the sub-flow that actually creates the `sfmc_*__dll` streams — the fix for the formerly-KNOWN-ISSUE at the top of this guide. **Q-Brix does NOT pre-deploy these** (the "Create Data Streams = Completed" checkmark is misleading) — deploy them yourself. **Full click-path below.**
- **5b — Install the Marketing Performance app** (the single credit-consuming **Install** click + perm set). Covered further down.

> ⚠️ Per guide "Demo Considerations": existing Data Cloud orgs with MCE-ingested data won't show in the new Reports/Dashboards until the 260 release.

---

#### Step 5a — ⭐ Create the MCE connector data streams (the real stream creator)

Run the wizard **once per OOTB starter bundle** the demo needs. Each bundle is an independent deploy:

| Bundle | Deploy when the demo needs… |
|---|---|
| **Email Studio** | email sends/opens/clicks/bounces, journeys, subscribers (almost always) |
| **MobileConnect** | SMS |
| **MobilePush** | mobile push / in-app |

**Click-path (repeat per bundle):**
1. Data Cloud app → **Data Streams** tab → **New**. *(If the tab lands on Home instead of the list, click **Data Streams** a second time.)*
2. Source picker → choose the **Marketing Cloud** card ("Starter data bundles and Data Extensions") — **NOT** "Installed Data Kits & Packages" (see the ⚠️ at the top of this guide; that card is the MCA data-kit layer and is the wrong path). → **Next**.
3. **BU → Data Space mapping** — the wizard **pre-fills** your ingestion BU → your data space from the Step 3 connection. Confirm → **Next**.
4. **Pick the bundle.** ⚠️ **Selection technique (this trips people up):** click the **card body / its text**, *not* the radio button and *not* by aria-label — a radio-node click and a mere blue *focus* border do **not** register as selected. **The real "selected" signal is a blue checkmark on the card** (plus a solid blue border). Click **Next** without it and you get *"Please select data bundle."* → **Next**.
5. **Select Data Streams** — the bundle's DLOs are listed, pre-checked. **`SFMC Journey Activity Run` is a *shared* DLO** — deploy it **once** with your first bundle (Email Studio), then leave it **deselected** on the later bundles, where it comes up pre-DEselected. → **Next**.
6. **Field review** — fields are System-defined / read-only; nothing to change. → **Next**. ⚠️ On this last step the primary button **relabels from `Next` to `Deploy`** (it's the same UI element) — that's the deploy step, not an error.
7. **Deploy.** The wizard shows "N new data streams will be created." Confirm.

⚠️ **Deploy-click registration signal (important — prevents a billing-relevant double-deploy):** a deploy that *registered* **greys out** the Deploy button and shows a **"Processing X of Y"** spinner. If the button **stays active with no spinner** and no DLOs appear after ~2–3 min, the click **never actioned** (a known browser-automation friction) — that "never-actioned" state is safe to re-click. But the moment you see the greyed button / "Processing" / any new DLOs, the deploy is running — **do NOT re-click.** Full deploy takes ~2–3 min; **Full-Refresh DLOs land last**, so a couple may lag the rest by a minute.

**VERIFY (per bundle) — the ONLY reliable done-signal:**
Do **not** trust `sf data360 data-stream list` or the SSOT `/data-streams` REST list to confirm this — right after a deploy they are **stale** (may still show the pre-deploy count) and return **`connectorType: null`** for every row (see `reference/ssot-schema-gotchas.md` → "Data Lake Objects"). The reliable signal is that the **`sfmc_*__dll` Data Lake Objects exist.** Page through `/ssot/data-lake-objects` (it returns only ~18–20 rows/page and ignores a large `limit` — you **must** follow `nextPageUrl` to the end) and filter for `sfmc_`:
```bash
# first page; then loop on the response's nextPageUrl until absent, collecting names, then grep sfmc_
sf api request rest "/services/data/v64.0/ssot/data-lake-objects?limit=200&offset=1" -o <org>
```
Each bundle contributes a fixed set of `sfmc_*__dll` DLOs — Email Studio ≈ subscriber / campaign / contact_point_email / email_* (template, publication, engagement bounce/click/open/send/…) / ees_email_snapshot / einstein_email_scores / journey; MobileConnect ≈ sms_* + contact_point_phone; MobilePush ≈ push_* + contact_point_app + ees_push_snapshot / einstein_push_scores. When the expected `sfmc_*` DLOs for a bundle are present, that bundle is deployed. **Record this org's exact DLO names + per-bundle counts in `org-state/<alias>.md`** (they're org-state, not procedure).

---

#### Step 5b — Install Marketing Performance

#### The page

From the guided-setup hub (`/lightning/setup/UnifiedMarketingAssistantHome/home`), left nav: **Marketing Cloud → Assisted Setup → Marketing Features → Marketing Performance**. The panel has three sections:
1. **Prerequisites** — a checklist. ⚠️ The item "**Create Data Streams for Marketing Cloud Engagement**" often shows `Completed` on a Q-Brix'd org, **but that checkmark is misleading — it does NOT mean the `sfmc_*__dll` streams exist.** You must deploy the starter bundles yourself via **Step 5a** above (verify by DLO existence, not by this checkmark). (Optional: Personalization, Web Tracking, Flow Performance — typically `Completed`; Email/SMS Conversion Reporting toggles = Off by default.)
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

> **Architectural note — this is the layer where ordering matters.** The DMO mapping for MCE+ is
> already done (the Step 5a bundle deploy auto-mapped `sfmc_*` DLOs into the canonical DMOs,
> order-independent). This **ruleset**, by contrast, is the identity layer that MUST build on MCA's
> canonical model. Per the sequencing guidance, on a fresh SDO you should add this
> **subscriber-key match rule to MCA's canonical ruleset** rather than creating a separate one. The
> standalone-ruleset procedure below is the fallback for building MCE+ independently — if you use it
> before MCA is complete, treat the result as **provisional** and **merge it into MCA's canonical
> ruleset** once the MCA identity model is settled; never leave two rulesets. Record the ruleset ID
> in `org-state/<alias>.md`.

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

> ⚠️ **Data caveat:** `ssot__PartyIdentification__dlm` will have **0 rows** until MC Subscriber Key data lands (i.e. until the Step 5a connector streams are deployed AND have run with data). The ruleset config is correct and live, but it resolves 0 profiles until MC engagement data reaches the PartyIdentification DMO. This is expected scaffolding, not a failure.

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

> ⚠️ **The CLI `create` can swallow its own JSON output — the graph still builds. VERIFY OUT OF BAND.**
> In at least one environment `data-graph create ... --json` printed only the ESM/top-level-await
> warning banner and **no result JSON**, yet the graph was created server-side (a second `create`
> then failed with `"That data graph name is already taken."`). **Do not re-run create to "retry" a
> blank result** — you'll hit the name-taken error and think it failed twice. Instead verify via the
> REST GET below, which reports the true state.

> ⚠️ **Re-root the shipped JSON before deploying to a fresh org.** The reference file is
> rooted on a specific reference org's unified-Individual DMO (`primaryObjectName:
> UnifiedssotIndividualInd1__dlm`, which reflects that org's canonical ruleset suffix). Your
> fresh org's suffix will differ — open the JSON and repoint `primaryObjectName` (and any
> related-object DMO names) to *your* org's unified DMOs, discovered via `GET /ssot/identity-resolutions`,
> before running the create.

**Verify — REST GET is the reliable read (the CLI `get` was unreliable in one env):**
```bash
# RELIABLE: REST GET by graph name returns the full definition + status
sf api request rest "/services/data/v66.0/ssot/data-graphs/<graphName>" -o <org>
# → look for: "status": "ready", "type": "none", primaryObjectName = your unified Individual DMO,
#   and sourceObject.relatedObjects containing BOTH contact-point nodes.
# NOTE: the beta-warning banner contains ANSI codes incl. a "[" — parse JSON from the first "{", not "[".

# ⚠️ CLI `data-graph get` was UNRELIABLE here: `get -n <name> --json` returned exit 13 with an empty
#   body (and `get --help` shows NO -n/--name flag). Prefer the REST GET above; fall back to CLI only
#   if REST is unavailable.

# Confirm the joins resolve with DATA before trusting the graph (structure ≠ data) — count matched
# rows on each edge via a plain SOQL/ssot query join, e.g.:
#   SELECT COUNT(*) FROM UnifiedssotContactPointEmail<suffix>__dlm e
#     JOIN UnifiedssotIndividual<suffix>__dlm i ON e.ssot__PartyId__c = i.ssot__Id__c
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

### Wire the built graph into Basic Personalization (final step — do AFTER `status: ready`)

Building the graph does **not** connect it to anything. To make MCA/MCE+ personalize sends off it,
select it on the Customer Engagement page — **the same page and dropdown documented in
`mca-setup.md` ("Then wire the graph into Basic Personalization")**:

> 🔑 **ONE graph, wired ONCE, serves BOTH MCA and MCE+.** MCE+ does **not** get its own separate
> personalization graph or its own wiring point. The single graph selected on the Customer Engagement
> page below applies to both products. If MCA already wired the canonical graph there, MCE+ needs
> **no** additional graph step — just confirm the selection. (Never build a parallel MCE+ graph.)

- **URL**: `https://<instance>.my.salesforce-setup.com/lightning/setup/UnifiedMarketingCustomerEngagement/home`
  (Setup → Reporting and Optimization → Customer Engagement — note the `.my.salesforce-setup.com` domain)
- In the **"Configure Basic Personalization"** section, open the **"Data Graph"** dropdown and select
  the graph you built (name recorded in `org-state/<alias>.md`), then Save.
- Verified as a **manual UI click** on 2026-07-14; browser automation of this dropdown is not yet
  proven (see `mca-setup.md` for the automation-status note).

### ⏭️ Extending the graph to richer personalization attributes (future work)

The v1 canonical graph is intentionally thin — **Unified Individual (First/Last Name) + unified
Contact Point Email + unified Contact Point Phone**. That's enough to *address* a message and prove
identity resolution, but it's a weak basis for *content* personalization (there's little to
personalize **on** beyond a name). When the org has more data, extend the graph by adding related
objects/attributes. **How to extend:**

1. **Author the new node in the definition file** (`data-cloud-setup/artifacts/data-graph-individual-360.json`)
   — add a related object under `sourceObject.relatedObjects` with its `type`, `path`
   (`fieldName` → `parentFieldName` join), `jsonPath`, and the projected fields you want. Respect the
   platform ceilings (≤25 objects, ≤6 levels, ≤50 fields/DMO, ≤200 total fields, ≤2 active graphs/org).
2. **Re-deploy.** A Data Graph definition is effectively immutable in place — you generally **create a
   new version / new graph** (the shipped one won't hot-edit). Rebuild to `status: ready`, then
   re-select it in the Customer Engagement dropdown above.
3. **Mind the join model.** Anything hanging off the **source** Individual (e.g. engagement:
   `ssot__EmailEngagement__dlm` / `ssot__MessageEngagement__dlm`, whose `ssot__IndividualId__c` joins
   the source Individual, not the unified root) must **bridge-hop through the unified-link DMO**
   (`UnifiedLinkssotIndividual<suffix>__dlm`: `SourceRecordId__c` → `UnifiedRecordId__c` → unified
   `ssot__Id__c`). This is the deferred "engagement v2" work noted above.

**Concrete candidates when the data exists:**
| Personalize on… | Add to graph | Join path |
|---|---|---|
| **Account** ("your account manager is…", tier, industry) | Unified Account + the Individual↔Account relationship (`ssot__AccountContactRelationship__dlm` or the unified equivalent) | via the party/relationship DMO to the unified Account root |
| **Engagement** (last open/click, most-engaged channel) | `ssot__EmailEngagement__dlm` / `ssot__MessageEngagement__dlm` | bridge-hop through unified-link (item 3 above) |
| **Product / purchase** (last order, favorite category) | order/product DMOs (once a commerce or sales stream lands) | via unified Individual → order line |
| **Loyalty / case history** (points, open cases) | loyalty or case DMOs | via unified Individual |

> Keep this list honest to what's actually ingested — don't add a node with no data (a related node
> with 0 rows silently contributes nothing and inflates the field count). Verify each new edge
> resolves with a SOQL/ssot join **before** trusting it for personalization (structure ≠ data).

---

## Programmatic vs. UI — Summary

| Step | Automatable? | Method | Notes |
|---|---|---|---|
| 1 Permission Sets | ✅ Yes | CLI `sf org assign permset` | Q-Brix pre-does it |
| 2 Data Cloud Setup | ⚠️ Partial | streams UI-gated, rest CLI/REST | done in the Data Cloud workstream |
| 3 Connect MC Engagement | ⚠️ 2 manual UI touches | direct URL `MultipleMcSetup/home` + New/Save programmatic; **row-1 credential login (MFA)** manual; **row-2 ingestion-BU + bundles** manual (UI wizard); then **data-space + activation BUs set via PATCH** | one-time per org. Ordering: UI sets ingestion BU FIRST → then `addBusinessUnitsToDataSpaces` + `addActivationBusinessUnits` PATCHes both succeed (they no-op before the ingestion BU exists) |
| 4 Data Kits | ✅ pre-done by Q-Brix | UI-only if ever needed (no CLI install verb) | data space confirmed, MC enabled, kits deployed; Email kit may show cosmetic "Update Available" |
| 5a MCE connector streams | ⚠️ UI wizard, 1 run per bundle | Data Streams → New → **Marketing Cloud** card → bundle (Email Studio / MobileConnect / MobilePush) → Deploy | NOT Q-Brix pre-done. Select the card by clicking its **body/text** (confirm blue **checkmark**); `SFMC Journey Activity Run` deploys once (shared). **Verify by `sfmc_*__dll` DLO existence** — the stream list is stale post-deploy |
| 5b Marketing Performance | ⚠️ 1 UI click | perm set pre-done; Install button is UI-only & unresponsive to automation | human clicks Install; verify via hub card green check (1/1) |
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
| Connection fully configured but **0 Marketing Cloud data streams** in Data Cloud | Connection config (BU + bundles + data-space map) does not create/run streams; the "Create Data Streams = Completed" checkmark is misleading | **RESOLVED** — deploy the OOTB starter bundles yourself via **Step 5a** (Data Streams → New → **Marketing Cloud** card → bundle → Deploy). Verify by `sfmc_*__dll` DLO existence, not by the checkmark |
| Bundle wizard: **"Please select data bundle"** after clicking Next (a bundle *looked* selected) | A blue *focus* border ≠ selected; clicking the radio node / by aria-label doesn't register | Click the card **body / its text**. The real selected signal is a blue **checkmark** on the card (+ solid blue border), then Next |
| Post-deploy: `sf data360 data-stream list` / SSOT `/data-streams` shows the OLD count and `connectorType: null` | The stream list is **stale** right after a bundle deploy and never reports connector type reliably | Don't gate on the stream list. Confirm via **`sfmc_*__dll` DLO existence** — page all of `/ssot/data-lake-objects` (follow `nextPageUrl`; ~18–20 rows/page) and filter `sfmc_` |
| Bundle deploy click "succeeds" but no DLOs appear after minutes | Browser-automation friction: the Deploy click didn't action (button stayed **active**, no spinner) | Distinguish states: registered = button **greys** + "Processing X of Y". Still-active + no spinner = never actioned (safe to re-click). Greyed/spinner/any new DLO = running → do NOT re-click. Full-Refresh DLOs land last |
| Data Streams **tab click lands on Home**, not the stream list | Known nav behavior | Click the **Data Streams** tab a second time |
| SOAP `The Request Property(s) IsActive do not match ... AccountUser` | Wrong property name | Use `ActiveFlag` |
| `sf data360 data-graph create` — unsure of flags (`create --help` shows none) | oclif auto-help is stripped for all `create` subcommands | Flags come from shared base: `-o` (req), `-f` (JSON def), `--api-version` (default 66.0). Read `sf data360 man data-graph create` |
| Data graph `create` succeeds but never builds / stays empty | A node is missing its `type` field | Every node (root + relateds) needs `type` ∈ derived/bridge/standard/custom/calculated. Missing `type` = silent build failure |
| `data-graph create --json` prints only the warning banner, **no result JSON** — looks like it failed | CLI swallowed stdout (ESM/top-level-await warning env); the graph **was** created server-side | Do NOT re-run create (you'll get `"That data graph name is already taken."` and think it failed twice). Verify via **REST GET** `/ssot/data-graphs/<name>` — if `status: ready`, it worked |
| REST GET `/ssot/data-graphs` (no name) → `INTERNAL_ERROR "Empty Data Graph Name"` | That endpoint is **name-scoped**, not a list endpoint | Append the graph name: `/ssot/data-graphs/<graphName>`. To list all graphs use `sf org list metadata -m RelationshipGraphDefinition` (may lag right after create) |
| `data-graph get -n <name> --json` → exit 13 / empty body | CLI `get` unreliable in this env (its `--help` shows no `-n`/`--name` flag) | Use the **REST GET** `/ssot/data-graphs/<graphName>` instead — reliable |
| `sf data360 data-graph data` → `400 BAD_REQUEST "No request param provided"` | Plugin doesn't send the required query param for that endpoint | Plugin gap. Use `data-graph get -n <name>` for structure + `query sql` joins to verify data resolution |
| `sf data360 data-graph data-by-id --id ...` → `Nonexistent flag: --id` | Command only exposes `--name`, but endpoint needs two path params (`:dataGraphEntityName/:id`) — no id flag exists | Plugin gap; single-record graph fetch not possible via this command. Use `query sql` joins instead |

---

## Related

- `guides/marketing-cloud/mca-setup.md` — the canonical MCA build MCE+ should integrate into (do this first)
- `guides/data-cloud/data-cloud-to-marketing-cloud.md` — the outbound path (DC segments → MC Data Extensions)
- `reference/ssot-schema-gotchas.md` — IR / segment / CI / activation payload cheat sheet
- `reference/browser-automation-tips.md` — the frontdoor-auth + a11y-tree techniques used in Steps 3–5
- `org-state/<alias>.md` — the concrete connection ID, activation-BU ID, ruleset IDs, data-graph ID, BU MID, and profile counts for the org you're working in

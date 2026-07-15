# Data Cloud → Marketing Cloud Connector — SObject mechanics & gotchas

> Reference for the **connector's SObject schema and API behavior** (`MktDataConnection`,
> `ActivationTarget`, credentials). This enables segments built in Data Cloud to be activated (sent)
> to Marketing Cloud.
>
> **For the end-to-end activation procedure** (create connection → find the `7M4` config ID → create
> activation target → publish → verify in MC), follow the canonical guide:
> **`guides/data-cloud/data-cloud-to-marketing-cloud.md`**. This file is the schema/gotcha companion
> to that guide; where they ever disagree, the guide + the org win.

---

## Overview

The **Data Cloud MC Engagement Connector** enables Data Cloud segments to be pushed to Marketing Cloud as audiences for use in journeys, campaigns, and sends. This is different from the classic "Marketing Cloud Connect" (et4ae5 managed package) which syncs CRM data.

| Feature | Classic MC Connect (et4ae5) | Data Cloud MC Engagement |
|---------|---------------------------|--------------------------|
| Purpose | Sync CRM data to MC | Activate DC segments to MC |
| Auth Method | MC user login (username/password) | OAuth client credentials via wizard |
| Setup Location | Setup → Marketing Cloud | Setup → Data Cloud → Salesforce Integrations → Marketing → Marketing Cloud Engagement |
| Required For | Journey Builder CRM entries | Segment activation to MC audiences |

---

## Setup Location

**Setup → Data Cloud → Salesforce Integrations → Marketing → Marketing Cloud Engagement**

URL: `https://{instance}.my.salesforce-setup.com/lightning/setup/MultipleMcSetup/home`

---

## Connection Architecture

The MC Engagement connector uses several Salesforce objects working together:

```
┌────────────────────────────┐
│  Wizard UI                 │
│  (MultipleMcSetup)         │
│  - 4-step configuration    │
│  - Stores auth internally  │
└──────────────┬─────────────┘
               │
               ▼
┌────────────────────────────┐     ┌─────────────────────────┐
│  MktDataConnection         │     │  Named Credential        │
│  (SObject)                 │     │  (SfMcDataCloud)         │
│  - ConnectionState         │     │  - MC REST endpoint      │
│  - DataConnectorType       │     │  - Client credentials    │
│  - IsSentosEnabled         │     └─────────────────────────┘
└──────────────┬─────────────┘
               │
               ▼
┌────────────────────────────┐
│  ActivationTarget          │
│  (SObject)                 │
│  - Links to connection via │
│    DataConConfigurationId  │
│    (7M4 prefix, NOT 9cg)   │
│  - Defines MC target type  │
│  - Create via sObject API  │
│    OR UI (see guide)       │
└────────────────────────────┘
```

---

## Step-by-Step Setup

### Step 1: Create the Connection via Wizard UI

1. Navigate to: Setup → Data Cloud → Salesforce Integrations → Marketing → Marketing Cloud Engagement
2. Click **"New"** to create a new connection
3. Give it a name (e.g., "SE Demo Autopilot MC")
4. Complete the 4-step wizard:
   - **Step 1**: Enter Credentials (click "Manage" → enter MC API client_id/secret)
   - **Step 2**: Data Source Setup (Optional — for ingesting MC data INTO Data Cloud)
   - **Step 3**: Allow Profile Business Unit Mapping Data (Optional)
   - **Step 4**: Select Business Units to Activate (Optional)

### Step 2: Verify Connection State

```bash
sf data query --query "SELECT Id, DeveloperName, MasterLabel, ConnectionState, DataConnectorType, IsSentosEnabled FROM MktDataConnection WHERE DataConnectorType = 'SalesforceMarketingCloud'" --target-org <org>
```

Expected result: `ConnectionState = ACTIVE`, `IsSentosEnabled = True`

### Step 3: Create Activation Target

Two paths — see `guides/data-cloud/data-cloud-to-marketing-cloud.md` for the full procedure:
- **sObject API (works):** `POST /sobjects/ActivationTarget` with the **`7M4`-prefix
  `DataConConfigurationId`** (NOT the `9cg` MktDataConnection ID — that produces a broken target).
- **UI:** Data Cloud app → Activation Targets → New → Marketing Cloud.

> **To include email in the published DE, use the UI.** The SSOT API silently strips
> `contactPointsConfig`, so API-created activations land with `contactPoints: []` (no email).

---

## Key SObjects

### MktDataConnection

The main connection record linking Data Cloud to an external system.

| Field | Type | Notes |
|-------|------|-------|
| Id | ID | Record ID (prefix: 9cg) |
| DeveloperName | String | API name |
| MasterLabel | String | Display name |
| ConnectionState | Picklist | `ACTIVE` / `INACTIVE` |
| DataConnectorType | Picklist | `SalesforceMarketingCloud` for MC |
| SyncStatus | Picklist | `NONE` / sync states |
| ConnectionMethod | Picklist | `Ingress` |
| IsSentosEnabled | Boolean | **Must be True** for segment activation |
| IsActivityEnabled | Boolean | For activity data ingestion |
| AccessType | Picklist | `Shared` / etc. |
| BaseConnectionId | Reference | Parent connection if applicable |
| ExternalRecordIdentifier | String | Read-only, system-generated UUID |

**Writable fields via API**: `ConnectionState`, `IsSentosEnabled`, `IsActivityEnabled`, `AccessType`, `MasterLabel`, `DeveloperName`

### MktDataConnectionCred

Stores credential parameters for connections.

| Field | Type | Notes |
|-------|------|-------|
| DeveloperName | String | e.g., `{ConnName}_accessKey` |
| MasterLabel | String | Same as DeveloperName |
| MktDataConnectionId | Reference | Parent connection |
| CredentialName | String | Credential type identifier |
| Value | Encrypted | Credential value |

**CRITICAL**: The `SalesforceMarketingCloud` connector type **rejects ALL MktDataConnectionCred records**. Every credential name tested returns: "X connection credential is not supported for SalesforceMarketingCloud connector type". MC credentials are stored via the wizard's internal mechanism (likely Named Credentials).

### MktDataConnectionParam

Stores non-credential parameters (like S3 bucket names for AWS connectors).

| Field | Type | Notes |
|-------|------|-------|
| DeveloperName | String | e.g., `{ConnName}_bucketName` |
| MktDataConnectionId | Reference | Parent connection |
| ParamName | String | Parameter identifier |
| Value | Textarea | Parameter value |

**CRITICAL**: Also rejects params for `SalesforceMarketingCloud` type. The MC connector does NOT use MktDataConnectionParam records.

### ActivationTarget

Defines where segments can be sent.

| Field | Type | Notes |
|-------|------|-------|
| MasterLabel | String | Display name |
| DataConConfigurationId | Reference | **The `7M4`-prefix internal config ID — NOT the `9cg` MktDataConnection ID.** Using the `9cg` ID creates a target that looks valid but fails activation with `"Could not get activation target"`. |
| ConnectionType | Picklist | `SalesforceMarketingCloud`, `AmazonS3`, etc. |
| TargetType | Picklist | `DE` (Data Extension), `MCMA` (MC Marketing Audience) |
| TargetStatus | Picklist | `ACTIVE`, `INACTIVE`, `PROCESSING`, `ERROR` |
| RunStatus | Picklist | `PUBLISHING`, `SUCCESS`, `ERROR` |
| OutputFormat | Picklist | `JSON`, `PARQUET`, `CSV` |
| DataSpaceId | Reference | Data space association |
| PlatformName | String | Platform identifier |

**Creation:** the **`/ssot/activation-targets` REST API fails** (`"Required Marketing Cloud Connector
Details are not present"`), but a **direct `POST /sobjects/ActivationTarget` works** provided you pass
the correct `7M4`-prefix `DataConConfigurationId`. The UI also works. See
`guides/data-cloud/data-cloud-to-marketing-cloud.md` Step 2. (Older notes here said "UI only" — that
predated the sObject-API discovery; it is no longer accurate.)

---

## API Operations

### Activate Connection via API

```bash
# Set connection to ACTIVE
sf data update record --sobject MktDataConnection \
  --record-id <connectionId> \
  --values "ConnectionState=ACTIVE" \
  --target-org <org>

# Enable segment activation (IsSentosEnabled = "Send To Segment")
sf data update record --sobject MktDataConnection \
  --record-id <connectionId> \
  --values "IsSentosEnabled=true" \
  --target-org <org>
```

### Query Segments (Data Cloud API)

```bash
sf api request rest "/services/data/v67.0/ssot/segments" --target-org <org>
```

Returns:
```json
{
  "batchSize": 20,
  "offset": 0,
  "segments": [...],
  "totalSize": 0
}
```

### Query Activation Targets (Data Cloud API)

```bash
sf api request rest "/services/data/v67.0/ssot/activation-targets" --target-org <org>
```

### Create Activation Target

**❌ The `/ssot/activation-targets` REST path does NOT work:**

```bash
sf api request rest "/services/data/v67.0/ssot/activation-targets" \
  --method POST \
  --body '{"name":"Target Name","platformType":"SalesforceMarketingCloud","connector":{"name":"Connection Name"}}' \
  --target-org <org>
# → "Required Marketing Cloud Connector Details are not present"
```

**✅ The direct sObject API DOES work** — pass the `7M4`-prefix `DataConConfigurationId`:

```bash
# 1. Find the 7M4 config ID (present after the Step-1 wizard connection exists):
sf data query -q "SELECT DataConConfigurationId FROM ActivationTarget WHERE ConnectionType = 'SalesforceMarketingCloud' LIMIT 1" -o <org> --json
# (if no target exists yet, the 7M4 ID is created by the Step-1 connection — see the guide for
#  alternate discovery routes)

# 2. Create the target:
sf api request rest "/services/data/v67.0/sobjects/ActivationTarget" -o <org> --method POST --body '{
  "MasterLabel": "Target Name",
  "ConnectionType": "SalesforceMarketingCloud",
  "TargetType": "DE",
  "DataConConfigurationId": "<7M4_CONFIG_ID>"
}'
```

Full procedure (including publishing and the email/`contactPointsConfig` caveat) is in
**`guides/data-cloud/data-cloud-to-marketing-cloud.md`**.

### Query Data Spaces

```bash
sf api request rest "/services/data/v67.0/ssot/data-spaces" --target-org <org>
```

---

## Supporting Metadata (Deployed via Metadata API)

These were deployed to support the connection but may not be strictly required if the wizard handles auth internally:

### AuthProvider (MC_Data_Cloud)

```xml
<AuthProvider xmlns="http://soap.sforce.com/2006/04/metadata">
    <friendlyName>Marketing Cloud Data Cloud</friendlyName>
    <providerType>OpenIdConnect</providerType>
    <consumerKey>{mc_client_id}</consumerKey>
    <consumerSecret>{mc_client_secret}</consumerSecret>
    <authorizeUrl>https://{subdomain}.auth.marketingcloudapis.com/v2/authorize</authorizeUrl>
    <tokenUrl>https://{subdomain}.auth.marketingcloudapis.com/v2/token</tokenUrl>
    <defaultScopes>email</defaultScopes>
    <sendAccessTokenInHeader>true</sendAccessTokenInHeader>
    <executionUser>{org_admin_email}</executionUser>
</AuthProvider>
```

### Named Credential (SfMcDataCloud)

```xml
<NamedCredential xmlns="http://soap.sforce.com/2006/04/metadata">
    <allowMergeFieldsInBody>true</allowMergeFieldsInBody>
    <allowMergeFieldsInHeader>true</allowMergeFieldsInHeader>
    <calloutStatus>Enabled</calloutStatus>
    <endpoint>https://{subdomain}.rest.marketingcloudapis.com</endpoint>
    <generateAuthorizationHeader>true</generateAuthorizationHeader>
    <label>Salesforce Marketing Cloud Data Cloud</label>
    <principalType>NamedUser</principalType>
    <protocol>Password</protocol>
    <username>{mc_client_id}</username>
    <password>{mc_client_secret}</password>
</NamedCredential>
```

### External Credential (SfMcDataCloud)

```xml
<ExternalCredential xmlns="http://soap.sforce.com/2006/04/metadata">
    <label>Salesforce Marketing Cloud Data Cloud</label>
    <authenticationProtocol>Oauth</authenticationProtocol>
    <externalCredentialParameters>
        <authProvider>MC_Data_Cloud</authProvider>
        <parameterName>MC_Data_Cloud</parameterName>
        <parameterType>AuthProvider</parameterType>
    </externalCredentialParameters>
    <externalCredentialParameters>
        <parameterName>MC_Named_Principal</parameterName>
        <parameterType>NamedPrincipal</parameterType>
        <sequenceNumber>1</sequenceNumber>
    </externalCredentialParameters>
</ExternalCredential>
```

---

## Common Errors & Gotchas

### 1. MktDataConnectionCred rejects ALL credential names for MC
**Error**: `"X connection credential is not supported for SalesforceMarketingCloud connector type"`
**Tested names that ALL fail**: namedCredential, clientId, accessKey, username, password, secret, key, credential, connection, subdomain, endpoint, baseUrl, instanceUrl, tssd, mid, accountId, authToken, oauthToken, accessToken, token, apiKey, externalCredential, namedCredentialId
**Solution**: Don't try to create credential records for MC connections. Use the wizard UI.

### 2. ActivationTarget creation fails with the wrong config ID
**Error**: `"insufficient access rights on cross-reference id"` (early attempts), or a target that
saves but later fails activation with `"Could not get activation target"`.
**Cause**: Passing the **`9cg` MktDataConnection ID** as `DataConConfigurationId`. That is the wrong
record.
**Solution**: Use the **`7M4`-prefix `DataConConfigurationId`** with `POST /sobjects/ActivationTarget`
(see API Operations above). The sObject API path works; the SSOT REST path does not.

### 3. SSOT API `/ssot/activation-targets` POST needs wizard-stored details
**Error**: `"Required Marketing Cloud Connector Details are not present"`
**Cause**: The wizard stores MC auth details in an internal format the SSOT REST endpoint can't read.
**Solution**: Don't use the `/ssot/activation-targets` REST endpoint for creation. Use
`POST /sobjects/ActivationTarget` with the `7M4` config ID, or the Data Cloud UI.

### 3b. `contactPointsConfig` (email) is silently stripped by the API
**Symptom**: You pass `contactPointsConfig` when creating the activation, but the GET response shows
`contactPoints: []` and the published DE has no email column.
**Cause**: The SSOT activation API strips `contactPointsConfig` on POST.
**Solution**: Create the activation via the **Data Cloud UI** when you need email in the DE — UI-created
activations include the EmailAddress field with `IsSendable=true`. Also expect a 2–8h DE-population lag.

### 4. ExternalRecordIdentifier is read-only
**Error**: `"Unable to create/update fields: ExternalRecordIdentifier"`
**Cause**: System-generated field, cannot be set manually
**Solution**: Let the system assign it

### 5. Named Credential with OAuth 2.0 Auth Provider shows "Pending"
**Cause**: OpenIdConnect Auth Provider requires interactive authorization flow
**Solution**: Either complete the OAuth authorization in the browser, or switch to Password protocol with client_id as username and client_secret as password

### 6. Data Cloud app not accessible via standard URLs
**Error**: "The app you're trying to view is invalid or inaccessible"
**Cause**: Data Cloud uses a special app context
**Solution**: Use the App Launcher → search "Data Cloud" to access it

### 7. Classic MC Connect (et4ae5) is NOT what you need for segments
**Symptom**: Navigating to et4ae5 config pages, seeing MC login (username/password) form
**Cause**: et4ae5 is the traditional CRM sync connector, not the Data Cloud connector
**Solution**: Use Setup → Data Cloud → Salesforce Integrations → Marketing → Marketing Cloud Engagement

---

## Org-Specific Values

Per-org connection IDs, credentials, and instance URLs live in `org-state/<alias>.md`. This reference is org-agnostic.

How to discover your org's values:
- MC Connection ID: `<connectionId>` (prefix: 9cg) — discover via: `sf data query --query "SELECT Id FROM MktDataConnection WHERE DataConnectorType = 'SalesforceMarketingCloud'" -o <org>`
- Default Data Space ID: `<dataSpaceId>` (prefix: 0vh) — discover via: `sf api request rest "/services/data/v67.0/ssot/data-spaces" -o <org>`
- MC Account/MID: `<MID>` — discover in MC Setup > Account Settings

---

## The activation sequence (org-agnostic)

The end-to-end path, in order. **Track which steps are done for your org in `org-state/<alias>.md`**
— this reference does not hold live status.

1. **Create the MC Engagement connection** via the wizard (Step 1 above) → `MktDataConnection` ACTIVE,
   `IsSentosEnabled=True`.
2. **Find the `7M4`-prefix `DataConConfigurationId`** (created alongside the connection).
3. **Create the Activation Target** — `POST /sobjects/ActivationTarget` with the `7M4` ID, or via UI
   (UI required if you need email in the DE).
4. **Build & publish a segment** on a hydrated DMO (`ssot__Individual__dlm`) with member count > 0.
5. **Create the activation** targeting the activation target, and publish it.
6. **Verify in MC** that the DE/audience appeared (expect a 2–8h population lag).

Full procedure with commands: **`guides/data-cloud/data-cloud-to-marketing-cloud.md`**.

---

## Useful SF CLI Commands

```bash
# Check MC connection status
sf data query --query "SELECT Id, MasterLabel, ConnectionState, IsSentosEnabled FROM MktDataConnection WHERE DataConnectorType = 'SalesforceMarketingCloud'" --target-org <org>

# List all Data Cloud connections
sf data query --query "SELECT Id, MasterLabel, ConnectionState, DataConnectorType FROM MktDataConnection" --target-org <org>

# Check activation targets
sf data query --query "SELECT Id, MasterLabel, ConnectionType, TargetType, TargetStatus FROM ActivationTarget" --target-org <org>

# Query segments via SSOT API
sf api request rest "/services/data/v67.0/ssot/segments" --target-org <org>

# Query data spaces
sf api request rest "/services/data/v67.0/ssot/data-spaces" --target-org <org>

# Check audit trail for connection changes
sf data query --query "SELECT Action, Display, CreatedDate FROM SetupAuditTrail WHERE CreatedDate = TODAY ORDER BY CreatedDate DESC LIMIT 20" --target-org <org>
```

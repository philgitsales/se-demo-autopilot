# MCP Server Setup — Connect Claude Code to Salesforce Platforms

> **Purpose**: Install and configure MCP (Model Context Protocol) servers so Claude Code can interact directly with Salesforce Core, Marketing Cloud Engagement, and Data Cloud without manual API wrangling.
> **Time**: ~15 minutes total (5 min for local, ~5 min each for hosted servers)
> **Manual Steps**: 1 for DX MCP, 3-4 for each hosted MCP (UI clicks + browser OAuth)

---

## What Are MCP Servers?

MCP servers expose platform capabilities as **tools** that Claude Code can call directly. Instead of writing complex API calls, Claude can just call a tool like `sfmc_create_data_extension` or `query_sobject`.

There are two types:

| Type | How it works | Auth model |
|------|-------------|------------|
| **Local** | Runs as a process on your machine; Claude Code spawns it | Reuses existing CLI credentials |
| **Hosted** | Runs on Salesforce infrastructure; Claude Code connects via HTTPS | OAuth (ECA or Installed Package) |

---

## Which MCPs to Install

| MCP Server | Type | Priority | What it gives you |
|------------|------|----------|-------------------|
| [Salesforce DX MCP](#1-salesforce-dx-mcp-local) | Local | 1 - Install first | 60+ tools: SOQL, metadata deploy/retrieve, Apex tests, permission sets, DevOps |
| [MCE MCP Server](#2-marketing-cloud-engagement-mcp-hosted) | Hosted | 2 - High value | Data Extensions CRUD, Journeys, Automations, Email, SMS, Contacts |
| [Data 360 MCP](#3-data-360-mcp-hosted) | Hosted | 3 - High value | SQL queries against unified Data Cloud profiles |

### Not Installing (and why)

| MCP Server | Why skip |
|------------|----------|
| Hosted SObject servers (`sobject-all`, etc.) | Redundant with DX MCP which already provides full SOQL/CRUD |
| Tableau Next | Only needed if Tableau Next is provisioned and demos require analytics |
| Heroku MCP | Only needed for deploying/managing Heroku apps |
| MuleSoft MCP | Only needed for Anypoint Platform integration demos |

---

## Prerequisites

Before starting, ensure:

- [ ] **Salesforce CLI installed** — see [salesforce-cli-setup.md](../salesforce-cli-setup.md)
- [ ] **SF CLI authenticated to your org** — `sf org login web --alias YOUR_ALIAS`
- [ ] **Node.js v18+** installed (for local MCP)
- [ ] **Claude Code** installed and working
- [ ] **Admin access** to the target SDO org
- [ ] **MCE Admin access** to the target Marketing Cloud Business Unit (for MCE MCP)

---

## 1. Salesforce DX MCP (Local) — INSTALLED & WORKING

**Install Guide**: [GitHub — salesforcecli/mcp](https://github.com/salesforcecli/mcp)
**Official Docs**: [Level Up Your Developer Tools with Salesforce DX MCP](https://developer.salesforce.com/blogs/2025/06/level-up-your-developer-tools-with-salesforce-dx-mcp)
**Status**: ✅ Connected (July 2026)
**Org**: `qbrix_sdo` (`00DKa00000feW6HMAU`)

### What it is

A **local npm package** (`@salesforce/mcp`) that runs on your machine. It is NOT the same as the Salesforce CLI itself — it's a separate tool that wraps SF CLI capabilities into MCP tools. It reuses your existing CLI-authenticated org sessions, so no additional auth setup is needed.

> **Important**: This MCP only works in the **Claude Code CLI** (terminal). It does NOT work in hosted environments (claude.ai connectors) because those can't spawn local processes.

### Our Working Config

The final working `.mcp.json` in the project root:

```json
{
  "mcpServers": {
    "salesforce-dx": {
      "command": "/opt/homebrew/bin/npx",
      "args": ["-y", "@salesforce/mcp", "--orgs", "qbrix_sdo", "--dynamic-tools"]
    }
  }
}
```

**Two critical things we learned:**
1. **Use the full path to `npx`** (`/opt/homebrew/bin/npx`) — Claude Code's subprocess environment doesn't inherit your shell's full PATH, so bare `npx` fails silently.
2. **`--dynamic-tools` is required** — Without a toolset flag, the MCP throws `Error: Tool registration error. Start server with one of the following flags: --toolsets, --tools, --dynamic-tools`. The `--dynamic-tools` flag starts with core tools and lets you enable more on the fly.

### Step-by-Step Install (What We Actually Did)

#### Prerequisites

1. **Salesforce CLI** installed and authenticated:
   ```bash
   sf org list  # Verify qbrix_sdo shows "Connected"
   ```

2. **Node.js** installed (we didn't have it — only had Bun):
   ```bash
   brew install node
   # Verify:
   which npx  # Should show /opt/homebrew/bin/npx
   npx --version  # Should show 11.x+
   ```

#### Step 1: Create `.mcp.json` in project root

```json
{
  "mcpServers": {
    "salesforce-dx": {
      "command": "/opt/homebrew/bin/npx",
      "args": ["-y", "@salesforce/mcp", "--orgs", "qbrix_sdo", "--dynamic-tools"]
    }
  }
}
```

> **For other orgs**: Replace `qbrix_sdo` with your SF CLI org alias.

#### Step 2: Approve the MCP in Claude Code

When you launch Claude Code CLI in this project for the first time after adding the MCP, it will prompt:

```
New MCP server found in this project: salesforce-dx

MCP servers may execute code or access system resources. All tool calls
require approval. Learn more in the MCP documentation.

  1. Use this MCP server
› 2. Use this and all future MCP servers in this project
  3. Continue without using this MCP server
```

**Select option 2** — this auto-approves future MCPs in this project (saves hassle when adding MCE MCP and Data 360 later).

This writes to `.claude/settings.local.json`:
```json
{
  "enabledMcpjsonServers": ["salesforce-dx"],
  "enableAllProjectMcpServers": true
}
```

#### Step 3: Verify connection

```
/mcp
```

You should see:
```
Project MCPs (/path/to/se-demo-autopilot/.mcp.json)
  salesforce-dx · ✔ connected · X tools
```

### Key `--orgs` values

| Value | Description |
|-------|-------------|
| `YOUR_ALIAS` | Specific org by alias (recommended) |
| `DEFAULT_TARGET_ORG` | Access your default org |
| `DEFAULT_TARGET_DEV_HUB` | Access your default Dev Hub |
| `ALLOW_ALL_ORGS` | Access all locally authorized orgs (use with caution) |

### Toolset Flags

| Flag | Behavior |
|------|----------|
| `--dynamic-tools` | Starts with `core` + `data` toolsets; use `enable_tools` / `list_tools` to add more at runtime (RECOMMENDED) |
| `--toolsets core,data,metadata,testing` | Loads specific toolsets at startup |
| `--tools get_username,run_soql_query` | Loads specific individual tools |

### Available Toolsets (17 total, 60+ tools)

| Toolset | What it does |
|---------|-------------|
| `core` | Always on — org identity, resume long-running ops |
| `data` | Run SOQL queries |
| `metadata` | Deploy/retrieve metadata |
| `testing` | Run Apex tests, run Agent tests |
| `orgs` | List, create, delete orgs (some NON-GA) |
| `users` | Assign permission sets |
| `devops` | Full DevOps Center workflow (12 tools) |
| `lwc-experts` | 43 LWC tools — dev, LDS, SLDS, testing, migration |
| `aura-experts` | Aura to LWC migration tools |
| `code-analysis` | Salesforce Code Analyzer static analysis |
| `experts-validation` | Validate & score LWC components (0-100) |
| `mobile` | Mobile LWC — barcode, NFC, biometrics, geofencing, etc. |
| `mobile-core` | Subset of mobile: barcode, biometrics, location, offline |
| `scale-products` | Scan Apex classes for performance antipatterns |
| `enrichment` | Metadata enrichment (NON-GA) |

### Troubleshooting

| Symptom | Cause | Fix |
|---------|-------|-----|
| `salesforce-dx · ✘ failed` (no further detail) | `npx` not in Claude Code's PATH | Use full path: `/opt/homebrew/bin/npx` in `.mcp.json` |
| `Error: Tool registration error` | Missing toolset flag (required since mid-2026) | Add `--dynamic-tools` to args |
| `⏸ Pending approval` | First time — MCP needs explicit approval | Select option 1 or 2 at the prompt |
| "No default org" | `--orgs` value doesn't match any authenticated org | Run `sf org list` and use the correct alias |
| MCP doesn't appear in `/mcp` at all | `.mcp.json` not in project root or JSON syntax error | Check file location and validate JSON |
| "npx: command not found" (in terminal) | Node.js not installed | `brew install node` |
| Tools timeout | Org session expired | Run `sf org login web --alias qbrix_sdo` again |
| Works in CLI but not in claude.ai | Local MCPs can't spawn in hosted environments | Expected — use `mcp-adaptor` in hosted sessions |
| Deprecation warnings on startup | Old dependencies in `@salesforce/mcp` | Harmless — ignore. MCP still works |

### What Didn't Work (Dead Ends)

| Attempt | Why it failed |
|---------|---------------|
| Bare `"command": "npx"` | Claude Code subprocess can't find `npx` — not in its PATH |
| No `--dynamic-tools` flag | `@salesforce/mcp` requires a toolset flag; crashes without one |
| `/mcp` in hosted environments | Returns "not available in this environment" — local MCPs need CLI |

---

## 2. Marketing Cloud Engagement MCP (Hosted)

**Official Setup Guide**: [Set Up the MCP Server — MCE MCP](https://developer.salesforce.com/docs/marketing/mce-mcp/guide/mce-mcp-setup.html)
**Overview**: [MCP Server for Marketing Cloud Engagement](https://developer.salesforce.com/docs/marketing/mce-mcp/guide/mce-mcp.html)
**Tool Reference**: [MCE MCP Tool Reference](https://developer.salesforce.com/docs/marketing/mce-mcp/references)
**GA Announcement**: [The MCP Server for MCE is Now GA](https://developer.salesforce.com/blogs/2026/06/the-mcp-server-for-marketing-cloud-engagement-is-now-ga)

### What it is

A **Salesforce-hosted** MCP server (no local install). It exposes MCE capabilities as tools that Claude Code calls over HTTPS. Does NOT require Agentforce — it's standalone and works with any MCP-compatible client.

### What it exposes

- Data Extensions (full CRUD + querying records)
- Journeys (build, publish, pause, stop, update, manage contacts)
- Automations (create, run, validate SQL Query activities)
- Email (create/update emails, templates, Content Builder assets)
- SMS (create keywords, definitions, send transactional messages)
- Push notifications
- Contacts (retrieve keys, subscription status, attributes)
- Utilities (describe schemas, retrieve subscriber lists, sender profiles, time zones)

### Step 1: Create Installed Package in MCE (Manual — UI)

1. Log into Marketing Cloud Engagement
2. Navigate to **Setup** → **Apps** → **Installed Packages** → click **New**
3. Give it a name (e.g., "Claude Code MCP")
4. Click **Add Component** → select **API Integration**
5. Select **Public App** as the integration type
6. In **Redirect URIs**, enter a temporary placeholder (e.g., `https://placeholder.com`), then **Save**
7. Copy your **Client ID** and note your **Tenant ID** (this is your MID/Business Unit ID)
8. Now update the Redirect URI to the correct value:
   ```
   https://mai-mce-mcp-cdp1.sfdc-yfeipo.svc.sfdcfc.net/t/{YOUR_TENANT_ID}/c/{YOUR_CLIENT_ID}/api/mcp/oauth/callback
   ```
   (Replace `{YOUR_TENANT_ID}` and `{YOUR_CLIENT_ID}` with your actual values)
   > **Note**: The canvas reference shows a shortened form (`{tenantId}/c/{clientId}/api/mcp/oauth/callback`). The full URL above includes the MCP server host prefix and is what you should actually enter.
9. Set **permission scopes** — select all capabilities you need:
   - Data Extensions: Read and Write
   - Journeys: Read and Write
   - Automations: Read and Write
   - Email: Read and Write
   - Contacts: Read and Write
   - SMS: Read and Write (if applicable)
10. **Save** the package

### Step 2: Add to Claude Code

Run this command in your terminal (replace the placeholders):

```bash
claude mcp add mce-mcp --transport http "https://mai-mce-mcp-cdp1.sfdc-yfeipo.svc.sfdcfc.net/t/{YOUR_TENANT_ID}/c/{YOUR_CLIENT_ID}/api/mcp"
```

> **EU orgs**: Use `sfdc-yzvdd4` instead of `sfdc-yfeipo`:
> ```
> https://mai-mce-mcp-cdp1.sfdc-yzvdd4.svc.sfdcfc.net/t/{TENANT_ID}/c/{CLIENT_ID}/api/mcp
> ```

### Step 3: Authenticate (Manual — Browser)

1. In Claude Code, run: `/mcp`
2. Select `mce-mcp` from the list
3. Click **Authenticate**
4. A browser window opens — log in with your MCE credentials and click **Allow**
5. The connection should now show as authenticated

### Step 4: Verify

Ask Claude Code something like:
```
List all data extensions in my Marketing Cloud account
```

If it returns results, the MCP is working.

### Troubleshooting

| Error | Cause | Fix |
|-------|-------|-----|
| "Authorization failed" | Redirect URI mismatch | Double-check the URI includes your exact tenant ID and client ID |
| 401 after authenticating | Token scoped to wrong BU | Ensure the Installed Package is on the correct Business Unit |
| Write operations fail (403) | Scopes not set correctly | Go to Installed Package → API Integration → verify Read **and Write** are checked |
| Write fails despite correct scopes | Stale OAuth token | Disconnect and re-authenticate (`/mcp` → disconnect → reconnect) |
| "ERR_NAME_NOT_RESOLVED" | Wrong MCP host for your environment | Use the US or EU URL as appropriate; QA environments have different hosts |
| Permissions are per-package | Not per-user role | All access is controlled by the Installed Package scopes, not individual user permissions |

### Known Limitations

- No batch operations (one API call per object creation)
- No folder creation tool (read-only for folder listing)
- No wildcard search for Data Extensions (must provide search terms)
- For bulk work (100+ DEs), consider using REST/SOAP CLI instead
- Multi-BU: token is scoped to the BU where the package was created

---

## 3. Data 360 MCP (Hosted)

**Setup Guide**: [Connect Claude with Salesforce Hosted MCP Servers](https://developer.salesforce.com/blogs/2026/05/connect-claude-with-salesforce-hosted-mcp-servers)
**Reference**: [Standard Servers Reference](https://developer.salesforce.com/docs/platform/hosted-mcp-servers/guide/servers-reference.html)
**ECA Creation**: [Create External Client App](https://developer.salesforce.com/docs/platform/hosted-mcp-servers/guide/create-external-client-app.html)

### What it is

A **Salesforce-hosted** MCP server that lets you run SQL queries directly against unified Data Cloud profiles. Ideal for querying Identity Resolution results, unified contact records, and calculated insights.

### What it exposes

- SQL queries against unified customer data (Data Cloud)
- Access to all Data Model Objects (DMOs), unified profiles, and calculated insights
- Results come back as structured data Claude can analyze

### Step 1: Enable MCP Service in Setup (Manual — UI)

1. In your Salesforce org, go to **Setup**
2. Search for **MCP Servers** in Quick Find
3. Under **API Catalog** → **MCP Servers**, find `data-cloud-sql`
4. Click **Activate**

### Step 2: Create External Client App (Manual — UI)

1. In Setup, search for **App Manager** or navigate to **Setup** → **Apps** → **App Manager**
2. Click **New Connected App** → select **External Client App**
3. Configure:
   - **App Name**: "Claude Code Data 360" (or similar)
   - **Callback URL**: `http://localhost:8082/callback`
   - **Selected OAuth Scopes**: `mcp_api`, `refresh_token` (or `offline_access`)
   - **Require Proof Key for Code Exchange (PKCE)**: Checked
   - **Require Secret for Web Server Flow**: Unchecked (public PKCE client)
   - **Require Secret for Refresh Token Flow**: Unchecked
4. **Save** and copy the **Consumer Key** (Client ID)

### Step 3: Add to Claude Code

```bash
claude mcp add data-360 --transport http "https://api.salesforce.com/platform/mcp/v1/platform/data-cloud-sql" --callback-port 8082 --client-id YOUR_CONSUMER_KEY
```

> **Sandbox/Scratch orgs**: Use the sandbox URL:
> ```
> https://api.salesforce.com/platform/mcp/v1/sandbox/data-cloud-sql
> ```

### Step 4: Authenticate (Manual — Browser)

1. In Claude Code, run: `/mcp`
2. Select `data-360`
3. Click **Authenticate**
4. Browser opens — log in with your Salesforce credentials → **Allow**

### Step 5: Verify

Ask Claude Code:
```
Run a Data Cloud SQL query: SELECT * FROM UnifiedIndividual__dlm LIMIT 5
```

### Troubleshooting

| Error | Cause | Fix |
|-------|-------|-----|
| "Incompatible auth server: Does not support dynamic client registration" | ECA not created yet | You MUST create the External Client App first — Salesforce disabled DCR |
| "Server returned 401 after successful authentication" | Token/audience mismatch (common with My Domain orgs) | Ensure you're using the correct login URL; try re-authenticating |
| `data-cloud-sql` not visible in Setup → MCP Servers | Feature not enabled for your org | Check that Data Cloud is provisioned and the MCP feature perm is enabled |
| "client identifier invalid" | Wrong Consumer Key or ECA not enabled | Verify ECA is marked as **Enabled** and the Consumer Key matches |
| Port already in use | Another process on port 8082 | Use a different port: `--callback-port 8083` and update ECA callback URL to match |

---

## Tool Priority Rules (for CLAUDE.md)

Once all MCPs are installed, add these routing rules to your project's `CLAUDE.md`:

```markdown
### Tool Priority

**Salesforce Core (SDO):**
1. SF CLI (`sf` commands) — default for metadata deployments, org config, permission sets
2. `mcp-adaptor` — default for object queries, searching, reading org data
3. Salesforce DX MCP — fallback if CLI/adaptor fails; also use for SOQL, Apex tests, DevOps workflows

**Marketing Cloud Engagement:**
1. MCE MCP Server — default for ALL MCE work (DEs, journeys, emails, automations, SMS, contacts)
2. MC REST/SOAP CLI — fallback for bulk operations (100+ items) or capabilities MCP doesn't cover (folder creation, batch upserts)

**Data Cloud:**
1. Data 360 MCP — default for SQL queries against unified profiles and DMOs
2. SF CLI + Data Cloud SOQL — fallback for Data Cloud metadata operations or if Data 360 MCP is unavailable
```

---

## All Published Salesforce MCP Servers (Reference Catalog)

For completeness, here is the full catalog of available Salesforce MCP servers as of July 2026. The servers above are the ones relevant to this project; the rest are documented here for future reference.

### Hosted MCP Servers (GA — April 2026)

All require an External Client App (ECA) with OAuth 2.0 + PKCE auth.

| Server | Production URL | Sandbox URL | Capabilities |
|--------|---------------|-------------|--------------|
| **SObject All** | `https://api.salesforce.com/platform/mcp/v1/platform/sobject-all` | `.../v1/sandbox/platform/sobject-all` | Full CRUD + SOQL + SOSL on all objects |
| **SObject Reads** | `https://api.salesforce.com/platform/mcp/v1/platform/sobject-reads` | `.../v1/sandbox/platform/sobject-reads` | Read/query only (recommended starting point) |
| **SObject Mutations** | `https://api.salesforce.com/platform/mcp/v1/platform/sobject-mutations` | `.../v1/sandbox/platform/sobject-mutations` | Create + update, no delete |
| **SObject Deletes** | `https://api.salesforce.com/platform/mcp/v1/platform/sobject-deletes` | `.../v1/sandbox/platform/sobject-deletes` | Delete only |
| **Data 360** | `https://api.salesforce.com/platform/mcp/v1/platform/data-cloud-sql` | `.../v1/sandbox/data-cloud-sql` | SQL queries against unified customer data |
| **Tableau Next** | `https://api.salesforce.com/platform/mcp/v1/analytics/tableau-next` | `.../v1/sandbox/analytics/tableau-next` | Discover semantic models, query KPIs, execute analytics |

> URL pattern: `https://api.salesforce.com/platform/mcp/v1/{platform|sandbox}/{server-name}`

### Other MCP Servers

| Server | Type | Guide | Use Case |
|--------|------|-------|----------|
| **Heroku MCP** | Local (npm) | [Agentforce Dev Guide — MCP](https://developer.salesforce.com/docs/ai/agentforce/guide/mcp.html) | Deploy and manage Heroku apps from Claude Code |
| **MuleSoft MCP** | Local (npm) | [Agentforce Dev Guide — MCP](https://developer.salesforce.com/docs/ai/agentforce/guide/mcp.html) | Interact with Anypoint Platform; expose MuleSoft APIs as MCP tools |

---

## Summary Table

| MCP | Type | Auth | Install Command |
|-----|------|------|-----------------|
| Salesforce DX | Local / CLI | SF CLI `org login` | Add to `.mcp.json` |
| MCE MCP Server | Hosted | Installed Package + OAuth | `claude mcp add mce-mcp --transport http {URL}` |
| Data 360 | Hosted | ECA + OAuth | `claude mcp add data-360 --transport http {URL} --callback-port 8082 --client-id {KEY}` |

---

## Source Reference

This guide was built from:
- [Slack Canvas: Salesforce MCP Install Guides & Published MCP Catalog](https://salesforce.enterprise.slack.com/docs/T01G0063H29/F0BEMCG2CUB)
- Slack research: `#solutions-ai-tooling`, `#mce-mcp-server-feedback`, `#hosted-mcp-server-contributions`
- Official docs linked throughout

---

## Slack Canvas (Full Content)

Below is the full content of the reference canvas for posterity:

<details>
<summary>Click to expand: Salesforce MCP Install Guides & Published MCP Catalog (Slack Canvas F0BEMCG2CUB)</summary>

# Salesforce MCP Install Guides & Published MCP Catalog

> Reference for Claude Code app building demo environments with custom use cases across SDO + MCDO.

---

## 1. Salesforce DX MCP Server (Core SDO)

**Install Guide**: [GitHub — salesforcecli/mcp](https://github.com/salesforcecli/mcp)
**Official Docs**: [Level Up Your Developer Tools with Salesforce DX MCP](https://developer.salesforce.com/blogs/2025/06/level-up-your-developer-tools-with-salesforce-dx-mcp)

This is a **separate npm package** (`@salesforce/mcp`) that is NOT the same as the Salesforce CLI. However, it reuses your existing CLI-authenticated org sessions, so no additional auth setup is needed if you've already run `sf org login` for your SDO.

### Claude Code `.mcp.json` snippet

```json
{
  "mcpServers": {
    "salesforce-dx": {
      "command": "npx",
      "args": ["-y", "@salesforce/mcp", "--orgs", "YOUR_ORG_ALIAS_OR_USERNAME"]
    }
  }
}
```

### Key `--orgs` values

| Value | Description |
|-------|-------------|
| `ALLOW_ALL_ORGS` | Access all locally authorized orgs (use with caution) |
| `DEFAULT_TARGET_ORG` | Access your default org |
| `DEFAULT_TARGET_DEV_HUB` | Access your default Dev Hub |
| `username or alias` | Specific org by alias |

### Available Toolsets (17 total, 60+ tools)

| Toolset | What it does |
|---------|-------------|
| `core` | Always on — org identity, resume long-running ops |
| `data` | Run SOQL queries |
| `metadata` | Deploy/retrieve metadata |
| `testing` | Run Apex tests, run Agent tests |
| `orgs` | List, create, delete orgs (some NON-GA) |
| `users` | Assign permission sets |
| `devops` | Full DevOps Center workflow (12 tools) |
| `lwc-experts` | 43 LWC tools — dev, LDS, SLDS, testing, migration |
| `aura-experts` | Aura to LWC migration tools |
| `code-analysis` | Salesforce Code Analyzer static analysis |
| `experts-validation` | Validate & score LWC components (0-100) |
| `mobile` | Mobile LWC — barcode, NFC, biometrics, geofencing, etc. |
| `mobile-core` | Subset of mobile: barcode, biometrics, location, offline |
| `scale-products` | Scan Apex classes for performance antipatterns |
| `enrichment` | Metadata enrichment (NON-GA) |

---

## 2. Marketing Cloud Engagement MCP Server (MCDO)

**Official Setup Guide**: [Set Up the MCP Server — MCE MCP](https://developer.salesforce.com/docs/marketing/mce-mcp/guide/mce-mcp-setup.html)
**Overview**: [MCP Server for Marketing Cloud Engagement](https://developer.salesforce.com/docs/marketing/mce-mcp/guide/mce-mcp.html)
**GA Announcement**: [The MCP Server for MCE is Now GA](https://developer.salesforce.com/blogs/2026/06/the-mcp-server-for-marketing-cloud-engagement-is-now-ga)

This is a **Salesforce-hosted** server (no local install). Setup is done entirely in the MCE UI.

### Setup Steps

1. In MCE Setup → **Apps** → **Installed Packages** → **New**
2. Add an **API Integration** component → select **Public App**
3. Enter a temporary placeholder in Redirect URIs, save, copy your **Client ID** and **Tenant ID**
4. Update the Redirect URI to: `{tenantId}/c/{clientId}/api/mcp/oauth/callback`
5. Set **permission scopes** (only what you need, e.g. Data Extensions Read/Write)

### Claude Code connection command (US)

```bash
claude mcp add CONFIG_NAME --transport http https://{tenantID}/c/{clientID}/api/mcp
```

Then in Claude Code: `/mcp` → select connection → **Authenticate**

### What it exposes

- Data Extensions (CRUD)
- Journeys & automations
- Contact/subscriber data
- Transactional messaging
- Tools are nearly 1:1 with MCE REST API endpoints (e.g. `sfmc_get_data_extensions` ~ `data/v1/customobjects`)

---

## 3. All Published Salesforce MCPs (Beyond SDO + MCDO)

### Salesforce Hosted MCP Servers (GA — April 2026)

Hosted on Salesforce infrastructure. Require an **External Client App (ECA)** for OAuth 2.0 + PKCE auth. Enable in Setup → User Interface → **Enable MCP Service**.

**Setup Guide**: [Connect Claude with Salesforce Hosted MCP Servers](https://developer.salesforce.com/blogs/2026/05/connect-claude-with-salesforce-hosted-mcp-servers)
**Reference**: [Standard Servers Reference](https://developer.salesforce.com/docs/platform/hosted-mcp-servers/guide/servers-reference.html)

| Server | Production URL | Sandbox URL | Capabilities |
|--------|---------------|-------------|--------------|
| **SObject All** | `https://api.salesforce.com/platform/mcp/v1/platform/sobject-all` | `https://api.salesforce.com/platform/mcp/v1/sandbox/platform/sobject-all` | Full CRUD + SOQL + SOSL on all objects |
| **SObject Reads** | `https://api.salesforce.com/platform/mcp/v1/platform/sobject-reads` | `https://api.salesforce.com/platform/mcp/v1/sandbox/platform/sobject-reads` | Read/query only (recommended starting point) |
| **SObject Mutations** | `https://api.salesforce.com/platform/mcp/v1/platform/sobject-mutations` | `https://api.salesforce.com/platform/mcp/v1/sandbox/platform/sobject-mutations` | Create + update, no delete |
| **SObject Deletes** | `https://api.salesforce.com/platform/mcp/v1/platform/sobject-deletes` | `https://api.salesforce.com/platform/mcp/v1/sandbox/platform/sobject-deletes` | Delete only |
| **Data 360** | `https://api.salesforce.com/platform/mcp/v1/platform/data-cloud-sql` | `https://api.salesforce.com/platform/mcp/v1/sandbox/data-cloud-sql` | SQL queries against unified customer data |
| **Tableau Next** | `https://api.salesforce.com/platform/mcp/v1/analytics/tableau-next` | `https://api.salesforce.com/platform/mcp/v1/sandbox/analytics/tableau-next` | Discover semantic models, query KPIs, execute analytics |

> All URLs follow the pattern: `https://api.salesforce.com/platform/mcp/v1/{platform|sandbox}/{server-name}`

---

### Heroku MCP Server

**Guide**: [Agentforce Developer Guide — MCP Solutions](https://developer.salesforce.com/docs/ai/agentforce/guide/mcp.html)

Facilitates interaction between LLMs and the Heroku Platform. Useful for deploying and managing Heroku apps from Claude Code. Can host custom MCP servers with built-in DevOps + Agentforce AppLink.

Sample prompts:
- "List all my Heroku apps associated with the AwesomeSauce team"
- "Deploy the HerokuRules project"

---

### MuleSoft MCP Server

**Guide**: [Agentforce Developer Guide — MCP Solutions](https://developer.salesforce.com/docs/ai/agentforce/guide/mcp.html)

Two flavors:
- **MuleSoft MCP Server** — Interact with the Anypoint Platform (create Mule projects, deploy apps)
- **Anypoint Connector for MCP** — Expose your existing MuleSoft APIs as MCP tools to any LLM

Sample prompts:
- "Create a Mule project that creates an order in NetSuite every time an Opportunity moves to Closed Won"
- "Get a list of all approved vendors, including their product categories"

---

## Summary: Full MCP Landscape

| Layer | MCP | Type | Auth |
|-------|-----|------|------|
| SDO (core platform) | Salesforce DX MCP (`@salesforce/mcp`) | Local / CLI | SF CLI `org login` |
| MCDO | MCE MCP Server | Hosted | Installed Package + OAuth |
| Platform data R/W | Hosted SObject servers | Hosted | ECA + OAuth |
| Unified data | Data 360 | Hosted | ECA + OAuth |
| Analytics | Tableau Next | Hosted | ECA + OAuth |
| Infrastructure | Heroku MCP | npm/local | Heroku CLI |
| Integration | MuleSoft MCP | npm/local | Anypoint creds |

</details>

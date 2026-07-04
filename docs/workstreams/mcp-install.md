# Workstream: MCP Server Installation

| Field | Value |
|---|---|
| Guide | `setup-guides/mcp-setup/README.md` |
| Current Step | COMPLETE |
| Status | Done ✅ |
| Last Updated | 2026-07-04 |

---

## Context

Installing MCP servers to give Claude Code direct access to Salesforce platforms. Two MCPs planned: Salesforce DX (local) and MCE MCP (hosted). Data 360 and other hosted Salesforce MCPs were evaluated and dropped due to excessive manual OAuth setup for minimal value.

---

## Progress

### 1. Salesforce DX MCP (Local) — DONE ✅

- [x] Install Node.js (`brew install node`)
- [x] Create `.mcp.json` with full path to npx + `--dynamic-tools` flag
- [x] Approve MCP in Claude Code (selected option 2 — auto-approve future MCPs)
- [x] Verify connected in `/mcp`
- [x] Committed & pushed

**Issues solved:**
- `npx` not in PATH → fixed with full path `/opt/homebrew/bin/npx`
- Missing toolset flag → fixed with `--dynamic-tools`

### 2. Data 360 MCP (Hosted) — SKIPPED ❌

**Why skipped:** Too much manual setup (External Client App + OAuth ceremony in browser) for minimal value. Data 360 only does read-only SQL queries against Data Cloud — same thing achievable via `sf` CLI or `mcp-adaptor` SOQL. OAuth kept failing with `OAUTH_APPROVAL_ERROR_GENERIC` even after correct configuration. Not worth the effort.

**What was done (can be revisited later):**
- Activated all 7 hosted MCP servers in Setup (they remain active)
- Created ECA "Claude Code Data 360_v2" (ID: `0xIKa000000ChOq`) — still exists in org, can delete later
- Consumer Key obtained but OAuth flow failed

### 3. MCE MCP (Hosted) — DONE ✅

**Value:** High — direct programmatic access to Data Extensions, Journeys, Emails, Automations, Contacts, SMS. This is core to demo-building automation.

**Setup steps:**
- [x] **Step 1: Create Installed Package in MCE**
  - Package name: `Claude Code MCP`
  - Client ID: `6c4pbqvi8tpc3xt3niv4ybzi`
  - Tenant ID (subdomain): `mcmn8m8yvnsgn6fnl3jft2xmc6s4`
  - MID (numeric): `523019897`
  - Redirect URI: `https://mai-mce-mcp-cdp1.sfdc-yfeipo.svc.sfdcfc.net/t/mcmn8m8yvnsgn6fnl3jft2xmc6s4/c/6c4pbqvi8tpc3xt3niv4ybzi/api/mcp/oauth/callback`
  - Scopes: ALL (channels, assets, automations, journeys, audiences, contacts, DEs, etc.)
  - Refresh token lifetime: 60 days
- [x] Step 2: Add MCP to Claude Code
  - `claude mcp add mce-mcp --transport http "https://mai-mce-mcp-cdp1.sfdc-yfeipo.svc.sfdcfc.net/t/mcmn8m8yvnsgn6fnl3jft2xmc6s4/c/6c4pbqvi8tpc3xt3niv4ybzi/api/mcp"`
- [x] Step 3: Authenticate (browser OAuth via `/mcp`)
- [x] Step 4: Verify — returned 3 data extensions, 90+ tools loaded

**Issues solved:**
- "Tenant ID" is the MC subdomain (`mcmn8m8yvnsgn6fnl3jft2xmc6s4`), NOT the numeric MID (`523019897`). Using the MID causes `ERR_NAME_NOT_RESOLVED` on `{MID}.auth.marketingcloudapis.com`.
- After updating the MCP URL, must restart Claude Code for new connection to take effect.
- MID can be retrieved programmatically via `/platform/v1/tokenContext` endpoint (returns `enterprise.id`).

---

## Decisions Log

| Decision | Reasoning |
|---|---|
| Skip Data 360 MCP | Read-only SQL, redundant with existing tools, OAuth setup too painful |
| Skip other hosted SObject MCPs | Redundant with `salesforce-dx` + `mcp-adaptor` already installed |
| Keep MCE MCP | High value — directly builds demo content (journeys, emails, DEs) |
| Hosted MCPs can't be automated | All require browser OAuth — limits programmatic app vision for now |

---

## Notes

### 2026-07-04 — MCE MCP Complete
- Installed Package created in MC UI (Public App, all scopes)
- Key learning: "Tenant ID" in the MCP URL = MC subdomain, not numeric MID
- First attempt failed with `ERR_NAME_NOT_RESOLVED` because we used the numeric MID (523019897)
- Fixed by using subdomain (`mcmn8m8yvnsgn6fnl3jft2xmc6s4`) — same value as in our existing REST API config
- OAuth succeeded, 90+ tools now available (DEs, Journeys, Emails, Automations, SMS, Push, Contacts)
- Token refreshes for 60 days — should not need re-auth until September 2026

### 2026-07-03 Session (continued)
- Data 360 killed after OAuth failure + low value assessment
- Removed `data-360` from `.mcp.json`
- MCE MCP is next — requires Marketing Cloud access (not Salesforce Setup)
- MCE MCP uses Installed Package auth (different from ECA) — may be smoother
- Need to confirm: do we have MC Engagement access on this SDO?

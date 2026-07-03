# Workstream: MCP Server Installation

| Field | Value |
|---|---|
| Guide | `setup-guides/mcp-setup/README.md` |
| Current Step | MCE MCP — Step 1 (Create Installed Package in Marketing Cloud) |
| Status | In Progress |
| Last Updated | 2026-07-03 |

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

### 3. MCE MCP (Hosted) — IN PROGRESS ← CURRENT

**Value:** High — direct programmatic access to Data Extensions, Journeys, Emails, Automations, Contacts, SMS. This is core to demo-building automation.

**Setup steps:**
- [ ] **Step 1: Create Installed Package in MCE** ← START HERE
  - Log into Marketing Cloud Engagement
  - Setup → Apps → Installed Packages → New
  - Name: `Claude Code MCP`
  - Add Component → API Integration → Public App
  - Set temporary Redirect URI: `https://placeholder.com` → Save
  - Copy **Client ID** and note **Tenant ID** (MID/Business Unit ID)
  - Update Redirect URI to: `https://mai-mce-mcp-cdp1.sfdc-yfeipo.svc.sfdcfc.net/t/{TENANT_ID}/c/{CLIENT_ID}/api/mcp/oauth/callback`
  - Set scopes: Data Extensions, Journeys, Automations, Email, Contacts, SMS — all Read & Write
  - Save
- [ ] Step 2: Add MCP to Claude Code
  - Run from project dir: `claude mcp add mce-mcp --transport http "https://mai-mce-mcp-cdp1.sfdc-yfeipo.svc.sfdcfc.net/t/{TENANT_ID}/c/{CLIENT_ID}/api/mcp"`
- [ ] Step 3: Authenticate (browser OAuth via `/mcp`)
- [ ] Step 4: Verify (e.g. "List all data extensions")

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

### 2026-07-03 Session (continued)
- Data 360 killed after OAuth failure + low value assessment
- Removed `data-360` from `.mcp.json`
- MCE MCP is next — requires Marketing Cloud access (not Salesforce Setup)
- MCE MCP uses Installed Package auth (different from ECA) — may be smoother
- Need to confirm: do we have MC Engagement access on this SDO?

# Workstream: MCP Server Installation

| Field | Value |
|---|---|
| Guide | `setup-guides/mcp-setup/README.md` |
| Current Step | Data 360 MCP — Step 2 (Create External Client App) |
| Status | In Progress |
| Last Updated | 2026-07-03 |

---

## Context

Installing MCP servers to give Claude Code direct access to Salesforce platforms. Three MCPs planned: Salesforce DX (local), Data 360 (hosted), MCE MCP (hosted).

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

### 2. Data 360 MCP (Hosted) — IN PROGRESS

- [x] Step 1: Activate MCP servers in Setup (activated ALL 7 servers)
  - URL: `https://storm-87f555d72a0e6b.my.salesforce-setup.com/lightning/setup/McpServer/home`
  - Activated: `data-cloud-queries`, `sobject-all`, `sobject-reads`, `sobject-mutations`, `sobject-deletes`, `metadata-experts`, `salesforce-api-context`
- [ ] **Step 2: Create External Client App (ECA)** ← START HERE
  - Setup → App Manager → New Connected App → External Client App
  - App Name: `Claude Code Data 360`
  - Callback URL: `http://localhost:8082/callback`
  - OAuth Scopes: `mcp_api`, `refresh_token`
  - PKCE: ✅ Required
  - Require Secret for Web Server Flow: ❌
  - Require Secret for Refresh Token Flow: ❌
  - Save → copy Consumer Key
- [ ] Step 3: Add MCP to Claude Code via `claude mcp add`
- [ ] Step 4: Authenticate (browser OAuth)
- [ ] Step 5: Verify with SQL query

**Plan:** One ECA may cover multiple hosted MCPs (`data-cloud-queries`, `metadata-experts`, `salesforce-api-context`). Test with data-cloud-queries first, then add others.

### 3. MCE MCP (Hosted) — NOT STARTED

- [ ] Create Installed Package in MCE
- [ ] Add MCP to Claude Code
- [ ] Authenticate
- [ ] Verify

---

## Servers Activated (Reference)

All activated at: Setup → API Catalog → MCP Servers

| Server | Tools | Purpose | Install? |
|---|---|---|---|
| `data-cloud-queries` | 2 | SQL against unified DC profiles | ✅ Yes — primary Data 360 |
| `metadata-experts` | 1 | Rich schema context for AI | ✅ Yes — helps AI understand org |
| `salesforce-api-context` | 6 | API capability discovery | ✅ Yes — helps AI know what's possible |
| `sobject-all` | 11 | Full CRUD + SOQL + SOSL | ⚠️ Maybe — redundant with DX MCP |
| `sobject-reads` | 6 | Read-only queries | ⚠️ Maybe — redundant |
| `sobject-mutations` | 9 | Create + update | ⚠️ Maybe — redundant |
| `sobject-deletes` | 8 | Delete only | ⚠️ Maybe — redundant |

---

## Notes

### 2026-07-03 Session
- Salesforce DX MCP fully installed and working in CLI
- Confirmed it only works in Claude Code CLI (not hosted/cloud sessions)
- All 7 hosted MCP servers activated in Setup
- `metadata-experts` and `salesforce-api-context` identified as valuable for AI-assisted demo building
- Next session: Create ECA and connect hosted MCPs

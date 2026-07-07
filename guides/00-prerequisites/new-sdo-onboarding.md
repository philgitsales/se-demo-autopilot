# New SDO Onboarding — Repoint the Environment to a Fresh Org

> **Purpose**: Everything you must change (and everything you can leave alone) when standing up a **new SDO** to replace or run alongside the current org.
> **Placeholders**: `<current-alias>` = the org you're switching *from* (its real value is in `CLAUDE.md`'s Environment table and `org-state/<alias>.md`); `new_sdo` = the fresh org you're switching *to* (example alias — pick your own).
> **Time**: ~15–20 minutes (most of it is one browser login + one MC OAuth)
> **Manual Steps**: 2 (SF org browser login; MC OAuth — only if the new SDO has its own MC tenant)

---

## Overview

Standing up a new SDO is **not** a "rebuild all the MCPs" job. Only the MCPs and config that are **bound to a specific org or MC tenant** need attention. Everything bound to *you* (Slack, Gmail, Google, GitHub) or to internal/global services (codesearch, columbo, search, browser, aisuite) carries over untouched.

This guide is the single checklist for the switch. It does **not** cover building demo content in the new org — see the platform guides (`data-cloud.md`, `identity-resolution.md`, etc.) for that.

---

## The MCPs split into two groups

### Group A — Identity-bound / global (NO change needed)

These 9 keep working against any SDO. Do nothing.

| MCP | Bound to | Why it's fine |
|-----|----------|---------------|
| `slack` | Your Slack account | Auth to you, not the org |
| `gmail` | Your Google account | Auth to you |
| `google` | Your Google account | Auth to you |
| `github` | Your GitHub identity | Auth to you |
| `codesearch` | Internal SFDC code hosts | Org-agnostic |
| `columbo` | Internal gack/error services | Org-agnostic |
| `search` | Public web | Org-agnostic |
| `browser` | A browser instance | You just log into the new org's UI; the MCP itself has no org binding |
| `aisuite` | Python sandbox | No org binding |

### Group B — Org / tenant-bound (NEEDS attention)

| MCP | How it targets the org | Action for a new SDO |
|-----|------------------------|----------------------|
| `salesforce-dx` | `.mcp.json` → `--orgs <current-alias>` (hardcoded alias) | **Always change** — authenticate the new org, then edit the alias |
| `mce-mcp` | `~/.claude.json` (project key) → HTTP URL pinned to a specific MC tenant | **Only if the new SDO has its own MC tenant** — new URL + re-auth |
| `mcp-adaptor` | devbar binary; **no org pinned in its config** | **Verify only** — it resolves through devbar/CLI auth; test one query after the switch |

Everything else in the repo that touches the org lives in **`config/.env`** (Level 2 CLI/REST fallbacks) and in **`CLAUDE.md`** (the Environment table). Both need updating — see Steps 4 and 5.

---

## Prerequisites

- Admin access to the new SDO org
- The new org's My Domain / instance URL (or use `https://login.salesforce.com`)
- Decision made: **does the new SDO come with its own Marketing Cloud tenant, or does it reuse the existing MC BU?** (The current org's MC BU — name, MID, subdomain — is in `org-state/<alias>.md`.) This determines whether Step 3 applies.
- Salesforce CLI already installed (see [salesforce-cli-setup.md](salesforce-cli-setup.md) if not)

---

## Step 1: Authenticate the new org (SF CLI)

Pick an alias for the new org — this guide uses `new_sdo` as a placeholder. Use something descriptive.

```bash
sf org login web --alias new_sdo --instance-url https://login.salesforce.com
```

Log in as the new org's admin in the browser, authorize the "Salesforce CLI" connected app, and confirm the terminal shows `Successfully authorized ... with org ID 00D...`.

Verify:

```bash
sf org list        # new_sdo should show "Connected"
sf org display -o new_sdo    # capture Org ID, Instance URL, Username — you need these in Step 5
```

> Keep the `<current-alias>` org authenticated if you want to compare orgs (the same way an earlier reference org can stay connected). Nothing forces you to log out of the old one.

---

## Step 2: Repoint the `salesforce-dx` MCP

The alias is hardcoded in the project's `.mcp.json`. Edit it:

```json
{
  "mcpServers": {
    "salesforce-dx": {
      "command": "/opt/homebrew/bin/npx",
      "args": ["-y", "@salesforce/mcp", "--orgs", "new_sdo", "--dynamic-tools"]
    }
  }
}
```

Change **only** the `--orgs` value (`<current-alias>` → `new_sdo`). Leave the full `npx` path and `--dynamic-tools` flag exactly as-is — both are required (see [mcp-setup/README.md](mcp-setup/README.md#1-salesforce-dx-mcp-local--installed--working) for why).

**Then restart Claude Code** — MCP connections are established at startup, so the new alias won't take effect until you relaunch. After restart, run `/mcp` and confirm `salesforce-dx · ✔ connected`.

> **Alternative (no file edit):** set the new org as your CLI default (`sf config set target-org new_sdo`) and use `--orgs DEFAULT_TARGET_ORG` in `.mcp.json`. Then future SDO switches only require changing the CLI default, not the file. Consider this if you switch orgs often.

---

## Step 3: Repoint the `mce-mcp` MCP — ONLY if the new SDO has its own MC tenant

**Skip this entire step if the new SDO reuses the current org's MC Business Unit** (its MID + subdomain are recorded in `org-state/<alias>.md`). The existing `mce-mcp` connection keeps working; nothing to do.

If the new SDO has a **different** MC tenant, you must point `mce-mcp` at it. This is the full hosted-MCP setup — follow [mcp-setup/README.md § 2](mcp-setup/README.md#2-marketing-cloud-engagement-mcp-hosted--installed--working) in detail. The short version:

1. **Create an Installed Package** in the new MC BU (Setup → Platform Tools → Apps → Installed Packages → New → Add Component → API Integration → Public App). Check **all** scopes, set refresh token lifetime to 60 days. Note the **Client Id** and the **Authentication Base URI** — the subdomain of that URI is your **Tenant ID** (NOT the numeric MID).
2. **Set the Redirect URI** on the API Integration to:
   ```
   https://mai-mce-mcp-cdp1.sfdc-yfeipo.svc.sfdcfc.net/t/{TENANT_SUBDOMAIN}/c/{CLIENT_ID}/api/mcp/oauth/callback
   ```
   (EU orgs: swap `sfdc-yfeipo` → `sfdc-yzvdd4`.)
3. **Update the MCP** — remove the old one and add the new URL:
   ```bash
   claude mcp remove mce-mcp
   claude mcp add mce-mcp --transport http "https://mai-mce-mcp-cdp1.sfdc-yfeipo.svc.sfdcfc.net/t/{TENANT_SUBDOMAIN}/c/{CLIENT_ID}/api/mcp"
   ```
4. **Restart Claude Code**, run `/mcp` → `mce-mcp` → **Authenticate**, log in with the new MC credentials, click **Allow**.
5. Verify: ask Claude to "search for data extensions containing contact" — a result means it's live.

> ⚠️ The #1 failure here is using the numeric MID instead of the subdomain as the Tenant ID → `ERR_NAME_NOT_RESOLVED`. Use the subdomain from the Authentication Base URI.

---

## Step 4: Update `config/.env`

These credentials power the **Level 2 (CLI/REST) fallback** methods. They are **not** auto-derived from the CLI auth — update them by hand. (`config/.env` is gitignored; never commit it.)

**Salesforce block** — always update for a new org:

```
SF_LOGIN_URL=<new org login/My Domain URL>
SF_CLIENT_ID=<new org connected-app consumer key, if using API creds>
SF_CLIENT_SECRET=<new org connected-app secret>
SF_USERNAME=<new org username>
SF_PASSWORD=<new org password (+ security token if required)>
```

**Marketing Cloud block** — update **only** if Step 3 applied (new MC tenant):

```
MC_SUBDOMAIN=<new tenant subdomain>
MC_CLIENT_ID=<new MC package client id>
MC_CLIENT_SECRET=<new MC package client secret>
MC_AUTH_URL=<https://{new subdomain}.auth.marketingcloudapis.com/>
MC_REST_URL=<https://{new subdomain}.rest.marketingcloudapis.com/>
```

---

## Step 5: Update `CLAUDE.md` — the Environment table

`CLAUDE.md` is loaded into context every session and its Environment table is treated as ground truth. Stale values here cause the agent to target the wrong org. Update at minimum:

| Field | New value |
|-------|-----------|
| Org Alias | `new_sdo` |
| Org ID | from `sf org display -o new_sdo` |
| Instance URL | from `sf org display -o new_sdo` |
| Username | from `sf org display -o new_sdo` |
| Data Space | re-resolve in the new org (default is usually `default`) |
| MC Business Unit | new MID (if Step 3) or unchanged |
| Identity Resolution | reset — the new org has no ruleset yet |
| Data Cloud Status | reset to reflect the fresh org |

Move the old `<current-alias>` line to "Previous Org (ref)" if you're keeping it connected for comparison, then archive its `org-state/<alias>.md` to `archive/<alias>/org-state.EXPIRED.md` (see `archive/README.md`).

---

## Step 6: Verify `mcp-adaptor` (no config change, just confirm)

`mcp-adaptor` has **no org pinned** in `~/.devbar/config.yaml` — it resolves the org through devbar/CLI auth, so it typically follows your CLI default. After Steps 1–2, run one query to confirm it hits the new org:

```
Use mcp-adaptor to query: SELECT Id, Name FROM Organization LIMIT 1
```

Check the returned Org ID matches the new SDO. If it still points at the old org, set the new org as CLI default (`sf config set target-org new_sdo`) and re-test. If it still won't switch → this is a real unknown; stop and follow the escalation protocol (research → ask human).

---

## Verification Checklist

- [ ] `sf org list` shows `new_sdo` as Connected
- [ ] `.mcp.json` `--orgs` = `new_sdo`; `/mcp` shows `salesforce-dx · ✔ connected` after restart
- [ ] `mcp-adaptor` query returns the **new** Org ID
- [ ] (If new MC) `mce-mcp` shows 90+ tools after re-auth
- [ ] `config/.env` SF block updated (and MC block if applicable)
- [ ] `CLAUDE.md` Environment table reflects the new org
- [ ] Group A MCPs (Slack, Gmail, etc.) still work — they should, untouched

---

## What Carries Over vs. What Changes — One-Screen Summary

| Item | Carries over? | Action |
|------|:---:|--------|
| `slack` / `gmail` / `google` / `github` | ✅ | None |
| `codesearch` / `columbo` / `search` | ✅ | None |
| `browser` / `aisuite` | ✅ | None (just log into new org's UI in the browser) |
| `salesforce-dx` MCP | ❌ | New `sf` login + edit `.mcp.json` alias + restart |
| `mcp-adaptor` | ⚠️ | Verify only (follows CLI auth); may need CLI default set |
| `mce-mcp` MCP | ⚠️ | Only if new MC tenant → new URL + OAuth |
| `config/.env` SF creds | ❌ | Update by hand |
| `config/.env` MC creds | ⚠️ | Only if new MC tenant |
| `CLAUDE.md` Environment table | ❌ | Update by hand |

---

## Troubleshooting

| Problem | Cause | Fix |
|---------|-------|-----|
| `salesforce-dx` still hits old org after restart | `.mcp.json` alias not changed, or Claude Code not restarted | Confirm `--orgs new_sdo` in `.mcp.json`; fully quit and relaunch |
| `salesforce-dx · ✘ failed` | New alias doesn't match any authenticated org | `sf org list` — confirm `new_sdo` exists and is Connected |
| `mcp-adaptor` returns old Org ID | Following old CLI default | `sf config set target-org new_sdo`, re-query |
| `mce-mcp` shows only `authenticate` tool | OAuth not completed for new tenant, or not restarted | Restart Claude Code, run `/mcp` → Authenticate |
| `ERR_NAME_NOT_RESOLVED` on MC OAuth | Used numeric MID instead of subdomain as Tenant ID | Use the subdomain from Authentication Base URI |
| CLI commands fail with auth error | `config/.env` still has old creds | Update the SF block in `config/.env` |
| Agent targets wrong org mid-task | `CLAUDE.md` Environment table still shows old org | Update the table (Step 5) |

---

## The one source of truth for "which org am I on"

`mcp-adaptor` and the CLI follow your `sf` default target-org — they are **not** pinned to an alias in their own config. So the authoritative record of the current org is **`CLAUDE.md`'s Environment table** (human/agent-readable) plus **`config/.env`** (machine-readable creds) plus **`org-state/<alias>.md`** (the run log). Keep those three in sync on every switch; don't rely on a hardcoded alias buried in a troubleshooting table anywhere in the repo.

---

## Making Future Switches Cheaper (optional)

The most annoying part of this checklist is the hardcoded alias in `.mcp.json`. To make future SDO switches a one-liner:

1. Use `--orgs DEFAULT_TARGET_ORG` in `.mcp.json` (set once).
2. Switch orgs with `sf config set target-org <alias>` + a Claude Code restart.

Trade-off: you lose the explicit "which org am I on" signal in `.mcp.json`, so keep the `CLAUDE.md` Environment table accurate as the source of truth.

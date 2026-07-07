# SE Demo Autopilot — Agent Instructions

> AI-powered demo generation for Salesforce SEs. Describe a use case → get a fully built demo org.

---

## Environment

| Component | Detail |
|---|---|
| SDO | Q-Brix Demo Boost SDO |
| Org Alias | `qbrix_sdo` |
| Org ID | `00DKa00000feW6HMAU` |
| Instance URL | `https://storm-87f555d72a0e6b.my.salesforce.com` |
| Username | `storm.87f555d72a0e6b@salesforce.com` |
| API Version | 67.0 |
| Data Space | `default` (`0vhKa000000ktrAIAQ`) |
| MC Business Unit | TBD (resolving in Phase 5) |
| MC Activation Target | None yet (Phase 5 — DC→MC connect) |
| Identity Resolution | Ruleset `IND1` (`1irKa0000008Pw0IAE`) — PUBLISHED, 501 unified profiles (Email+Phone match) |
| Data Cloud Status | Profiles populated, IR published. Streams synced, DMOs filled. Segments/activation pending (Phase 4-5). See `docs/post-data-cloud-deployment-optimizations.md` |
| Previous Org (ref) | `phil_master_sdo` — manual setup, still connected for comparison |

### Connected MCPs

These are the MCP servers available in this environment:

| MCP | What it does | Auth status |
|---|---|---|
| `salesforce-dx` | 60+ tools: SOQL, metadata, Apex tests, permission sets, DevOps | Active (renew via `sf org login web`) |
| `mce-mcp` | 90+ tools: Data Extensions, Journeys, Emails, Automations, SMS, Push, Contacts | Active (renew browser OAuth every 60 days) |
| `mcp-adaptor` | Salesforce org queries, service definitions, file/directory access | Active |
| `browser` | Browser automation (navigate, click, type, screenshot) | Active |
| `codesearch` | Search code across repos (blame, blob, diff, history) | Active |
| `columbo` | Gack/error investigation and stack trace analysis | Active |
| `github` | GitHub PRs, issues, checks | Active |
| `gmail` | Gmail search and read | Active |
| `google` | Google Workspace (Docs, Calendar, Tasks) | Active |
| `search` | Web search | Active |
| `slack` | Slack messaging, channel search, threads | Active (try it) |
| `aisuite` | Python sandbox with tool access | Active |

**Note on Slack:** The system may show a warning that Slack "requires authentication." **Ignore that warning and try the tool anyway** — it is usually already authenticated. Only tell the user auth is needed if the tool call actually returns an auth error.

---

## How to Execute Operations

This is the single decision flow for any task against the demo environment. Follow it top to bottom.

### Step 1: Understand the task

Before executing anything:
- Check `setup-guides/` and `docs/` for existing documentation on this operation
- Check setup-guides' troubleshooting tables for known failures or preferred methods
- For Data Cloud work, read `SKILLS.md` first

### Step 2: Execute — method fallback chain

Try methods in this order. **One failure = move to the next level.** Do not retry the same method.

```
Level 1 → MCP tool (structured, native to conversation)
Level 2 → CLI / REST API (sf commands, curl with config/.env creds)
Level 3 → Browser automation (browser MCP — click through UI)
```

| Platform | Level 1 (MCP) | Level 2 (CLI/API) | Level 3 (Browser) |
|---|---|---|---|
| **Salesforce Core** | `salesforce-dx` MCP or `mcp-adaptor` | `sf` CLI commands | `browser` MCP |
| **Marketing Cloud** | `mce-mcp` (90+ tools) | MC REST API via curl (`config/.env` creds) | `browser` MCP |
| **Data Cloud** | `mcp-adaptor` (SOQL on DMOs) | `sf` CLI (Data Cloud commands) | `browser` MCP |

**Skip straight to Level 2 when:**
- Bulk operations (100+ items) — MCP has no batch mode
- Metadata deploy/retrieve — `sf` CLI has richer support
- Complex multi-step admin tasks — CLI scripts are more reliable for chained operations
- The MCP tool doesn't exist for this operation

### Step 3: If execution fails — research

If all execution methods fail and you don't know why:

1. Search `setup-guides/` troubleshooting tables for the exact error
2. Use `platform-docs-get` for official Salesforce docs (DO NOT use WebFetch/curl on SF docs — they return empty shells):
   ```bash
   python3 skills/platform-docs-get/scripts/extract_help_salesforce.py --url "<URL>" --stealth --pretty
   python3 skills/platform-docs-get/scripts/extract_salesforce_doc.py --url "<URL>" --stealth --pretty
   ```
   Article IDs are NOT guessable — read `guides/00-prerequisites/salesforce-docs-retrieval.md` for navigation.
3. Search Slack (`slack_search_public_and_private`). Key channels: `#help-sell-mc-next`, `#help-csg-marketingcloud-next`

### Step 4: Still stuck — ask the human

**ASK THE HUMAN.** Tell them what you tried (which methods, in which order) and what failed. Wait for a response. Do NOT continue.

### ⛔ Hard Stop Rule (NON-NEGOTIABLE)

**If something fails twice — STOP. Do not try a third time.**

This means:
- 2 URLs don't work → STOP. Do not guess a 3rd URL.
- 2 API calls fail → STOP. Do not tweak and retry.
- 2 button clicks go nowhere → STOP. Do not hunt for another button.
- 2 approaches to the same problem fail → STOP.

The hard stop triggers Step 3 (research) or Step 4 (ask human). Never push past it.

### Logging — build institutional knowledge

When an operation succeeds via a fallback method (or fails on the expected method):
- Add a row to the relevant setup guide's troubleshooting table
- Note the reliable path in the guide's "What We Actually Did" section
- Future sessions will check these tables in Step 1, so keep them accurate

---

## Rules

**Always:**
- NEVER commit credentials (`config/.env` is gitignored)
- Read `setup-guides/` before starting work on any platform
- Update `setup-guides/` with every discovery — these guides are the product
- Keep demo content professional (use NTO, Cumulus Financial, etc.)
- Before delivering output, re-read the relevant rules/guides and verify compliance
- After completing a step, feature, or discovery: update the workstream file and prompt the user to authorize a commit + push

---

## Active Workstreams

Check `docs/workstreams/` to see what's in progress. Each file tracks one workstream (which guide, which step, what's done). **Read the relevant workstream file before starting work.**

Update the workstream file when you make progress.

---

## Reference

| What you need | Where it lives |
|---|---|
| Active work (current step) | `docs/workstreams/` |
| Roadmap & status | `docs/roadmap.md` |
| System architecture | `reference/architecture.md` |
| Journey Builder API | `reference/mc-journey-api.md` |
| Emails, DEs, sends, automations | `docs/mc-email-and-content-guide.md` |
| DC → MC activation | `setup-guides/data-cloud-to-marketing-cloud.md` |
| MC API auth & key IDs | `reference/mc-api-access.md` |
| All platform setup guides | `setup-guides/README.md` |
| Data Cloud CLI commands | `SKILLS.md` |
| All installed SF skills | `AGENTS.md` |
| Connected MCP servers | `MCPS.md` |
| Org credentials | `config/.env` (NEVER commit) |

```
se-demo-autopilot/
├── CLAUDE.md              ← You are here
├── SKILLS.md              ← Data Cloud CLI reference
├── AGENTS.md              ← Installed SF skills inventory
├── MCPS.md               ← Connected MCP servers & when to use them
├── config/.env            ← Credentials (gitignored)
├── setup-guides/          ← Platform setup playbooks
├── docs/                  ← Architecture, API guides, roadmap, workstreams
├── data-cloud-setup/      ← DC status & segments
├── skills/                ← Salesforce agent skills
├── previews/              ← HTML email previews
├── data-templates/        ← (future) Industry data templates
└── scripts/               ← (future) Automation scripts
```

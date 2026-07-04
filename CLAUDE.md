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
| Data Space | TBD (audit in progress) |
| MC Business Unit | TBD (audit in progress) |
| MC Activation Target | TBD (audit in progress) |
| Identity Resolution | TBD (audit in progress) |
| Data Cloud Status | TBD (audit in progress) |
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

## Tool Routing — How to Execute Operations

When performing any operation against the demo environment, follow this decision tree **in order**. Do not skip levels.

### Decision Tree

```
1. Is there an MCP tool for this operation?
   → YES: Use the MCP tool.
   → FAILED: Go to 2.

2. Is there a CLI command (sf, curl, REST API) for this?
   → YES: Use CLI/curl.
   → FAILED: Go to 3.

3. Is there a browser automation path (mcp browser)?
   → YES: Use browser MCP to click through the UI.
   → FAILED: Go to 4.

4. STOP — tell the human what you tried, ask them to do it manually.
```

**Key principles:**
- **MCP first** — tools return structured data, less error-prone, native to the conversation
- **One failure = switch methods** — if the MCP tool fails, immediately try CLI. Do NOT retry the same MCP call (aligns with hard stop rule).
- **Log what worked** — when a method succeeds (especially after a fallback), note it in the relevant setup guide's troubleshooting table so future sessions know the reliable path.
- **Never use both simultaneously** — pick one method per operation. Don't create the same resource via MCP and CLI.

### Available Methods by Platform

| Platform | Level 1 (MCP) | Level 2 (CLI/API) | Level 3 (Browser) |
|---|---|---|---|
| **Salesforce Core** | `salesforce-dx` MCP or `mcp-adaptor` | `sf` CLI commands | `browser` MCP |
| **Marketing Cloud** | `mce-mcp` (90+ tools) | MC REST API via curl (`config/.env` creds) | `browser` MCP |
| **Data Cloud** | `mcp-adaptor` (SOQL on DMOs) | `sf` CLI (Data Cloud commands) | `browser` MCP |

### When to Skip MCP and Go Straight to CLI

- **Bulk operations (100+ items)** — MCP has no batch mode; use REST API
- **Metadata deploy/retrieve** — `sf` CLI has richer support than the MCP
- **Complex multi-step admin tasks** — CLI scripts are more reliable for chained operations
- **The MCP tool doesn't exist for this operation** — not everything is covered; check available tools first

### Logging Successes and Failures

When an operation succeeds via a fallback method (or fails on the expected method), update the relevant setup guide:
- Add a row to the troubleshooting table if a method failed unexpectedly
- Note in the guide's "What We Actually Did" section if the reliable path differs from what you'd expect

This builds institutional knowledge so future sessions don't repeat failed approaches.

---

## Rules

### ⛔ Hard Stop Rule (NON-NEGOTIABLE)

**If something fails twice — STOP. Do not try a third time.**

This means:
- 2 URLs don't work → STOP. Do not guess a 3rd URL.
- 2 API calls fail → STOP. Do not tweak and retry.
- 2 button clicks go nowhere → STOP. Do not hunt for another button.
- 2 approaches to the same problem fail → STOP.

After stopping, follow the escalation below **in order**. Do not skip steps.

### Escalation (follow in order when stuck)

1. Check `setup-guides/` and `docs/` for existing project documentation
2. Use `platform-docs-get` for official Salesforce docs (DO NOT use WebFetch/curl on SF docs — they return empty shells):
   ```bash
   python3 skills/platform-docs-get/scripts/extract_help_salesforce.py --url "<URL>" --stealth --pretty
   python3 skills/platform-docs-get/scripts/extract_salesforce_doc.py --url "<URL>" --stealth --pretty
   ```
   Article IDs are NOT guessable — read `setup-guides/salesforce-docs-retrieval.md` for navigation.
3. If docs don't answer it — search Slack (`slack_search_public_and_private`). Key channels: `#help-sell-mc-next`, `#help-csg-marketingcloud-next`
4. If both fail — **ASK THE HUMAN**. Tell them what you tried and what failed. Wait for a response. Do NOT continue.

**Always:**
- NEVER commit credentials (`config/.env` is gitignored)
- Read `setup-guides/` before starting work on any platform
- Update `setup-guides/` with every discovery — these guides are the product
- When something fails, check setup-guides' troubleshooting tables first
- Keep demo content professional (use NTO, Cumulus Financial, etc.)
- For Data Cloud work, read `SKILLS.md` first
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
| System architecture | `docs/architecture.md` |
| Journey Builder API | `docs/mc-journey-api-guide.md` |
| Emails, DEs, sends, automations | `docs/mc-email-and-content-guide.md` |
| DC → MC activation | `setup-guides/data-cloud-to-marketing-cloud.md` |
| MC API auth & key IDs | `setup-guides/marketing-cloud-api.md` |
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

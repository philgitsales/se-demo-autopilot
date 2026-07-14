# SE Demo Autopilot — Agent Instructions

> AI-powered demo generation for Salesforce SEs. Describe a use case → get a fully built demo org.

---

## Environment

**Current org: `phil_new_claude_org_v1`** (fresh SDO — building Data Cloud + Marketing Cloud stack via `guides/MASTER-SETUP.md`; reuses the existing MedVet MC BU).

> ⚠️ **Do NOT hardcode org IDs, instance hosts, usernames, ruleset IDs, or profile counts into
> guides or into this file.** The live per-org state — org ID, instance URL, username, API version,
> data space, IR rulesets, MC business unit, activation target, DMO counts, and every open issue —
> is **recorded** in **`org-state/qbrix_sdo.md`** (the single home for this org's recorded state,
> advisory). The **org itself is the source of truth**: re-derive any value with the relevant
> guide's VERIFY block before trusting it. Machine-readable creds are in `config/.env` (gitignored).

> **Which org do `sf` commands hit?** The CLI default is set to `phil_new_claude_org_v1`
> (`sf config get target-org`). Pass `-o phil_new_claude_org_v1` explicitly on any command where it
> matters — `qbrix_sdo` and `phil_master_sdo` are also authenticated (reference orgs) and an
> unscoped call could drift.

To point this project at a different org, follow **`guides/00-prerequisites/new-sdo-onboarding.md`**:
switch the CLI default (`sf config set target-org <alias>`), create `org-state/<alias>.md` from
`org-state/_TEMPLATE.md`, and update the one alias line above. (Org IDs / URLs / usernames go in the
new `org-state/<alias>.md`, **not** into this file.)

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
- Check `guides/**` for the org-agnostic procedure, and `reference/**` for schemas/gotchas/API access
- Check `org-state/<current-alias>.md` for what's already done in THIS org (re-verify — it's advisory, not authority)
- Check the guide's troubleshooting table for known failures or preferred methods
- For Data Cloud work, read `SKILLS.md` first; for setup order, read `guides/MASTER-SETUP.md`
- (`setup-guides/` still holds a few legacy playbooks not yet migrated — check there if a guide isn't in `guides/` yet)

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

1. Search the relevant `guides/**` troubleshooting tables (and `reference/ssot-schema-gotchas.md`) for the exact error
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
- Add a row to the relevant `guides/**` troubleshooting table (org-agnostic: the *what/why*, not this org's IDs)
- Record this org's concrete result (IDs, counts, status) in `org-state/<current-alias>.md`
- Keep durable gotchas in `reference/**` if they're reusable across orgs
- Future sessions check these in Step 1, so keep them accurate. Run `scripts/lint-guides.sh guides reference` to confirm no org-state leaked into a guide or a reference file (lint both — `reference/**` carries the same no-ID/no-count rules).

> **Not sure where a finding goes, or whether to start a new file?** Read
> **`docs/how-to-log-findings.md`** — it sorts every finding by shelf-life into the four zones and
> spells out the rare cases that justify a new document (default: append to an existing one). Audit
> results in particular are org-state — they go in `org-state/<alias>.md`, **never** a standalone
> audit doc.

---

## Rules

**Always:**
- NEVER commit credentials (`config/.env` is gitignored)
- NEVER hardcode org IDs, instance hosts, usernames, ruleset IDs, or profile counts into `guides/**` — those belong in `org-state/<alias>.md`. `reference/**` may cite example IDs only when **(a)** flagged "reference org — yours will differ" **AND (b)** paired with a discovery recipe for finding yours (see `reference/README.md`). A naked ID with no recipe is a defect — that is how "501 profiles" became inherited truth.
- Read the relevant `guides/**` (+ `org-state/<current-alias>.md`) before starting work on any platform
- Update `guides/**` with every reusable discovery, and `org-state/<alias>.md` with this org's concrete results — the guides are the product
- Keep demo content professional (use NTO, Cumulus Financial, etc.)
- Before delivering output, re-read the relevant rules/guides and verify compliance
- After completing a step, feature, or discovery: update the workstream file and prompt the user to authorize a commit + push

---

## Active Workstreams

> **▶ CURRENT FOCUS (as of 2026-07-11): fresh-SDO launch — IN PROGRESS on `phil_new_claude_org_v1`.**
> Phase 0 (onboarding) is **done**; Data Cloud **ingestion is provisioned** (tenant + 75 streams live).
> **Next action: install MCE+ and get its data streams in**, then enable the **MCA app**, then do a
> **single unified modeling pass** (one IDR + one Data Graph across DC + MCA + MCE+ — never parallel
> objects). Full tracker, the verified baseline, and the 2026-07-11 sequencing decision:
> **`docs/workstreams/fresh-sdo-launch.md`** (read its Notes before acting). We are **NOT** continuing
> `qbrix_sdo` build work — that org's remaining items are its own state, not the current path.
> (Ignore `docs/roadmap.md`'s "connect a CRM SDO / build skills" framing — it predates the Q-Brix
> approach and is stale.)

Check **`docs/workstreams/README.md`** for the full index of what's active vs. paused. Each file
tracks one workstream (which guide, which step, what's done). **Read the relevant workstream file
before starting work**, and update it as you make progress.

---

## Reference

| What you need | Where it lives |
|---|---|
| Live per-org state (IDs, counts, open issues) | `org-state/<alias>.md` |
| Cross-product setup order | `guides/MASTER-SETUP.md` |
| Data Cloud setup | `guides/data-cloud/` |
| Data model (which DMOs, fed by which sources) | `guides/data-cloud/data-model.md` |
| Marketing Cloud Advanced / Engagement+ | `guides/marketing-cloud/` |
| DC → MC activation | `guides/data-cloud/data-cloud-to-marketing-cloud.md` |
| Reusable schemas / gotchas / API access | `reference/` (see `reference/README.md`) |
| Journey Builder API | `reference/mc-journey-api.md` |
| Emails, DEs, sends, automations | `reference/mc-email-and-content-api.md` |
| MC API auth & key IDs | `reference/mc-api-access.md` |
| System architecture | `reference/architecture.md` |
| Active work (current step) | `docs/workstreams/` |
| Where to log a finding / when to create a doc | `docs/how-to-log-findings.md` |
| Roadmap & status | `docs/roadmap.md` |
| Data Cloud CLI commands | `SKILLS.md` |
| All installed SF skills | `AGENTS.md` |
| Connected MCP servers | `MCPS.md` |
| Org credentials | `config/.env` (NEVER commit) |

> **Durability zones** (see `guides/README.md`): **`guides/**`** = org-agnostic procedure (no org
> IDs/counts). **`reference/**`** = reusable schemas/API (example IDs allowed only when flagged as
> reference **and** paired with a discovery recipe). **`org-state/<alias>.md`** = the ONLY home for
> live IDs/counts/status. **`archive/<alias>/`** = frozen expired-org history — never a source of
> current truth. In-flight work is tracked in **`docs/workstreams/`**. `setup-guides/` is legacy and
> being drained into the zones above.

```
se-demo-autopilot/
├── CLAUDE.md              ← You are here
├── SKILLS.md              ← Data Cloud CLI reference
├── AGENTS.md              ← Installed SF skills inventory
├── MCPS.md               ← Connected MCP servers & when to use them
├── config/.env            ← Credentials (gitignored)
├── guides/                ← Org-agnostic setup procedure (00-prerequisites/, data-cloud/, marketing-cloud/, MASTER-SETUP.md, README.md)
├── reference/             ← Reusable schemas, gotchas, API access, architecture
├── org-state/             ← Live per-org state (one file per alias) — the only home for live IDs/counts
├── archive/               ← Frozen expired-org history (never current truth)
├── setup-guides/          ← Legacy playbooks (draining into guides/ + reference/)
├── docs/                  ← Roadmap, workstreams (docs/workstreams/), deployment notes
├── data-cloud-setup/      ← DC artifacts & definitions
├── skills/                ← Salesforce agent skills
├── previews/              ← HTML email previews
├── data-templates/        ← (future) Industry data templates
└── scripts/               ← Automation scripts (incl. lint-guides.sh)
```

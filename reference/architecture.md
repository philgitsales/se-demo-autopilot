# Architecture

## System Overview

This project is a **guide-driven agent**, not an autonomous orchestrator service. The agent (Claude
Code, in this repo) reads the org-agnostic procedure in `guides/**`, checks live state in
`org-state/<alias>.md`, and executes against the platforms through a **method fallback chain**
(MCP tool → CLI/REST → browser automation — see `CLAUDE.md` "How to Execute Operations"). What it
builds is a connected **Data Cloud → MCE+ → MCA** stack on a single SDO.

```
┌─────────────────────────────────────────────┐
│  SE intent (chat / use case description)     │
└───────────────────────┬─────────────────────┘
                        ▼
┌─────────────────────────────────────────────┐
│  Agent (Claude Code)                         │
│  driven by guides/** + org-state/<alias>.md  │
│  fallback chain: MCP → CLI/REST → browser    │
└───────────────────────┬─────────────────────┘
                        ▼
   the connected demo stack (one SDO):
┌──────────────┐   ┌──────────────┐   ┌──────────────────┐
│ Data Cloud   │──▶│ Identity Res │──▶│ Data Graph       │
│ - ingestion  │   │ - canonical  │   │ - canonical      │
│   streams    │   │   Individual │   │   Individual_360 │
│ - DMOs       │   │   + Account  │   │   (personalizn)  │
└──────┬───────┘   └──────────────┘   └────────┬─────────┘
       │                                        │
       ▼                                        ▼
┌──────────────┐   ┌──────────────────────────────────────┐
│ MCE+ (MCE     │   │ MCA (Marketing Cloud Advanced /      │
│ connector)   │   │ Unified Marketing App, on-core)      │
│ - MC data    │   │ - segments · campaigns · journeys    │
│   streams    │   │ - Basic Personalization ← Data Graph │
│ - Mktg Perf  │   │ - activation targets → MC DEs        │
└──────────────┘   └──────────────────────────────────────┘
```

> Build order and the reasoning behind it: `guides/MASTER-SETUP.md`. The identity layer is
> deliberately **one** canonical IR + **one** Data Graph shared across products — never parallel
> per-product objects.

## Authentication

### Salesforce SDO
- **Primary method**: `sf org login web --alias <alias>` (browser OAuth via the SF CLI). The DX MCP
  and `sf` commands reuse this CLI-stored session; renew by re-running the login when it expires.
- **Direct REST/curl** (when a script needs a raw token): a token from the CLI session, or a
  Connected App with `api` / `refresh_token` scopes.
- **Storage**: org creds / IDs in `config/.env` (gitignored) and `org-state/<alias>.md`.

### Marketing Cloud
- **Method**: Server-to-Server OAuth (Installed Package)
- **Setup**: Installed Package → API Integration → Server-to-Server
- **Scopes needed**: Email, Journeys, Contacts, Data Extensions, Content Builder
- **Storage**: Client ID + Secret + Subdomain in local env file

## API Endpoints Used

### Salesforce
| Purpose | API | Endpoint |
|---------|-----|----------|
| Auth | OAuth 2.0 | `/services/oauth2/token` |
| CRUD data | REST API | `/services/data/vXX.0/sobjects/` |
| Bulk data | Bulk API 2.0 | `/services/data/vXX.0/jobs/ingest` |
| Metadata | Metadata API | `/services/Soap/m/XX.0` |
| Tooling | Tooling API | `/services/data/vXX.0/tooling/` |

### Marketing Cloud
| Purpose | API | Endpoint |
|---------|-----|----------|
| Auth | OAuth 2.0 | `{subdomain}.auth.marketingcloudapis.com/v2/token` |
| Journeys | Journey Builder | `{subdomain}.rest.marketingcloudapis.com/interaction/v1/` |
| Email | Content Builder | `{subdomain}.rest.marketingcloudapis.com/asset/v1/` |
| Contacts | Contact Builder | `{subdomain}.rest.marketingcloudapis.com/contacts/v1/` |
| Data | Data Extensions | `{subdomain}.rest.marketingcloudapis.com/data/v1/` |

# Guides — Durable Procedure (org-agnostic)

> **ZONE 1 of 4.** These are the **how-to** guides. They work on *any* org.
> A file in here describes how to reach a state and how to **verify** you reached it —
> it never records that a specific org has reached it.

## The rule for this zone

A `guides/**` file **MUST NOT** contain:
- a bare concrete org alias (the real `*_sdo` names on the lint deny-list in `scripts/lint-guides.sh` — use `<org>` instead)
- an Org ID, instance host (`storm-*`), or any created-object record ID (`00D…`, `0vh…`, `1ir…`, `1WM…`, `9cg…`, `7M4…`, `3kh…`)
- a live profile / member / row **count** (e.g. "501 profiles")
- a `✅`/completion marker in a status header, or a "FULLY WORKING in `<org>`" banner
- an inline `-o <literal-alias>` (use `-o <org>` — see placeholder convention below)

All of the above are **org-state** and live in `org-state/<alias>.md`, never here.

Run `scripts/lint-guides.sh` before committing a change under `guides/`.

## Verify-instead-of-checkmark

Every step ends with a **read-only VERIFY block**: a command the agent runs to
*re-derive* current state against whatever org it is pointed at, plus the expected
**shape of success** (`status == PUBLISHED`, `count > 0`) — never a specific value.
The specific value goes into `org-state/<alias>.md`. This is what makes state
**re-derived, never inherited**. A checkmark in any doc is *never* proof — run the VERIFY.

## Placeholder convention

- In prose/tables use `<org>`, `<instance>`, `<rulesetId>`, `<MID>`, `<dataspaceName>`.
- Command-heavy guides may offer `export ORG=<your-alias>` once at the top, then use `-o "$ORG"`.
- Any example ID must sit under a "reference org — yours will differ" note **and** be paired
  with a "how to discover yours" recipe (the `reference/mc-api-access.md` pattern).

## Layout

```
guides/
├── 00-prerequisites/   CLI auth, MCP setup, fresh-SDO onboarding, SF docs retrieval
├── data-cloud/         Data Cloud pipeline: streams → DMO → IR → segments → CI → DC→MC activation
├── marketing-cloud/    mca-setup.md and mce-plus-setup.md (kept SEPARATE until the master merge)
└── MASTER-SETUP.md     the ONE ordered guide — a STUB until the fresh-SDO rerun proves the order
```

## Index of procedure guides (no status column — status lives in `org-state/`)

| Guide | Covers |
|---|---|
| `00-prerequisites/salesforce-cli-setup.md` | Authenticate the `sf` CLI to an org |
| `00-prerequisites/new-sdo-onboarding.md` | Re-point the project at a fresh org |
| `00-prerequisites/qbrix-verify-provisioning.md` | Prove a Q-Brix feature actually provisioned (type-existence test, not package/license/register) |
| `00-prerequisites/qbrix-programmatic-execution.md` | Run/re-run a brix or Demo Boost via `cci`/`qx` instead of the UI |
| `00-prerequisites/salesforce-docs-retrieval.md` | Fetch official SF docs reliably |
| `data-cloud/data-cloud.md` | Data Cloud spine (ingest → streams → DMO → IR → segments → CI) |
| `data-cloud/identity-resolution.md` | IR ruleset deep-dive (canonical IR home) |
| `data-cloud/calculated-insights.md` | Calculated Insights deep-dive |
| `data-cloud/data-cloud-to-marketing-cloud.md` | DC → MC activation path |
| `marketing-cloud/mca-setup.md` | Marketing Cloud Advanced setup |
| `marketing-cloud/mce-plus-setup.md` | Marketing Cloud Engagement+ setup |
| `MASTER-SETUP.md` | End-state ordered guide (stub) |

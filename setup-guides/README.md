# Setup Guides — Platform Configuration Playbooks

> ⚠️ **MIGRATION IN PROGRESS (durability reorg).** These guides are being split into durable, org-agnostic **`guides/**`** (procedure — no org IDs) + reusable **`reference/**`** (schemas, API access) zones. Per-org state now lives in **`org-state/<alias>.md`**. See `guides/README.md` for the zone model. Files already moved out of this folder are linked at their new homes below.

> **Purpose**: Step-by-step guides for connecting each platform to the SE Demo Autopilot system.
> Each guide is written so that someone with a fresh SDO org can follow it end-to-end.

---

## Already relocated (durability reorg)

| Guide | New home |
|-------|----------|
| Salesforce CLI setup | [`guides/00-prerequisites/salesforce-cli-setup.md`](../guides/00-prerequisites/salesforce-cli-setup.md) |
| New SDO onboarding | [`guides/00-prerequisites/new-sdo-onboarding.md`](../guides/00-prerequisites/new-sdo-onboarding.md) |
| Salesforce docs retrieval | [`guides/00-prerequisites/salesforce-docs-retrieval.md`](../guides/00-prerequisites/salesforce-docs-retrieval.md) |
| Marketing Cloud REST API | [`reference/mc-api-access.md`](../reference/mc-api-access.md) |
| Data Cloud (spine) | [`guides/data-cloud/data-cloud.md`](../guides/data-cloud/data-cloud.md) |
| Identity Resolution | [`guides/data-cloud/identity-resolution.md`](../guides/data-cloud/identity-resolution.md) |
| Calculated Insights | [`guides/data-cloud/calculated-insights.md`](../guides/data-cloud/calculated-insights.md) |
| Data Cloud → Marketing Cloud | [`guides/data-cloud/data-cloud-to-marketing-cloud.md`](../guides/data-cloud/data-cloud-to-marketing-cloud.md) |
| DMO column reference | [`reference/dmo-column-reference.md`](../reference/dmo-column-reference.md) |
| Browser-automation tips | [`reference/browser-automation-tips.md`](../reference/browser-automation-tips.md) |
| SSOT payload gotchas | [`reference/ssot-schema-gotchas.md`](../reference/ssot-schema-gotchas.md) |

## Still here (relocate in later reorg phases)

| Platform | Guide | Manual Steps |
|----------|-------|--------------|
| Marketing Cloud Advanced | [marketing-cloud-advanced.md](marketing-cloud-advanced.md) | 1 (license request via Slack) |
| Marketing Cloud Engagement+ | [marketing-cloud-engagement-plus.md](marketing-cloud-engagement-plus.md) | 2 (MC OAuth, Marketing Performance install) |
| MCA official-guide reference | [mca-official-guide-reference.md](mca-official-guide-reference.md) | — |
| Q-Brix baseline audit | [qbrix-baseline.md](qbrix-baseline.md) | — |
| MCP Servers | [mcp-setup/README.md](mcp-setup/README.md) | — |

> **Status column removed on purpose.** A guide says *how* to do something; whether it's done *in a given org* is recorded (and re-verified) in `org-state/<alias>.md`, not here.

---

## Guide Format

Every guide follows this structure:

1. **Overview** — What this integration does and why
2. **Prerequisites** — What must exist before you start
3. **Programmatic Steps** — What the agent does (with exact commands)
4. **Manual Steps** — What the human clicks (with exact UI paths + screenshots if possible)
5. **Verification** — How to confirm it worked
6. **Key IDs** — Org-specific values needed for API calls
7. **Troubleshooting** — Common errors and what they mean

---

## Philosophy

- Document the **happy path** clearly — what to do when everything works
- Document the **pitfalls** separately — what fails and why, so no one wastes hours rediscovering them
- Distinguish **one-time setup** (per org) from **repeatable operations** (per demo)
- Every manual step should explain WHY it can't be automated (yet)

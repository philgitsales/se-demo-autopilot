# Master Setup — The One Ordered Guide (fresh SDO → full demo stack)

> **ZONE 1 (guide).** This is the **spine**: the correct end-to-end order to take a fresh SDO
> from nothing to a working Data Cloud + Marketing Cloud demo stack. It is deliberately thin —
> it **orders and links** the detailed product guides rather than duplicating their steps. Each
> linked guide owns its own commands, gotchas, and VERIFY blocks.
>
> **STUB STATUS:** the order below is colleague-confirmed (2026-07-07) but has **not yet been
> proven by a clean fresh-SDO run in this sequence** — this org was built partly out of order
> (see the sequencing notes in the MCE+ guide and `org-state/<alias>.md`). Treat the order as
> authoritative and the per-phase "expected on a Q-Brix org" notes as provisional until a fresh
> run confirms them. Update this file after that run.

---

## The order (and why it's this order)

```
0. Prerequisites   →  1. Data Cloud  →  2. MCA  →  3. MCE+  →  4. DC → MC activation
                                          ▲            │
                                          └── MCE+ integrates INTO MCA's canonical
                                              Identity Resolution ruleset + Data Graph
```

**The load-bearing rule: MCA before MCE+.** MCA establishes the **canonical** Identity Resolution
ruleset and Data Graph for the org. MCE+ must *add its match keys and related objects into those
canonical objects* — not stand up parallel ones. Doing MCE+ first causes **identity-model
fragmentation** (two unified-individual DMOs, two rulesets, one of them vaporware). See the
Known Issue in `guides/marketing-cloud/mce-plus-setup.md`.

---

## Phase 0 — Prerequisites

Point the tooling at the org before any platform work.

| Do | Guide |
|---|---|
| Authenticate the `sf` CLI | `guides/00-prerequisites/salesforce-cli-setup.md` |
| Connect the MCP servers | `setup-guides/mcp-setup/README.md` *(legacy path — not yet migrated to `guides/00-prerequisites/`)* |
| Re-point the project at a fresh org (create `org-state/<alias>.md`) | `guides/00-prerequisites/new-sdo-onboarding.md` |
| Reliable official-doc retrieval | `guides/00-prerequisites/salesforce-docs-retrieval.md` |

**Gate to Phase 1:** `sf org display -o <org>` works; `org-state/<alias>.md` exists for this alias.

---

## Phase 1 — Data Cloud

Stand up the data spine: ingest → data streams → DLO→DMO mappings → Identity Resolution →
segments → Calculated Insights.

| Do | Guide |
|---|---|
| Ingest, sync streams, map DMOs, build segments + CIs | `guides/data-cloud/data-cloud.md` |
| Identity Resolution deep-dive (the **canonical IR** starts here) | `guides/data-cloud/identity-resolution.md` |
| Calculated Insights deep-dive | `guides/data-cloud/calculated-insights.md` |
| Deployable stream/DMO metadata | `reference/deployable-metadata.md` (`force-app/`) |

**Gate to Phase 2 (shape of success — re-derive via each guide's VERIFY block):** streams run
(0 dormant), profile DMOs populated (`count > 0`), an Individual IR ruleset `PUBLISHED` with
unified profiles `> 0`. Record concrete counts/IDs in `org-state/<alias>.md`.

---

## Phase 2 — Marketing Cloud Advanced (MCA)  ← establishes the canonical identity model

| Do | Guide |
|---|---|
| Full MCA setup (licenses → perm sets → enable MC → data kits → **canonical IR + Data Graph** → consent → flows → agent) | `guides/marketing-cloud/mca-setup.md` |

> **On a Q-Brix'd SDO this phase is largely a verification checklist** (licenses, perm sets, data
> kits, MC-enabled data space are usually pre-provisioned). On a bare org, execute every step.

**Gate to Phase 3:** MC enabled on a data space; MCA perm sets assigned; the **canonical** Individual
+ Account IR rulesets `PUBLISHED`; the **canonical** Data Graph in `Built`/`ready` status. These are
the objects MCE+ will extend. Record their IDs in `org-state/<alias>.md`.

---

## Phase 3 — Marketing Cloud Engagement+ (MCE+)  ← integrates INTO MCA's objects

| Do | Guide |
|---|---|
| Connect MC Engagement, ingest MC data, install Marketing Performance, add subscriber-key match + engagement relateds | `guides/marketing-cloud/mce-plus-setup.md` |

> **Integrate, don't duplicate.** Add the MC-Subscriber-Key match rule to MCA's canonical ruleset
> (Phase 2), and add MC engagement relateds to MCA's canonical Data Graph — rather than creating
> a separate MCE+ ruleset/graph. The standalone-object procedure in the MCE+ guide is the fallback
> for independent builds; prefer integration when MCA is already in place.

**Known open issues to expect** (see the MCE+ guide's Known Issues): configuring the connection
does **not** by itself create/run MC data streams ("Create Data Streams = Completed" is
misleading); one manual MC login + MFA is unavoidable in Step 3.

**Gate to Phase 4:** SSOT connection with `connectorType: SalesforceMarketingCloud` exists;
activation BU provisioned (`sfmc_<MID>`); data-space mapping set.

---

## Phase 4 — DC → MC Activation

Wire Data Cloud segments out to Marketing Cloud Data Extensions for sends/journeys.

| Do | Guide |
|---|---|
| Create the activation target, activate a segment, verify the DE fills | `guides/data-cloud/data-cloud-to-marketing-cloud.md` |

**Gate to done:** an activation target exists on the `7M4` connection config (not the `9cg`
MktDataConnection — see the guide), a test segment activates, and rows land in the MC DE.

---

## Where state lives (do not inherit)

Every "what's the ID / how many profiles / is it done" question is answered by
`org-state/<alias>.md` for the org you're pointed at — **re-derived** via the linked guide's
VERIFY block, never inherited from another org or from a checkmark in a doc. `archive/<alias>/`
holds frozen expired-org history and is **never** current truth.

## Related

- `guides/README.md` — the durability-zone model and the rule for this zone
- `reference/README.md` — reusable schemas, gotchas, API access
- `org-state/<alias>.md` — live per-org state for the current org

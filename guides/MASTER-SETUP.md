# Master Setup — The One Ordered Guide (fresh SDO → full demo stack)

> **ZONE 1 (guide).** This is the **spine**: the correct end-to-end order to take a fresh SDO
> from nothing to a working Data Cloud + Marketing Cloud demo stack. It is deliberately thin —
> it **orders and links** the detailed product guides rather than duplicating their steps. Each
> linked guide owns its own commands, gotchas, and VERIFY blocks.
>
> **STATUS — validated through modeling; only Phase 4 activation unproven end-to-end.** The order
> below is colleague-confirmed (2026-07-07) and has now been **executed and verified through Phase 3
> on a live SDO** (though built partly out of order on the reference org — see the sequencing notes
> in the MCE+ guide). A live pass has confirmed **Phase 0** (prereqs), the Q-Brix DLO→DMO model for
> CRM/DC + MCA, **Phase 1** CRM-stream hydration (via the programmatic schedule method — see Phase 1),
> **Phase 2** — the **canonical Individual IR ruleset is PUBLISHED**, the **canonical Data Graph is
> built (`status: ready`) and wired into Basic Personalization** (Account IR is the one Phase-2 piece
> still to build on the reference org), and **Phase 3** MCE+ connector-stream deploy. **The one part
> NOT yet proven end-to-end is Phase 4 (DC → MC activation)** — see its section for the exact
> mechanics (7M4-vs-9cg config ID, `POST /sobjects/ActivationTarget`, the email/`contactPointsConfig`
> caveat) that must still be validated on a clean run. Concrete per-org status/counts live in
> `org-state/<alias>.md`, never here.

---

## The order (and why it's this order)

```
0. Prerequisites   →  1. Data Cloud  →  2. MCA  →  3. MCE+  →  4. DC → MC activation
                                          ▲            │
                                          └── MCE+ integrates INTO MCA's canonical
                                              Identity Resolution ruleset + Data Graph
```

**The load-bearing rule: MCA before MCE+ — but scoped to the identity layer.** MCA establishes the
**canonical** Identity Resolution ruleset and Data Graph for the org. This rule is load-bearing for
the **IR-ruleset + Data-Graph layer only** — that is where standing up parallel objects fragments
identity (two rulesets, two unified-individual DMOs, one of them vaporware). Build **one** canonical
Individual + Account ruleset and **one** Data Graph under MCA, then fold the MCE+ subscriber-key
match rule and engagement relateds *into* those — never parallel.

> **The DMO/mapping layer is order-independent.** An MCE+ starter-bundle deploy maps its `sfmc_*`
> DLOs into the **canonical** `ssot__*` DMOs regardless of whether MCA ran first — so the mapping
> layer stays unified either way (verified on the reference org: every `sfmc_*` mapping targets a
> canonical `ssot__*__dlm`, not a parallel DMO). The ordering rule therefore does **not** apply to
> DMO mapping; it applies to the ruleset/graph. See the Known Issue in
> `guides/marketing-cloud/mce-plus-setup.md`.

---

## What needs a human (plan for these up front)

Most of this build is agent-executable via the MCP → CLI → browser fallback chain. A handful of
steps are **hard human gates** — an agent can prepare/verify around them, but a person must act.
Know them before you start so they don't stall a run:

| Gate | Phase | Why a human | What the agent still does |
|---|---|---|---|
| **SF CLI login** (`sf org login web`) | 0 | Interactive browser OAuth | Everything after, on the stored session |
| **MC OAuth + MFA** (MCE connection Step 3) | 3 | MC login + MFA in browser; bot submissions rejected | Drives the wizard up to the credential step; resumes after |
| **MCA license request** (Slack workflow) | 2 | Workflow form rejects bot submissions | Drafts the request text; **often pre-granted on a Q-Brix — verify first** |
| **Scoring Model ruleset picker** | 2 | Shadow-DOM comboboxes the a11y tree can't reach | Drives the wizard to the ruleset screen; human picks + clicks Create/Publish |
| **Marketing Performance Install click** | 2 & 3 | Billing-impacting; button unresponsive to automation | Verifies it isn't already installed; human confirms the click |
| **Basic Personalization Data-Graph dropdown** | 2 | UI dropdown selection (browser automation not yet proven) | Builds the graph programmatically; human selects it in the dropdown |

> **On a Q-Brix'd SDO, verify before acting on the license/enablement gates** — licenses, perm sets,
> data kits, and MC enablement are often already provisioned, turning those steps into checklist
> verifies rather than actions. Each phase's guide has the VERIFY block.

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
| **Target DMO design + source→DMO map** (which sources feed which DMOs) — read first | `guides/data-cloud/data-model.md` |
| Ingest, sync streams, map DMOs, build segments + CIs | `guides/data-cloud/data-cloud.md` |
| Identity Resolution deep-dive (defines match rules; **publish in Phase 2, not here**) | `guides/data-cloud/identity-resolution.md` |
| Calculated Insights deep-dive | `guides/data-cloud/calculated-insights.md` |
| Deployable stream/DMO metadata | `reference/deployable-metadata.md` (`force-app/`) |

> **Running CRM (SalesforceDotCom) pull streams — use the programmatic SCHEDULE method, not the UI.**
> The on-demand *run* action is hard-blocked for these connectors (`"not allowed to run in
> non-interactive mode"`), but setting a refresh *schedule* is not. Flip the `DataStream` sObject's
> `RefreshFrequency` off `NONE` (`sf data update record -s DataStream -i <id> -v
> "RefreshFrequency=MINUTES_15"`), let one cycle land, then reset to `NONE` to stop credit spend — no
> browser needed. Full method (Method A) + the browser fallback (Method B) in
> `guides/data-cloud/data-cloud.md` Step 3.

**Gate to Phase 2 (shape of success — re-derive via each guide's VERIFY block):**
- **All demo-relevant CRM pull streams run to SUCCESS** — no *needed* stream at `lastRunStatus=NONE`.
  (Streams whose DMOs the marketing stack doesn't consume — e.g. service/survey/user objects — may be
  left dormant by design; record which were run vs. skipped in `org-state/<alias>.md`.) **Note the
  MCE+ `sfmc_*` connector streams are invisible to `/ssot/data-streams`** — the REST list undercounts
  the true total, so account for the connector streams separately (concrete counts per org →
  `org-state/<alias>.md`).
- **Core profile DMOs populated** (`count > 0` — use `SELECT COUNT(*) c FROM "ssot__…__dlm"`;
  `COUNT(Id)` fails on DMOs): Individual, Account, ContactPointEmail, ContactPointPhone,
  ContactPointAddress all `> 0` once the Account/Contact/Lead pull streams have run.
- **The Individual IR ruleset EXISTS with match rules DEFINED — but is NOT yet published.**

> ⚠️ **Do NOT publish an Individual (or Account) IR ruleset in Phase 1.** Publishing the canonical
> ruleset (and confirming unified profiles `> 0`) is **Phase 2's** job, run **once** against MCA's
> canonical ruleset so DC + MCA + MCE+ share one identity model. Publishing a DC-native ruleset here
> mints a **parallel** ruleset — the fragmentation anti-pattern this whole order exists to prevent.

Record concrete counts/IDs in `org-state/<alias>.md`.

---

## Phase 2 — Marketing Cloud Advanced (MCA)  ← establishes the canonical identity model

| Do | Guide |
|---|---|
| Full MCA setup (licenses → perm sets → enable MC → data kits → **canonical IR + Data Graph** → Scoring Model → Marketing Performance → Einstein → Campaign Agent) | `guides/marketing-cloud/mca-setup.md` |

> **On a Q-Brix'd SDO, the *enablement* half of this phase is a verification checklist** — licenses,
> perm sets, data kits, and the MC-enabled data space are usually pre-provisioned. **But the Q-Brix
> does NOT build the canonical IR ruleset or the Data Graph** — those are net-new builds in this
> phase (verified on the reference org: the Individual ruleset exists but is unpublished with no
> match rules, no Account ruleset exists, and zero Data Graphs exist). On a bare org, execute every step.

**Gate to Phase 3:** MC enabled on a data space; MCA perm sets assigned; the **canonical** Individual
+ Account IR rulesets `PUBLISHED`; the **canonical** Data Graph in `Built`/`ready` status. These are
the objects MCE+ will extend. Record their IDs in `org-state/<alias>.md`.

> **Verifying "MC enabled" — use the right signal.** The authoritative check is the
> **Setup → Marketing Cloud → Basic Settings** "Enable Marketing Cloud" status. If you probe for
> sObject existence instead, use the objects that actually provision (`MarketingForm`,
> `BroadcastCommunication`, `ContactPointConsent` — these return exists-but-empty). **Do NOT use
> `MarketingConfiguration` as a sentinel** — it is type-missing on at least one enabled org and would
> falsely read as "not enabled." A `TYPE-MISSING` on a guessed object name proves nothing.

---

## Phase 3 — Marketing Cloud Engagement+ (MCE+)  ← integrates INTO MCA's objects

| Do | Guide |
|---|---|
| Connect MC Engagement, **deploy the MCE connector data streams** (Q-Brix does NOT pre-deploy these), fold subscriber-key match + engagement relateds into MCA's canonical ruleset/graph, install Marketing Performance dashboards | `guides/marketing-cloud/mce-plus-setup.md` |

> **Integrate, don't duplicate.** Add the MC-Subscriber-Key match rule to MCA's canonical ruleset
> (Phase 2), and add MC engagement relateds to MCA's canonical Data Graph — rather than creating
> a separate MCE+ ruleset/graph. The standalone-object procedure in the MCE+ guide is the fallback
> for independent builds; prefer integration when MCA is already in place.

> **Mapping vs. identity — what is and isn't order-sensitive.** Deploying the MCE+ connector streams
> lands their `sfmc_*` DLOs in the **canonical** `ssot__*` DMOs, so the DMO/mapping layer is unified
> even if MCE+ runs before MCA (observed on the reference org — treat as behavior, not a guaranteed
> automatic contract). The fragmentation risk is at the **IR-ruleset + Data-Graph layer only** — the
> sole reason MCA must come first. In the VERIFY block, confirm each `sfmc_*` mapping targets a
> canonical `ssot__*__dlm`; never accept one that targets a non-`ssot__` DMO.

**Known open issues to expect** (see the MCE+ guide's Known Issues): configuring the connection
does **not** by itself create/run MC data streams ("Create Data Streams = Completed" is
misleading); one manual MC login + MFA is unavoidable in Step 3.

**Gate to Phase 4:** SSOT connection with `connectorType: SalesforceMarketingCloud` exists;
activation BU provisioned (`sfmc_<MID>`); data-space mapping set.

---

## Phase 4 — DC → MC Activation  ← the one phase NOT yet proven end-to-end

Wire Data Cloud segments out to Marketing Cloud Data Extensions for sends/journeys.

| Do | Guide |
|---|---|
| Create the activation target, build + publish a segment, create + publish the activation, verify the DE fills | `guides/data-cloud/data-cloud-to-marketing-cloud.md` |

**The mechanics that bite here (all detailed in the guide + `reference/data-cloud-mc-connector-notes.md`):**
- **Use the `7M4`-prefix `DataConConfigurationId`, NOT the `9cg` MktDataConnection ID.** The `9cg`
  produces a target that saves but fails activation with `"Could not get activation target"`.
- **Create the target via `POST /sobjects/ActivationTarget`** (works) — the `/ssot/activation-targets`
  REST endpoint fails with `"Required Marketing Cloud Connector Details are not present"`.
- **The segment must be published with member count > 0** before activation.
- **To get email into the DE, create the activation in the Data Cloud UI** — the SSOT API silently
  strips `contactPointsConfig`, so API-created activations land with no email column.
- **Expect a 2–8h lag** before rows populate the MC DE — don't treat an empty DE as failure too soon.

**Gate to done:** an activation target exists on the `7M4` connection config, a test segment
(members > 0) activates, and rows land in the MC DE (with email if built via UI).

> **Sequencing note:** this phase depends on Phase 2's canonical Individual DMO being hydrated
> (segments need members) and Phase 3's SSOT connection + activation BU. It is the natural last step.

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

# Workstream: Fresh SDO Launch (zero → full demo stack)

| Field | Value |
|---|---|
| Guide (spine) | `guides/MASTER-SETUP.md` (Phase 0→4), entered via `guides/00-prerequisites/new-sdo-onboarding.md` |
| Current Step | **NOT STARTED — awaiting inputs from the human** (see "Inputs needed" below) |
| Status | **▶ NEXT UP** (this is the active forward path as of 2026-07-08) |
| Last Updated | 2026-07-08 |

> **▶ THIS IS WHAT WE'RE WORKING ON NEXT.** Stand up a **brand-new SDO** from zero to a working
> Data Cloud + Marketing Cloud demo stack, following `guides/MASTER-SETUP.md` **in order**. This run
> is *also the validation run* for that master order — it has never been proven end-to-end on a
> clean org (MASTER-SETUP is still marked STUB). We are **not** continuing `qbrix_sdo` build work;
> that org's remaining items are its own state (see `org-state/qbrix_sdo.md`), not this workstream.

---

## Why a fresh SDO (context for whoever picks this up)

`qbrix_sdo` was built **partly out of order** — MCE+ identity/graph objects were created before MCA
was verified, which produced the identity-fragmentation issue documented in `org-state/qbrix_sdo.md`.
Colleagues confirmed (2026-07-07) the correct order is **Data Cloud → MCA (to completion) → MCE+
integrated into MCA's canonical IR + Data Graph**. `guides/MASTER-SETUP.md` now encodes that order.
The point of this workstream is to prove that order on a clean org — which, done right, avoids the
fragmentation by construction.

The full documentation "durability reorg" (guides/reference/org-state/archive zones) is complete and
committed on branch `docs-durability-reorg`, and the docs passed a fresh-SDO readiness audit
(GO-with-caveats; the caveat is exactly this: first fresh run = validation run). So the guides are
ready to be followed.

---

## Inputs needed from the human before Step 1

This workstream is blocked until the human provides:

1. **New org alias + admin login** for the fresh SDO.
2. **MC tenant decision:** does the new SDO bring its **own** Marketing Cloud tenant, or **reuse** the
   existing MedVet BU? → gates onboarding Step 3 and the MC block of `config/.env`.
3. (If new MC tenant) MC admin credentials for the one-time OAuth + MFA.

Do **not** guess these. Ask, then proceed.

---

## Steps (thin — each links to the owning guide; do not duplicate procedure here)

- [ ] **Phase 0 — Prerequisites** → `guides/00-prerequisites/new-sdo-onboarding.md`
  - Authenticate the new org (`sf org login web`), repoint `salesforce-dx` MCP (`.mcp.json --orgs`),
    `mce-mcp` only if new tenant, seed + update `config/.env`, set the CLI default, change the one
    "Current org" alias line in `CLAUDE.md`, and **create `org-state/<new-alias>.md` from
    `org-state/_TEMPLATE.md`** (IDs go there, never into `CLAUDE.md`).
  - **Gate:** `sf org display -o <new-alias>` works; `org-state/<new-alias>.md` exists.
- [ ] **Phase 1 — Data Cloud** → `guides/data-cloud/data-cloud.md` (+ identity-resolution, calculated-insights)
  - **Gate:** streams run (0 dormant), profile DMOs `count > 0`, an Individual IR ruleset `PUBLISHED`
    with unified profiles `> 0`. Record concrete values in `org-state/<new-alias>.md`.
- [ ] **Phase 2 — MCA (canonical identity)** → `guides/marketing-cloud/mca-setup.md`
  - On a Q-Brix'd SDO this is largely a verification checklist; on a bare org, execute every step.
  - **Gate:** MC enabled on a data space; MCA perm sets assigned; the **canonical** Individual + Account
    IR rulesets `PUBLISHED`; the **canonical** Data Graph `Built`/`ready`. These are what MCE+ extends.
- [ ] **Phase 3 — MCE+ (integrate INTO MCA)** → `guides/marketing-cloud/mce-plus-setup.md`
  - Add the MC-subscriber-key match rule to MCA's canonical ruleset and MC relateds to MCA's canonical
    Data Graph — **do not** create parallel objects (that's the fragmentation anti-pattern).
  - **Gate:** SSOT connection with `connectorType: SalesforceMarketingCloud`; activation BU
    (`sfmc_<MID>`); data-space mapping set.
- [ ] **Phase 4 — DC → MC activation** → `guides/data-cloud/data-cloud-to-marketing-cloud.md`
  - **Gate:** activation target on the `7M4` config; a test segment activates; rows land in the MC DE.
- [ ] **Post-run:** update `guides/MASTER-SETUP.md` — remove the STUB banner and record that the order
  is now proven; note any step that needed reordering. Update this workstream to `Complete`.

---

## Known human-in-the-loop gates on any fresh SDO (so we don't loop against the Hard-Stop rule)

- SF org browser login + authorize the CLI connected app (Phase 0).
- MC OAuth + MFA — only if the new SDO has its own MC tenant (Phase 3).
- MCA license/entitlement request via the Slack workflow (MCA Step 1 — human submits the form).
- The **Install** click for Marketing Performance (MCA Step 8 / MCE+ Step 5) — billing-impacting;
  agent verifies state, human confirms the click. Do NOT re-click on an already-installed org.

---

## Notes

### 2026-07-08 — Workstream created
- Created after the durability reorg + fresh-SDO readiness audit. Decision (prior session): the next
  session onboards a brand-new org rather than continuing `qbrix_sdo`.
- Blocked on the three human inputs above. Nothing to execute until the org exists.

# Org State — `qbrix_sdo`

> **STATE LOG** — point-in-time facts for ONE org. NOT procedure. NOT current truth for any other org.
> How-to lives in `guides/**`. This file only records what THIS org's run produced.
> **Re-derive any value with the relevant guide's VERIFY block before trusting it** — the org is the source of truth, this file is advisory.
> Archive to `archive/qbrix_sdo/org-state.EXPIRED.md` when the org expires.

| Field | Value |
|---|---|
| Alias | `qbrix_sdo` |
| Org ID | `00DKa00000feW6HMAU` |
| Instance URL | `https://storm-87f555d72a0e6b.my.salesforce.com` |
| Username | `storm.87f555d72a0e6b@salesforce.com` |
| API version | `67.0` |
| SDO type | Q-Brix Demo Boost + Marketing Cloud Advanced (no manual base setup) |
| Created | Q-Brix applied ~2026-07-02 |
| Expires | unknown |
| Status | `ACTIVE` |
| Credentials | `config/.env` (gitignored) — machine-readable source of current-org creds |

**Reference org (expired, for comparison only):** `phil_master_sdo` — manual setup, quarantined in `archive/phil_master_sdo/`. Do NOT copy its IDs/counts/statuses.

---

## Progress against guides

> Re-derive each row with the named guide's VERIFY block. This table is a **snapshot as of the "Last verified" date**, not authority. Where two source docs disagreed, the later live run wins (the 2026-07-05 optimization run superseded the same-day audit's stale "IR = NEW / 0 profiles").

| Guide (guides/**) | Last verified | Result (this org) |
|---|---|---|
| `data-cloud/data-cloud.md` — CRM streams synced | 2026-07-05 | **75/75 run, 0 `NONE`.** Profile DMOs populated (see Key values). Was 26 dormant → ran all via browser UI (SalesforceDotCom connector can't run headless). |
| `data-cloud/data-cloud.md` — DLO→DMO mappings | 2026-07-05 | ACTIVE (Contact→Individual, Account→Account, Campaign→Campaign). ContactPoint DMOs fed by Contact+Lead streams, not the standalone ContactPoint stream. |
| `data-cloud/identity-resolution.md` — IND1 ruleset | 2026-07-05 | **`PUBLISHED`, job `SUCCESS`, 501 unified profiles** (from 521 source → 20 dups merged). Match: Exact Email (`ssot__EmailAddress__c`) + Exact Phone (`ssot__FormattedE164PhoneNumber__c`, E164 only). **This is the CANONICAL identity ruleset** (confirmed by MCA audit 2026-07-07). |
| `data-cloud/data-cloud.md` — segments | 2026-07-05 | 2 segments, both `ACTIVE`: `High_Value_Accounts` (40/91), `Executive_Decision_Makers` (60/521). Readiness proof, not final demo segments. |
| `data-cloud/calculated-insights.md` | 2026-07-05 | 1 stock CI only (`E360PushActiveUserCountV2`, ACTIVE) — computes vs empty device data. No demo-relevant CIs yet. |
| `marketing-cloud/mce-plus-setup.md` — Steps 1–7 | 2026-07-07 | **Required scope COMPLETE.** Connection + activation BU + data-space mapping done; Marketing Performance installed; Step 6 ruleset + Step 7 data graph created. See Key values + Open issues. |
| `marketing-cloud/mca-setup.md` — MCA (Q-Brix package) | 2026-07-07 | MCA audit ran: IND1 confirmed canonical; MCE+ Step 6/7 objects assessed (see Open issues). Q-Brix pre-provisioned MCA packages + perm sets. |
| `data-cloud/data-cloud-to-marketing-cloud.md` — MC activation TARGET | — | **NOT yet created.** Activation *BU* exists (via MCE+ Step 3 PATCH), so a target is unblocked. This is the main open Data Cloud gap (old "Phase 5"). |

---

## Key IDs / values (this org only — re-discover per each guide's discovery recipe)

### Data Cloud
| What | ID / value | How to re-derive |
|---|---|---|
| Data Space `default` | `0vhKa000000ktrAIAQ` (Active) | `sf api request rest "/services/data/vXX.0/ssot/data-spaces"` |
| CRM connection | `SalesforceDotCom_Home` (`0hMKa000000BSUjMAO`) | `sf data360 data-stream list` → connector |
| IR ruleset **IND1** (canonical) | `1irKa0000008Pw0IAE` | `GET /ssot/identity-resolutions` |
| Unified DMO (canonical golden record) | `UnifiedssotIndividualInd1__dlm` | count via `/ssot/query` |
| Data Graph | `Individual_360_Personalization` (`0g7Ka000000GoynIAC`, `ready`) | `sf data360 data-graph list` — rooted on IND1 unified individual |

### Profile DMO counts (2026-07-05)
| DMO | Rows | | DMO | Rows |
|---|---|---|---|---|
| `ssot__Individual__dlm` | 521 | | `ssot__ContactPointEmail__dlm` | 521 |
| `ssot__Account__dlm` | 91 | | `ssot__ContactPointPhone__dlm` | 612 |
| `ssot__Lead__dlm` | 377 | | `ssot__ContactPointAddress__dlm` | 612 |
| `ssot__Campaign__dlm` | 52 | | `ssot__Party__dlm` | 377 |
| `ssot__CampaignMember__dlm` | 908 | | `UnifiedssotIndividualInd1__dlm` | **501** |

### Marketing Cloud / MCE+
| What | ID / value | How to re-derive |
|---|---|---|
| MC Business Unit | `MedVet`, enterprise, MID `523019897`, API user `mcdo-philip.kopp` | SOAP `Retrieve ObjectType=BusinessUnit` |
| MCE Connection | `MCE Connection` (`1WMKa000000Gpx3OAC`), EID 523019897 | `SELECT ... FROM MktDataConnection` |
| Activation BU | `sfmc_523019897` (`3khKa0000008OL8IAM`) | connection GET → `activationBusinessUnits` |
| Data-space mapping | `X523019897_default` → data space `0wSKa000000kCrmMAE` | connection GET |
| Marketing Data Kits | 12/13 `Deployed` (Email Channel = non-blocking `Update Available`) | `sf data360 data-kit` status |

---

## Open issues / carry-forward for THIS org

- [ ] **MC activation TARGET not created** (old "Phase 5"). Activation BU exists, so it's unblocked — needs the DC→MC target created, then a test activation of a segment. → `guides/data-cloud/data-cloud-to-marketing-cloud.md`.
- [ ] **🚩 0 Marketing Cloud data streams flowing into Data Cloud.** Connection is fully configured but all ~72/75 streams are CRM — no MC engagement data streaming in. "Create Data Streams for MCE = Completed" checkmark is misleading (config ≠ data). Consequence: `ssot__PartyIdentification__dlm` is empty. → see Known Issues in `guides/marketing-cloud/mce-plus-setup.md`.
- [ ] **⚠️ Identity fragmentation (RESOLVED as a decision, not yet as config).** Two Unified-Individual DMOs exist:
  - `UnifiedssotIndividualInd1__dlm` (ruleset **IND1**, 501 profiles) — **CANONICAL** per MCA audit 2026-07-07.
  - `UnifiedIndividual__dlm` (ruleset **MC Subscriber Key** `1irKa0000008Pw5IAE`, Step 6) — matches the empty `ssot__PartyIdentification__dlm` → resolves **0 profiles**; nothing binds to it (0 activations / targets / data actions). MCA audit verdict: effectively vaporware. **Cleaner design:** add the subscriber-key match rule to IND1 rather than run a second ruleset. Do NOT treat `UnifiedIndividual__dlm` as a real golden record — its "Unified Individual" label is a footgun.
- [ ] **Scoring Setup (MCA official-guide Step 8)** was a `phil_master_sdo` blocker — NOT yet attempted on `qbrix_sdo`. Fix pattern (perm sets `UnifiedMarketingStarterUserPermSet` + `CDPMarketingManagerEnhancedSecurity`) is captured in `archive/phil_master_sdo/`; re-verify against this org before assuming it applies.
- [ ] **Industry customization** — loaded data is industry-neutral (NTO-style, 91 accounts / 685 opps). Tailor for the target vertical when building the demo.

---

## Sequencing note (for the NEXT fresh SDO)

Colleague-confirmed correct order (2026-07-07): **Data Cloud → MCA (to completion + verification) → MCE+ integrated into MCA's canonical IR + Data Graph.** This org was built partly backwards (MCE+ identity/graph before MCA was verified), which is the root of the identity-fragmentation item above. Acceptable for this demo; the master guide (`guides/MASTER-SETUP.md`) encodes the correct order for the next org.

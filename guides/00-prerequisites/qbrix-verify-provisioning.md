# Verify a Q-Brix Actually Provisioned (Not Just Registered)

> **What this does**: Gives you a fast, read-only way to tell — for any feature a Q-Brix / Demo Boost
> SDO claims to set up — whether it **actually provisioned** or merely left *entitlement scaffolding*
> behind. This is the check that catches "I thought I ran it and it didn't start."
>
> **This is org-agnostic procedure.** It records no org's concrete state — run it against your org and
> record what you find in `org-state/<alias>.md`.

---

## Why you need this

A Q-Brix run leaves several things in an org that **look like** proof a feature is set up but are
**not**:

- **A managed package** (e.g. the classic `Marketing Cloud` package, namespace `et4ae5`) — ambient in
  the base SDO template, present whether or not any brix ran.
- **A license / PermissionSetLicense** (e.g. a Data Cloud PSL) — granted as entitlement; does not mean
  the feature was enabled.
- **A permission-set *definition*** (e.g. `UnifiedMarketingStarterUserPermSet`) — ships in the template
  unassigned; existence ≠ someone can use the app.
- **A brix entry in the register** (`xDO_Base_QBrix_Register__mdt`) — this is a **catalog of available
  brix**, not a per-run status log. A brix being listed means the system *knows about* it, **not** that
  it executed successfully.

Inferring "feature X is set up" from any of the above is the single most common false-positive. It is
how a stale count ("501 profiles") or a wrong claim ("MCA is done") becomes inherited truth. **Prove it
a different way.**

---

## The one reliable proof: native sObject TYPE existence

When a platform feature provisions, it deploys **native sObject types** into the org. Those types do
**not** exist until provisioning happens — and their existence is **permission-independent** (a type
either exists in the org or it doesn't; your access to *rows* is a separate question).

Query `COUNT()` on the feature's signature type and classify the result into exactly one of three
buckets:

| Result of `SELECT COUNT() FROM <Type>` | Classification | Means |
|---|---|---|
| `sObject type '<Type>' is not supported.` | **TYPE-MISSING** | The type does **not exist** → feature was **never provisioned** |
| `Total number of records retrieved: 0.` | **EXISTS-EMPTY** | Type exists (provisioned) but holds no data yet |
| `Total number of records retrieved: N.` (N>0) | **EXISTS-WITH-ROWS** | Provisioned **and** populated |

**TYPE-MISSING vs EXISTS-EMPTY is the whole game.** "Provisioned-but-empty" is a normal, healthy
baseline (streams exist, haven't been fed). "Type-missing" means the enable step never ran. Do not
conflate the two, and do not confuse either with an **access-denied** error (which is about *your*
permissions, not whether the type exists).

### Signature types to test per platform

> These are stable native type names, not org state. Adjust to the feature you're checking.

| Platform / feature | Test these types | TYPE-MISSING means |
|---|---|---|
| **Data Cloud (CDP tenant)** | `DataSpace` | CDP tenant never provisioned |
| Data Cloud data model | `ssot__Individual__dlm`, `ssot__Account__dlm` | DMOs not deployed |
| **MCA (native app)** | `MarketingCampaign`, `MarketingEmail`, `ScheduledCommunication` | MCA app not enabled |
| MCA data connections | `MktDataConnection` | MC data layer not set up |

> ⚠️ **A managed package is not a type test.** The `Marketing Cloud` (`et4ae5`) package being installed
> tells you nothing about whether **native MCA** (`MarketingCampaign` et al.) is provisioned — those are
> different products. Always test the native type, never infer from the package.

---

## VERIFY block — "did this feature actually provision?"

Run against your org (read-only). Substitute the signature type for the feature you're checking.

```bash
export ORG=<your-alias>

# 1) Is the feature's native type present at all? (the decisive test)
sf data query -o "$ORG" -q "SELECT COUNT() FROM DataSpace"            # Data Cloud tenant
sf data query -o "$ORG" -q "SELECT COUNT() FROM MarketingCampaign"   # MCA app
#   -> "is not supported"  = TYPE-MISSING  (NOT provisioned)
#   -> "retrieved: 0"      = EXISTS-EMPTY  (provisioned, unfed)
#   -> "retrieved: N"      = EXISTS-WITH-ROWS (provisioned + populated)

# 2) For a licensed-but-maybe-not-enabled feature, confirm entitlement is NOT your proof:
sf data query -o "$ORG" -q "SELECT PermissionSet.Name, Assignee.Username FROM PermissionSetAssignment WHERE PermissionSet.Name IN ('UnifiedMarketingStarterUserPermSet','StarterMarketingApp')" -r csv
#   -> empty = perm sets exist as definitions but nobody can use the app (app not really set up)
```

**Shape of success**: for a feature you expect to be live, its signature type is **EXISTS** (empty or
with rows) — not TYPE-MISSING. Record the actual classification + any IDs/counts in
`org-state/<alias>.md`, never here.

---

## Data streams: "exist" vs "have run" (they are different, and existence is what matters first)

For Data Cloud / MCA, the useful question is often **"do the data streams exist?"** — not whether they
have run. A stream that exists and is `ACTIVE` with `lastRunStatus: NONE` (or `SUCCESS` with 0 records)
is ready to wire into the model; it just hasn't been fed.

```bash
# Plain form AND --json — compare them (see the CLI-swallows-errors gotcha below)
sf data360 data-stream list -o "$ORG"
sf data360 data-stream list -o "$ORG" --json | jq '.status, (.result.data | length)'
```

**Shape of success**: streams are listed with `status: ACTIVE`; a nonzero count. `lastRunStatus` and
`totalRecords` may legitimately be `NONE` / `0` — that is "exists, not yet run," which satisfies an
"streams need only exist" requirement.

> **CLI-swallows-errors gotcha**: `sf data360 ... --json` can return an empty/zero result while
> **hiding** the real API error (e.g. `FUNCTIONALITY_NOT_ENABLED: [CdpDataStreams]` or `Couldn't find
> CDP tenant ID`). **Always run the plain (non-`--json`) form too** — it surfaces the decisive error
> line. If plain says 0 streams *and* shows no error, that's genuinely 0; if `--json` says 0 but plain
> shows an error, the feature isn't enabled.

---

## What the in-org Q-Brix runtime objects can (and cannot) tell you

A Q-Brix leaves runtime/tracking objects. They are useful, but **each has a sharp limitation** — know
what you're reading:

| Object | Read it for | **Do NOT trust it for** |
|---|---|---|
| `xDO_Base_QBrix_Register__mdt` | Catalog of brix known to the org (is the brix even available?) | Proof a brix **executed** — it's a catalog, not a run log |
| `XDO_Tool_Tracking_Event__c` | Per-step run log (`Stage__c`, `Action__c`, `Error__c`, `Event_Date__c`) when populated | Completeness — **async platform provisioning (e.g. DC enablement) does NOT write here**; 0 rows does not mean "nothing ran" |
| `NXDO__Data_Tool_Status__c` | A completion flag (`NXDO__Completed__c`) + timestamps for a data-tool run | *Which* steps ran or whether a *specific* feature enabled — it's a coarse flag |
| `xdo__Demo_Boost_MQ__mdt` | Queued Demo Boost work | Anything about async brix run via `cci` / Demo Store (bypasses this queue) |
| `SetupAuditTrail` | Whether *heavy setup activity* happened in a time window (feature toggles, perm-set changes) | *What provisioned* — it shows churn, not the resulting feature state. Attribution shows `Automated Process`, not `autoproc`. |

> **Key lesson (learned the hard way):** the Data Cloud **PostSpin** enablement is **async platform
> provisioning** and does **not** flow through the in-org Demo Boost runtime — so
> `XDO_Tool_Tracking_Event__c` can be **0 rows even after DC successfully provisioned**. Therefore the
> tracking objects are **not** a reliable "did Data Cloud enable?" gate. **The reliable gate is the
> `DataSpace` type test + `sf data360 data-stream list`** (above). Use the runtime objects for *color*
> (did a run happen in this window, did anything error), never as the sole proof of feature state.

VERIFY (read-only) — quick runtime sweep:

```bash
sf data query -o "$ORG" -q "SELECT COUNT() FROM XDO_Tool_Tracking_Event__c"
sf data query -o "$ORG" -q "SELECT Name, NXDO__Completed__c, CreatedDate, LastModifiedDate FROM NXDO__Data_Tool_Status__c ORDER BY LastModifiedDate DESC" -r csv
sf data query -o "$ORG" -q "SELECT COUNT() FROM SetupAuditTrail WHERE CreatedDate = TODAY"
```

---

## Decision flow

```
Feature claimed set up by Q-Brix?
  │
  ├─ Test its native sObject TYPE  (SELECT COUNT() FROM <SignatureType>)
  │     ├─ "is not supported"  → TYPE-MISSING → NOT provisioned. Stop; the enable step never ran.
  │     ├─ "retrieved: 0"      → EXISTS-EMPTY → provisioned, unfed (often a fine baseline).
  │     └─ "retrieved: N"      → EXISTS-WITH-ROWS → provisioned + populated.
  │
  ├─ (App features) Check perm-set ASSIGNMENTS, not just definitions.
  │
  └─ Use runtime objects for color only — never as the proof. For DC specifically,
        DataSpace type + data-stream list is the gate, not the tracking log.
```

**Never** conclude "provisioned" from a package, a license, a perm-set definition, or a register entry
alone. Prove it with the type test.

---

## Related

- `guides/00-prerequisites/qbrix-programmatic-execution.md` — how to (re-)run a brix programmatically
  once you've confirmed it didn't take.
- `guides/data-cloud/data-cloud.md` — the DC pipeline these types belong to (+ the "DC enablement is
  async/opt-in" troubleshooting row).
- `guides/marketing-cloud/mca-setup.md` — enabling the native MCA app when the type test says
  TYPE-MISSING.

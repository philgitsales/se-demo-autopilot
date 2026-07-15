# Reference: Deployable Metadata (`force-app/`)

> **ZONE 2 (reference).** A pointer + notes for the source-tracked Salesforce metadata under
> `force-app/`. This is **deployable DX source**, not a guide — it's org-agnostic (no tenant IDs,
> no instance host) and deploys to any org via `sf project deploy`. Whether it's *been* deployed
> to a given org is org-state (`org-state/<alias>.md`), not recorded here.

## What's in `force-app/main/default/`

| Type | Count | What it is |
|---|---|---|
| `dataStreamDefinitions/` | ~30 | Data Cloud data-stream definitions (mostly `*_Home` CRM streams on the `SalesforceDotCom` connector — Account, Contact, Lead, Opportunity, Case, Survey*, User*, WebActivity, etc.). These are the ingestion spine the `guides/data-cloud/data-cloud.md` Step-3 sync playbook operates on. |
| `objectSourceTargetMaps/` | ~71 | DLO → DMO field/source-target mappings (how each data-lake object projects into the SSOT DMO model). |
| `objects/` | ~11 (1 custom root: `ContactProfile__c`) | Custom object + fields backing the `ContactProfile` data stream. |
| `classes/` | 2 | `DataCloudSync.cls` — a `@future(callout=true)` Apex helper that POSTs `/ssot/data-streams/ContactProfile/actions/run` to kick a stream run from Apex (uses `URL.getOrgDomainUrl()` + session id, so it's org-portable). |

`sfdx-project.json` at the repo root registers `force-app` as the default package dir
(`sourceApiVersion` 66.0, no namespace).

## How to deploy / retrieve

```bash
# Deploy everything to the target org
sf project deploy start -o <org>

# Deploy just the data stream definitions
sf project deploy start -d force-app/main/default/dataStreamDefinitions -o <org>

# Retrieve current org state back into source (to diff against what's committed)
sf project retrieve start -d force-app -o <org>
```

## Notes / gotchas

- **These definitions create the streams; they do not run them.** After deploy, streams land
  dormant. Hydrate them **headlessly** via `guides/data-cloud/data-cloud.md` Step 3 **Method A** —
  set the stream's `RefreshFrequency` off `NONE` and let the platform scheduler sync it, then reset
  to `NONE`. The `SalesforceDotCom` connector blocks only the on-demand *run* action; the *schedule*
  is not blocked, so no browser is needed (the UI run is the Method B fallback). `DataCloudSync.cls`
  is a separate Apex escape hatch for the `ContactProfile` stream specifically.
- **Org-agnostic — verified no leaks.** The metadata references logical connector/source names
  (`SalesforceDotCom_Home`, `Salesforce_Home`), not tenant IDs or instance hosts, so it's safe in
  this zone. If you ever add metadata that embeds an org ID or instance host, it does NOT belong
  in source — keep those values in `org-state/<alias>.md`.

## Related

- `guides/data-cloud/data-cloud.md` — the pipeline these streams feed (ingest → DMO → IR → segments → CI)
- `reference/dmo-column-reference.md` — the materialized DMO columns the source-target maps project into

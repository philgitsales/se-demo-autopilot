# Reference: DMO Column Reference (materialized fields)

> **ZONE 2 (reference).** Standard `ssot__*__dlm` DMO schemas are the same across orgs, so the
> column lists below are reusable reference — NOT org-state. They can shift with Data Cloud
> release/API version, so always confirm against your org with the discovery commands at the
> bottom before relying on an exact column. Row *counts* are org-state → `org-state/<alias>.md`.

These are the **actual queryable (materialized) columns** — not every field defined on a DMO is
materialized, and segment/CI SQL can only reference materialized columns.

## `ssot__Individual__dlm` (~21 columns)

```
ssot__Id__c, KQ_Id__c, KQ_PrimaryAccountId__c, ssot__BirthDate__c,
ssot__CreatedDate__c, ssot__DataSourceId__c, ssot__DataSourceObjectId__c,
ssot__DeathDate__c, ssot__ExternalRecordId__c, ssot__ExternalSourceId__c,
ssot__FirstName__c, ssot__GenderId__c, ssot__GenderIdentity__c,
ssot__LastModifiedDate__c, ssot__LastName__c, ssot__PersonName__c,
ssot__PhotoURL__c, ssot__PrimaryAccountId__c, ssot__Pronoun__c,
ssot__Salutation__c, ssot__TitleName__c
```

## `ssot__Account__dlm` (~28 columns)

```
ssot__Id__c, KQ_Id__c, KQ_BillContactAddressId__c, KQ_OwnerId__c,
KQ_ParentAccountId__c, KQ_SalesPhoneId__c, ssot__AccountBusinessType__c,
ssot__AccountOwnershipType__c, ssot__AccountRatingType__c, ssot__AccountSource__c,
ssot__AccountTypeId__c, ssot__AccountType__c, ssot__AnnualRevenueAmount__c,
ssot__BillContactAddressId__c, ssot__CreatedDate__c, ssot__DataSourceId__c,
ssot__DataSourceObjectId__c, ssot__Description__c, ssot__EmployeeCount__c,
ssot__LastActivityDate__c, ssot__LastModifiedDate__c, ssot__Name__c,
ssot__Number__c, ssot__OwnerId__c, ssot__ParentAccountId__c,
ssot__PrimaryIndustry__c, ssot__SalesPhoneId__c, ssot__WebsiteAddr__c
```

## Discover columns on ANY DMO

```bash
# Option A: CLI (sometimes fails with "query failed" on complex tables — needs double-quoted table name)
sf data360 query sql -o <org> --sql 'SELECT * FROM "<dmo_name>" LIMIT 1' 2>/dev/null

# Option B: REST API (more reliable — always use this if Option A fails; no table quotes needed)
sf api request rest "/services/data/v64.0/ssot/query" -o <org> --method POST \
  --body '{"sql": "SELECT * FROM <dmo_name> LIMIT 1"}' 2>/dev/null
# The "metadata" key in the response shows the real column list with types.
```

> The REST `/ssot/query` POST endpoint does NOT require quotes around table names, unlike the CLI
> which needs double-quotes. Both accept standard SQL syntax.

## Why this matters for SQL

- **Segment SQL** must `SELECT` the primary key **and** its Key Qualifier: `ssot__Id__c` + `KQ_Id__c`.
- **Column names must match the materialized columns above**, not the full logical DMO schema — a
  field that exists in the data model but isn't materialized will fail the query.
- See `guides/data-cloud/data-cloud.md` (segments) and `calculated-insights.md` for the full SQL rules.

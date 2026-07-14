# Setup Guide: Identity Resolution in Data Cloud

> **What this does**: Unifies source profiles (Individual + Contact Points) into a single identity graph. Creates unified DMOs that link all records belonging to the same person/account.
>
> **Org-agnostic procedure.** Whether a given org's ruleset is published and how many unified profiles it produced is **org-state** — recorded (and re-verified) in `org-state/<alias>.md`, never asserted here. Use the VERIFY steps to confirm the shape of success (`rulesetStatus == PUBLISHED`, unified count `> 0`).
>
> **⚠️ Do this AFTER the data model is populated.** IDR reads rows already in the DMOs — an empty
> source DMO yields **0 unified profiles**, and publishing against a not-yet-hydrated model can mint
> parallel unified objects. First read **`guides/data-cloud/data-model.md`** to see which DMOs are
> fed by which sources, and confirm the relevant source streams have **run** (mapping ≠ data). Keep
> match rules **as simple as the demo needs** — cross-source matching only pays off when the sources
> actually share identities.

---

## TL;DR for Agents

**If the org has Individual + ContactPointEmail data mapped**, you need ONE command:

```bash
# Create the IDR ruleset (one-time per org)
sf api request rest "/services/data/v66.0/ssot/identity-resolutions" -o <org> --method POST --body '{
  "label": "Main",
  "description": "Primary identity resolution ruleset",
  "configurationType": "individual",
  "doesRunAutomatically": true,
  "matchRules": [
    {
      "label": "Exact Email",
      "criteria": [{
        "entityName": "ssot__ContactPointEmail__dlm",
        "fieldName": "ssot__EmailAddress__c",
        "matchMethodType": "exactnormalized",
        "caseSensitiveMatch": false,
        "shouldMatchOnBlank": false
      }]
    }
  ],
  "reconciliationRules": [
    {
      "entityName": "ssot__Individual__dlm",
      "ruleType": "lastupdated",
      "shouldIgnoreEmptyValue": true,
      "sources": [],
      "fields": []
    }
  ]
}' 2>/dev/null
```

The system will:
1. Create the ruleset
2. Auto-run identity resolution
3. Create unified DMOs (UnifiedIndividual__dlm, UnifiedContactPointEmail__dlm, etc.)
4. Create identity link DMOs (IndividualIdentityLink__dlm, etc.)

**To verify:**
```bash
# Check IDR status
sf api request rest "/services/data/v66.0/ssot/identity-resolutions" -o <org> 2>/dev/null

# Query unified profiles
sf api request rest "/services/data/v64.0/ssot/query" -o <org> --method POST --body '{"sql": "SELECT COUNT(*) FROM UnifiedIndividual__dlm"}' 2>/dev/null

# Query identity links
sf api request rest "/services/data/v64.0/ssot/query" -o <org> --method POST --body '{"sql": "SELECT * FROM IndividualIdentityLink__dlm LIMIT 5"}' 2>/dev/null
```

---

## Prerequisites

Before creating an IDR ruleset, these MUST exist:

1. **Individual DMO** (`ssot__Individual__dlm`) — mapped and populated with records
2. **At least one Contact Point DMO** — mapped with `PartyId` relationship to Individual:
   - `ssot__ContactPointEmail__dlm` (most common)
   - `ssot__ContactPointPhone__dlm` (optional, for phone matching)
   - `ssot__ContactPointAddress__dlm` (optional, for address matching)
3. **Data flowing** — DMOs must have actual records (run data streams first)

### How to check prerequisites:
```bash
# Individual has records?
sf api request rest "/services/data/v64.0/ssot/query" -o <org> --method POST --body '{"sql": "SELECT COUNT(*) as cnt FROM ssot__Individual__dlm"}' 2>/dev/null

# ContactPointEmail has records with PartyId?
sf api request rest "/services/data/v64.0/ssot/query" -o <org> --method POST --body '{"sql": "SELECT ssot__PartyId__c, ssot__EmailAddress__c FROM ssot__ContactPointEmail__dlm LIMIT 3"}' 2>/dev/null
```

---

## Step 1: Create Identity Resolution Ruleset

### API: POST `/services/data/v66.0/ssot/identity-resolutions`

```bash
sf api request rest "/services/data/v66.0/ssot/identity-resolutions" -o <org> --method POST --body '{
  "label": "Main",
  "description": "Primary identity resolution ruleset",
  "configurationType": "individual",
  "doesRunAutomatically": true,
  "matchRules": [
    {
      "label": "Exact Email",
      "criteria": [{
        "entityName": "ssot__ContactPointEmail__dlm",
        "fieldName": "ssot__EmailAddress__c",
        "matchMethodType": "exactnormalized",
        "caseSensitiveMatch": false,
        "shouldMatchOnBlank": false
      }]
    },
    {
      "label": "Exact Phone",
      "criteria": [{
        "entityName": "ssot__ContactPointPhone__dlm",
        "fieldName": "ssot__FormattedE164PhoneNumber__c",
        "matchMethodType": "exactnormalized",
        "caseSensitiveMatch": false,
        "shouldMatchOnBlank": false
      }]
    }
  ],
  "reconciliationRules": [
    {
      "entityName": "ssot__Individual__dlm",
      "ruleType": "lastupdated",
      "shouldIgnoreEmptyValue": true,
      "sources": [],
      "fields": []
    }
  ]
}' 2>/dev/null
```

### Field Reference:

| Field | Required | Description |
|-------|----------|-------------|
| `label` | Yes | Display name (e.g., "Main") |
| `description` | No | Description text |
| `configurationType` | Yes (POST only) | `"individual"` for person matching, `"account"` for company matching |
| `doesRunAutomatically` | No | `true` = runs after data ingestion; `false` = manual only |
| `matchRules` | Yes | Array of match rule objects |
| `reconciliationRules` | Yes | Array of reconciliation rule objects |

### Match Rule Criteria:

| Field | Description | Values |
|-------|-------------|--------|
| `entityName` | Contact Point DMO to match on | `ssot__ContactPointEmail__dlm`, `ssot__ContactPointPhone__dlm` |
| `fieldName` | Field within that DMO | `ssot__EmailAddress__c`, `ssot__FormattedE164PhoneNumber__c` |
| `matchMethodType` | How to compare values | `exact`, `exactnormalized`, `fuzzy`, `normalized` |
| `caseSensitiveMatch` | Case matters? | `true`/`false` |
| `shouldMatchOnBlank` | Match when field is empty? | `true`/`false` (always use `false`) |

### Match Method Types:

| Type | What it does | Best for |
|------|-------------|----------|
| `exact` | Exact character-for-character match | IDs, codes |
| `exactnormalized` | Exact after normalization (lowercase, trim whitespace) | Email, phone |
| `fuzzy` | Tolerates typos/variations (Levenshtein-like) | Names with misspellings |
| `normalized` | Applies transformation rules before matching | Names, addresses |

### Reconciliation Rule Types:

| Type | What it does |
|------|-------------|
| `lastupdated` | Most recently modified record wins |
| `mostenriched` | Record with most non-null fields wins |
| `source` | Specific source always wins (use `sources` array) |
| `field` | Per-field rules (use `fields` array) |

---

## Step 2: Update Ruleset (Add/Change Match Rules)

### API: PATCH `/services/data/v66.0/ssot/identity-resolutions/<ID>`

```bash
sf api request rest "/services/data/v66.0/ssot/identity-resolutions/<RULESET_ID>" -o <org> --method PATCH --body '{
  "label": "Main",
  "description": "Updated description",
  "doesRunAutomatically": true,
  "matchRules": [
    {
      "label": "Exact Email",
      "criteria": [...]
    },
    {
      "label": "New Rule",
      "criteria": [...]
    }
  ],
  "reconciliationRules": [...]
}' 2>/dev/null
```

**Critical: Do NOT include `configurationType` in PATCH — it throws `Unrecognized field` error.**

---

## Step 3: Run Identity Resolution Manually

```bash
sf data360 identity-resolution run -o <org> --name Main
# Output: "Identity resolution job started."
```

The job is asynchronous. Check status:
```bash
sf api request rest "/services/data/v66.0/ssot/identity-resolutions/<ID>" -o <org> 2>/dev/null
# Look for: lastJobStatus = "SUCCESS" or "IN_PROGRESS"
```

---

## Step 4: Verify Results

### Check unified profile count:
```bash
sf api request rest "/services/data/v64.0/ssot/query" -o <org> --method POST --body '{"sql": "SELECT COUNT(*) FROM UnifiedIndividual__dlm"}' 2>/dev/null
```

### Check identity links (source → unified mapping):
```bash
sf api request rest "/services/data/v64.0/ssot/query" -o <org> --method POST --body '{"sql": "SELECT SourceRecordId__c, UnifiedRecordId__c, ssot__DataSourceId__c FROM IndividualIdentityLink__dlm LIMIT 5"}' 2>/dev/null
```

### Check consolidated records (same UnifiedRecordId = same person):
```bash
sf api request rest "/services/data/v64.0/ssot/query" -o <org> --method POST --body '{"sql": "SELECT UnifiedRecordId__c, COUNT(*) as source_count FROM IndividualIdentityLink__dlm GROUP BY UnifiedRecordId__c HAVING COUNT(*) > 1 LIMIT 10"}' 2>/dev/null
```

If `source_count > 1` for any UnifiedRecordId, that means IDR successfully merged multiple source records.

---

## Understanding the Output

### Unified DMOs (auto-created by IDR):

| DMO | Purpose |
|-----|---------|
| `UnifiedIndividual__dlm` | Unified person profiles (one per unique person) |
| `UnifiedContactPointEmail__dlm` | Unified email addresses |
| `UnifiedContactPointPhone__dlm` | Unified phone numbers |
| `UnifiedContactPointAddress__dlm` | Unified addresses |

### Identity Link DMOs (source → unified mapping):

| DMO | Purpose |
|-----|---------|
| `IndividualIdentityLink__dlm` | Maps source Individual records → UnifiedRecordId |
| `ContactPointEmailIdentityLink__dlm` | Maps source emails → unified email |
| `ContactPointPhoneIdentityLink__dlm` | Maps source phones → unified phone |
| `ContactPointAddressIdentityLink__dlm` | Maps source addresses → unified address |

### Key Fields in Identity Links:
- `SourceRecordId__c` — Original CRM record ID (e.g., Contact ID)
- `UnifiedRecordId__c` — Synthetic unified profile ID (hash)
- `ssot__DataSourceId__c` — Which source (e.g., "Salesforce_Home")
- `ssot__DataSourceObjectId__c` — Source object type (e.g., "Contact")

---

## Common Scenarios

### Single Source
- All records come from one CRM → consolidation rate = 0%
- Every source record gets its own unique UnifiedRecordId
- IDR still creates the unified graph (useful for activation with contact points)

### Multi-Source (typical real-world)
- Records from CRM + Marketing + Web → consolidation rate > 0%
- Same person across sources shares one UnifiedRecordId
- Email/phone matches link records together

### Adding a Second Source (to demonstrate consolidation):
```bash
# Ingest API data with overlapping emails → IDR will match and consolidate
# The consolidation rate will increase from 0%
```

---

## Demonstrating a CROSS-PLATFORM merge (seeding overlapping records)

> **Why this exists (read before removing seed data).** A multi-source org can still show **zero
> cross-platform merges** if the sources describe **disjoint populations** — e.g. the CRM contacts
> and the Marketing Cloud subscribers are real people, but *different* real people, with no shared
> email or phone. IDR is working correctly in that case; there is simply nothing to merge across the
> two platforms. For a demo, the headline "one unified profile spanning CRM **and** Marketing Cloud"
> then has nothing to point at. **The fix is not a looser match rule** (that causes false merges) —
> it is to introduce a small, deliberate set of records that genuinely exist on both sides.

**The recipe (org-agnostic):**

1. **Confirm the gap first.** Group the identity-link DMO by `UnifiedRecordId__c` and check whether
   *any* unified profile spans two different `ssot__DataSourceId__c` values that belong to different
   *platforms* (not two DLOs of the same platform). If the count is 0, you have disjoint populations.
   ```bash
   # unified profiles that link BOTH a CRM source AND a marketing source (adjust source names to your org)
   sf api request rest "/services/data/v64.0/ssot/query" -o <org> --method POST --body '{"sql":
     "SELECT COUNT(*) FROM (SELECT UnifiedRecordId__c FROM <UnifiedLink…__dlm> GROUP BY UnifiedRecordId__c
      HAVING SUM(CASE WHEN ssot__DataSourceId__c = '\''<CRM_SOURCE>'\'' THEN 1 ELSE 0 END) > 0
         AND SUM(CASE WHEN ssot__DataSourceId__c LIKE '\''<MKTG_SOURCE_PREFIX>%'\'' THEN 1 ELSE 0 END) > 0)"}' 2>/dev/null
   ```
2. **Seed a handful (5–10) of overlapping records on the CRM side** whose **email and/or phone
   already exist on the marketing side.** Pull real contact keys/emails from the marketing platform,
   then create matching CRM Contacts with the *same* email + E.164 phone. Keep it small and use
   professional demo names (NTO / Cumulus Financial / MedVet personas).
3. **Re-run the source stream** that feeds those CRM records so the seeded rows land in the
   Contact-Point DMOs (see `guides/data-cloud/data-cloud.md` Step 3 — the programmatic schedule
   method; reset `RefreshFrequency=NONE` after one cycle).
4. **Confirm the overlap landed** — the seeded emails should now appear in the Contact-Point DMO from
   **both** data sources — *then* publish/re-run the ruleset.
5. **Verify the merge, and verify it is EXACT.** The cross-platform count from step 1 should now
   equal the number of records you seeded — **no more** (more would mean the match rule is
   over-merging). Each merged `UnifiedRecordId__c` should link one CRM source record + the matching
   marketing source record(s).

> **This is intentional demo scaffolding, not real data — document it.** Record in
> `org-state/<alias>.md` exactly which records were seeded (IDs + the persona names), why (to make the
> cross-platform merge visible in the demo), and note it in the ruleset's `description` so a future
> agent doesn't mistake the merge for organically-overlapping production data or "clean up" the seed.

---

## Optional: matching on a platform-native key (e.g. MC Subscriber Key)

You can add a match rule on each platform's **native identifier** (in addition to email/phone) so the
demo can say "we matched on every platform's own key." For Marketing Cloud Engagement, that key is the
**Subscriber Key**, matched via `ssot__PartyIdentification__dlm`. **Weigh it before adding:** a
subscriber-key rule only dedupes *within* that platform (the key doesn't exist in CRM), so it adds
**no** cross-platform merges beyond what email/phone already produce — it is a talking-point rule, not
a consolidation rule. Leave it off unless the demo narrative specifically calls for "matched on the
native key of each system."

**To add it later** (folds into the *same* canonical ruleset — never a parallel one): PATCH the
ruleset to append a `PartyIdentification` match rule. The criterion **requires** a nested
`partyIdentificationInfo.partyName` and must **NOT** include `partyIdentificationType`. Full working
payload + the schema-discovery notes are in `guides/marketing-cloud/mce-plus-setup.md` Step 6 — reuse
that criterion inside a PATCH to the existing ruleset rather than a fresh POST:
```json
{ "entityName": "ssot__PartyIdentification__dlm", "fieldName": "ssot__IdentificationNumber__c",
  "matchMethodType": "exact", "caseSensitiveMatch": false, "shouldMatchOnBlank": false,
  "partyIdentificationInfo": { "partyName": "MC Subscriber Key" } }
```
Requires `ssot__PartyIdentification__dlm` to be hydrated (the MCE+ connector streams must have run
with data), or it resolves 0 additional profiles.

---

## Quick Reference Commands

```bash
# List all IDR rulesets
sf api request rest "/services/data/v66.0/ssot/identity-resolutions" -o <org> 2>/dev/null

# Get specific ruleset by ID
sf api request rest "/services/data/v66.0/ssot/identity-resolutions/<ID>" -o <org> 2>/dev/null

# Run IDR
sf data360 identity-resolution run -o <org> --name Main

# Delete IDR ruleset
sf api request rest "/services/data/v66.0/ssot/identity-resolutions/<ID>" -o <org> --method DELETE 2>/dev/null

# List via CLI
sf data360 identity-resolution list -o <org> 2>/dev/null
```

---

## Troubleshooting

| Error | Cause | Fix |
|-------|-------|-----|
| `Ruleset ID '${suffix}' is already in use` | CLI bug with `sf data360 identity-resolution create` | Use REST API directly instead of CLI |
| `Identity Resolution not found: Main` | GET by name doesn't work | Use GET by ID (the `1ir…`-prefixed ID from the list response) |
| `Unrecognized field "configurationType"` | Including `configurationType` in PATCH | Remove it — only valid for POST (create) |
| `METHOD_NOT_ALLOWED` on PUT | Tried PUT instead of PATCH | Use PATCH for updates |
| `0 unified profiles` after run | No data in Individual or Contact Point DMOs | Run data streams first (UI for SFDC connector) |
| `0% consolidation rate` | All records from single source | Expected — add second source to see consolidation |

---

## Where your org's ruleset details live

The ruleset record ID (`1ir…` prefix), its status, match-rule set, and source→unified profile
counts are **org-state**. After creating/publishing the ruleset, capture them in
`org-state/<alias>.md`:

```bash
# Ruleset ID + status (record the 1ir… ID and rulesetStatus in org-state)
sf api request rest "/services/data/v66.0/ssot/identity-resolutions" -o <org> 2>/dev/null

# Unified profile count (record the number in org-state)
sf api request rest "/services/data/v64.0/ssot/query" -o <org> --method POST \
  --body '{"sql": "SELECT COUNT(*) FROM UnifiedIndividual__dlm"}' 2>/dev/null
```

> Note the unified DMO name is org-dependent: a default ruleset produces `UnifiedIndividual__dlm`,
> but a ruleset created with a non-default suffix produces `Unified<suffix>IndividualInd1__dlm`-style
> names. Confirm the actual DMO name in your org and record it in `org-state/<alias>.md`.

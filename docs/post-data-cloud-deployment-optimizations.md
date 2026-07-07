# Post Data Cloud Deployment Optimizations

> **Companion to:** `docs/data-cloud-post-qbrix-audit.md` (the audit that found these gaps)
> **Org:** `qbrix_sdo` — `00DKa00000feW6HMAU` — `https://storm-87f555d72a0e6b.my.salesforce.com`
> **Data Space:** `default` (`0vhKa000000ktrAIAQ`) | **CRM Connection:** `SalesforceDotCom_Home` (`0hMKa000000BSUjMAO`)
> **Goal of this plan:** Take the Q-Brix'd Data Cloud instance from "fully plumbed but dormant" to **demo-ready** — profiles populated, identity resolved, segments buildable and activatable to Marketing Cloud.
> **Created:** 2026-07-05

---

## Operating Principle — I act first, the user is a last resort

**For every step below, I attempt the change myself before ever asking the user to do anything.** The method fallback chain is ordered so that a human hand-off is the final option, not the default.

The historically "UI-only" blocker (running the SalesforceDotCom connector streams) is **no longer a reason to stop and ask** — I have browser automation and will click through the UI myself. A human is asked ONLY when all four automated tiers below have failed and I'm genuinely blocked (e.g. an auth wall I can't pass, or a destructive action needing sign-off).

### Method fallback chain (per step)

```
Tier 1 → MCP tool        (salesforce-dx, mcp-adaptor — structured, native)
Tier 2 → CLI / REST API  (sf data360, sf api request — richer, scriptable)
Tier 3 → Browser MCP     (I drive the Setup UI myself: navigate, click, type, screenshot)
Tier 4 → Research        (Slack search, platform-docs-get) to unblock, then retry Tiers 1-3
─────────────────────────────────────────────────────────────────────
LAST RESORT → Ask the user  (only after Tiers 1-4 exhausted; explain what I tried)
```

**Hard-stop rule still applies:** if the *same method* fails twice, I stop retrying it and drop to the next tier — I do not hammer the same approach.

---

## Tool Inventory (what I can use, and for what)

| Tool | Type | Use in this plan |
|---|---|---|
| `salesforce-dx` MCP | MCP | SOQL, metadata, permission-set checks, org state |
| `mcp-adaptor` | MCP | SOQL on DMOs, service definitions, org queries |
| `sf` CLI + `sf data360` plugin | CLI | The workhorse — streams, DLOs, DMOs, IR, segments, CIs, activation targets |
| `sf api request rest` | CLI/REST | Data Cloud SSOT endpoints (IR, `/ssot/query`, calculated-insights) — SQL not SOQL |
| **`browser` MCP** | Browser | **The unlock for this plan** — I run the SalesforceDotCom streams from Setup UI myself, and do any other UI-gated step (MC activation target) |
| `slack` MCP | Research | Search `#help-sell-mc-next`, `#help-csg-marketingcloud-next` for known errors |
| `platform-docs-get` scripts | Research | Official SF docs (use the extractor scripts, NOT WebFetch/curl) |
| `diagnose-org.mjs` | Script | Cross-phase Data Cloud health snapshot before/after each phase |
| `config/.env` | Creds | Org + (future) MC API creds for REST calls |

**Reference guides to consult before each step:** `guides/data-cloud/data-cloud.md` (7-step pipeline, proven), `guides/data-cloud/identity-resolution.md`, `guides/data-cloud/calculated-insights.md`, `guides/data-cloud/data-cloud-to-marketing-cloud.md`, `SKILLS.md` (data360 command index).

---

## Current State (from the 2026-07-05 audit)

| Layer | State | Gap |
|---|---|---|
| CRM connection | ✅ Active (`SalesforceDotCom_Home`) | none |
| Data streams | 75 built; **49 synced / 26 never run** | core CRM streams dormant |
| DLOs | 18, ACTIVE | Contact/Account DLOs empty (streams never ran) |
| DLO→DMO mappings | ✅ ACTIVE (Contact→Individual, Account→Account, Campaign→Campaign) | ContactPointEmail mapping unverified (225 DLO rows, 0 in DMO) |
| DMOs | 50; Campaign=52, CampaignMember=908 | all **profile DMOs = 0** (Individual, Account, Lead) |
| Identity Resolution | Ruleset `IND1` exists | `NEW` status, **empty match rules**, 0 unified profiles |
| Segments | 0 | none exist |
| Calculated Insights | 1 (E360, running vs empty data) | no demo-relevant CIs |
| Activation targets | 0 | no MC target |

**Root cause of the whole dormancy:** the 26 CRM streams were never run. Almost everything downstream unblocks once profiles land.

---

## The Plan — dependency-ordered phases

Each phase: **objective → my method (in tier order) → verification → escalation trigger.**

---

### Phase 0 — Baseline snapshot (confirm starting point) ✅ COMPLETE 2026-07-05

**Objective:** Re-confirm live state right before changes so we can prove progress.

**Status:** Done via Tier 2 (CLI/REST). No blockers, fully self-served.

#### EXACT STEPS (proven — reproducible)

**1. Profile DMO baseline counts** — Data Cloud SQL via REST `/ssot/query` (SQL, not SOQL; table names need NO quotes on this endpoint):
```bash
for t in ssot__Individual__dlm ssot__Account__dlm ssot__Lead__dlm \
         ssot__ContactPointEmail__dlm ssot__ContactPointPhone__dlm \
         ssot__ContactPointAddress__dlm ssot__Campaign__dlm \
         ssot__CampaignMember__dlm UnifiedssotIndividualInd1__dlm; do
  cnt=$(sf api request rest "/services/data/v64.0/ssot/query" -o qbrix_sdo --method POST \
    --body "{\"sql\": \"SELECT COUNT(*) FROM $t\"}" 2>/dev/null | python3 -c "import json,sys
try:
  d=json.load(sys.stdin); r=d.get('data',[{}])[0]; print(list(r.values())[0] if r else 'n/a')
except: print('none/err')" 2>/dev/null)
  echo "$t : $cnt"
done
```
> **Gotcha:** the response wraps the count as `{"data":[{"_col0": N}]}` — read `list(r.values())[0]`, not a fixed key name.

**2. Stream sync-state baseline** — the real signal is `lastRunStatus` per stream (NOT `status`, which is always ACTIVE):
```bash
sf data360 data-stream list -o qbrix_sdo --json 2>/dev/null | python3 -c "
import json,sys,collections
d=json.load(sys.stdin); rows=d.get('result',d)
if isinstance(rows,dict): rows=rows.get('data',rows.get('dataStreams',[]))
run_c=collections.Counter(); none=[]
for r in rows:
    ls=r.get('lastRunStatus'); run_c[ls]+=1
    if ls=='NONE': none.append(r.get('name'))
print('TOTAL:',len(rows),'| LAST RUN:',dict(run_c))
print('NEVER RUN:', sorted(none))
"
```

**3. CRM source counts (Phase 6 targets)** — plain SOQL via `sf data query`:
```bash
for obj in Account Contact Lead Opportunity Case Campaign CampaignMember EmailMessage; do
  sf data query -q "SELECT COUNT() FROM $obj" -o qbrix_sdo --json 2>/dev/null \
    | python3 -c "import json,sys;print('$obj:',json.load(sys.stdin)['result']['totalSize'])"
done
```

#### BASELINE RESULT (2026-07-05)

| Profile DMO | Rows | | CRM source | Rows (sync target) |
|---|---|---|---|---|
| `ssot__Individual__dlm` | **0** | | Contact | 144 |
| `ssot__Account__dlm` | **0** | | Account | 91 |
| `ssot__Lead__dlm` | **0** | | Lead | 377 |
| `ssot__ContactPointEmail__dlm` | **0** | | (Opportunity | 685) |
| `ssot__ContactPointPhone__dlm` | **0** | | (Case | 180) |
| `ssot__ContactPointAddress__dlm` | **0** | | EmailMessage | 46 |
| `UnifiedssotIndividualInd1__dlm` | **0** | | | |
| `ssot__Campaign__dlm` | 52 ✅ | | Campaign | 52 |
| `ssot__CampaignMember__dlm` | 908 ✅ | | CampaignMember | 908 |

**Streams:** 75 total — 49 `SUCCESS`, **26 `NONE`** (never run). The 26 match the audit exactly (Account, Contact, Lead, Opportunity, Case, EmailMessage, User/Group, AgentWork, Survey×8, etc.).

**Confirmed:** Campaign/CampaignMember already flow end-to-end (proves wiring works); all profile DMOs sit at 0 purely because their streams never ran. Baseline is stable and matches the audit — safe to proceed to Phase 1.

**Escalation:** none needed — read-only, fully self-served.

---

### Phase 1 — Run the 26 dormant CRM streams ⭐ THE CRITICAL UNLOCK ✅ COMPLETE 2026-07-05

**Objective:** Populate the profile DMOs by syncing all 26 never-run streams (Account, Contact, Lead, Opportunity, Case, EmailMessage, User/Group, AgentWork, Survey×8, etc.).

**Status:** DONE, fully self-served (no user hand-off). Tier 2 confirmed impossible; Tier 3 (browser) succeeded for all 26 streams. All 75 streams now have `lastRunStatus != NONE`.

**Result:** Every profile DMO populated — `ssot__Individual__dlm` 0→**521**, `ssot__Account__dlm` 0→**91**, `ssot__Lead__dlm` 0→**377**, `ssot__ContactPointEmail__dlm` 0→**521**, Phone 0→**612**, Address 0→**612**. Contact-point DMOs populated automatically on sync — **this pre-emptively resolves Phase 2** (the earlier "225 DLO / 0 DMO" gap was just un-propagated data, not a broken mapping).

---

#### EXACT STEPS (proven — this is the reliable path; do NOT waste time on Tier 1/2)

**Step 0 — Confirm Tier 2 is impossible (one attempt, per fallback rule):**
```bash
sf data360 data-stream run -o qbrix_sdo --name Account_Home
# → Error: "Connector type SalesforceDotCom is not allowed to run in non-interactive mode"
```
This is a hard platform limitation (the CLI just wraps the REST `/actions/run` endpoint, which rejects it). Do not retry via REST/Apex — go straight to browser.

**Step 1 — Authenticate the browser using a CLI-minted session (KEY TRICK):**
The browser MCP is NOT logged into the org. Bridge the CLI's auth to it with a frontdoor URL:
```bash
sf org open -o qbrix_sdo --path "/lightning/o/DataStream/home" --url-only
# → returns https://<instance>/secur/frontdoor.jsp?otp=...&startURL=...
```
Then `browser_navigate` (tab_id `research`) to that full frontdoor URL. It sets the session cookie and lands authenticated. After this, you can navigate directly to `*.lightning.force.com` URLs for the rest of the session — no need to re-mint tokens per page.

**Step 2 — Get the DataStream record IDs (needed for direct-nav URLs):**
```bash
sf data query -q "SELECT Id, Name FROM DataStream WHERE Name IN ('Account_Home','Contact_Home',...)" -o qbrix_sdo --json
```
> **Path discovery note:** the correct tab is the standard object `DataStream` → URL `/lightning/o/DataStream/home` (list) and `/lightning/r/DataStream/<Id>/view` (detail). Do NOT guess `/lightning/setup/CdpDataStreams/home` (404) or `/lightning/n/Datastream` (redirects home). Found the authoritative name via `SELECT Name, Label FROM TabDefinition WHERE Label LIKE '%Data Stream%'` → `standard-DataStream`. Data Cloud app = `Audience360`.

**Step 3 — For EACH stream, run this exact click sequence (drive by a11y tree, not screenshots — viewport is narrow but node-ID clicks work regardless):**
1. `browser_navigate` → `https://storm-87f555d72a0e6b.lightning.force.com/lightning/r/DataStream/<Id>/view`
2. `browser_wait` (~10s; a "Timeout waiting for DOM ready" is harmless — the page is usually up, just verify next step)
3. `browser_a11y_tree` preset=`interactive`, query=`Refresh Now` → gives the ONE page-level "Refresh Now" button node
4. `browser_click` that node → opens the refresh modal
5. `browser_wait` ~3s
6. `browser_a11y_tree` preset=`interactive`, query=`(Full Refresh|Refresh Now)` → returns 2 nodes: the **Full Refresh** radio + the modal's **Refresh Now** button
7. `browser_click` the **Full Refresh** radio (first-ever sync → Full, not Incremental)
8. `browser_click` the modal **Refresh Now** button → submits; status goes to PENDING then SUCCESS
> **Critical:** node IDs change on every page load — re-query the a11y tree each stream, never reuse an ID.
> **Refresh types:** Full Refresh = delete + insert all (use for first sync / empty DLO). Incremental = insert new + update existing (use for routine re-syncs later).

**Step 4 — Verify (poll after ~45s; larger objects finish in a few min):**
```bash
# All streams should be off NONE:
sf data360 data-stream list -o qbrix_sdo --json 2>/dev/null | python3 -c "
import json,sys,collections
d=json.load(sys.stdin);rows=d.get('result',d)
if isinstance(rows,dict):rows=rows.get('data',[])
c=collections.Counter(r.get('lastRunStatus') for r in rows);print(dict(c))"

# Profile DMOs should be populated:
for t in ssot__Individual__dlm ssot__Account__dlm ssot__Lead__dlm ssot__ContactPointEmail__dlm; do
  sf api request rest "/services/data/v64.0/ssot/query" -o qbrix_sdo --method POST \
    --body "{\"sql\": \"SELECT COUNT(*) FROM $t\"}" 2>/dev/null \
    | python3 -c "import json,sys;print('$t',list(json.load(sys.stdin)['data'][0].values())[0])"
done
```

#### FINAL RESULT (2026-07-05)
- **Streams:** 75/75 run (73 SUCCESS, 2 PENDING finishing) — **0 remain NONE**.
- **Record counts match CRM source exactly:** Account 91, Contact 144, Lead 377, Opportunity 685, Case 180, EmailMessage 46. (CaseHistory2 = 9,467 — history rows, expected high.)
- **Profile DMOs:** Individual 521, Account 91, Lead 377, ContactPointEmail 521, ContactPointPhone 612, ContactPointAddress 612. (Individual 521 = Contact 144 + Lead 377, both map to Individual.)

**Escalation:** none needed — completed end-to-end via browser automation. The only user-dependency risk (browser auth) was solved with the `sf org open --url-only` frontdoor trick, which is now the documented standard for all future UI steps.

---

### Phase 2 — Verify & repair Contact Point mappings ✅ COMPLETE 2026-07-05 (no repair needed)

**Objective:** Ensure `ssot__ContactPointEmail__dlm` / `ssot__ContactPointPhone__dlm` populate — required so IR has email/phone match keys. (Audit found 225 rows in the ContactPointEmail DLO but 0 in the DMO and no mapping surfaced.)

**Status:** DONE, fully self-served (Tier 2 only). **The audit's alarm was a false positive** — the contact-point DMOs populated automatically the moment Phase 1 ran, and the mappings were ACTIVE all along. No mapping needed to be created.

#### KEY FINDING — the audit checked the wrong source DLO

The audit looked for a mapping `ContactPointEmail_Home__dll → ssot__ContactPointEmail__dlm`, found none, and concluded the mapping was broken. **That is not the DMO's source.** The ContactPointEmail DMO is fed by the **Contact and Lead** streams, via two ACTIVE mappings:

| Source DLO | → Target DMO | Status | Key field pairs |
|---|---|---|---|
| `Contact_Home__dll` | `ssot__ContactPointEmail__dlm` | ACTIVE | `Email__c → ssot__EmailAddress__c`, `KQ_Id__c → KQ_PartyId__c` (11 pairs) |
| `Lead_Home__dll` | `ssot__ContactPointEmail__dlm` | ACTIVE | `Email__c → ssot__EmailAddress__c`, `KQ_Id__c → KQ_PartyId__c` (9 pairs) |

The math confirms it: **ContactPointEmail = 521 = 144 Contacts + 377 Leads.** The standalone `ContactPointEmail_Home` stream is NOT the DMO source; querying its mapping returns `Object Source Target Map not found`, which is expected and harmless.

#### VERIFICATION RESULT (2026-07-05)

| DMO | Rows | Match-key non-null | Sample |
|---|---|---|---|
| `ssot__ContactPointEmail__dlm` | 521 | **521** `ssot__EmailAddress__c` | `bowens@example.com` |
| `ssot__ContactPointPhone__dlm` | 612 | **612** `ssot__TelephoneNumber__c` / **468** `ssot__FormattedE164PhoneNumber__c` |  |
| `ssot__ContactPointAddress__dlm` | 612 | — |  |
| `ssot__Individual__dlm` | 521 | | |
| `ssot__Party__dlm` | 377 | | |

#### EXACT STEPS (reproducible)
```bash
# 1. Confirm DMOs populated with non-null match keys
sf api request rest "/services/data/v64.0/ssot/query" -o qbrix_sdo --method POST \
  --body '{"sql": "SELECT COUNT(*) FROM ssot__ContactPointEmail__dlm WHERE ssot__EmailAddress__c IS NOT NULL"}'

# 2. Find the ACTUAL source DLO(s) feeding the DMO — check Contact/Lead, NOT ContactPoint*_Home
sf data360 dmo mapping-list -o qbrix_sdo --source Contact_Home__dll --target ssot__ContactPointEmail__dlm --json
sf data360 dmo mapping-list -o qbrix_sdo --source Lead_Home__dll    --target ssot__ContactPointEmail__dlm --json
```

> **⚠️ Carry-forward to Phase 3 — CORRECTED after execution:** I initially recommended matching phone on `ssot__TelephoneNumber__c` (612/612 populated) over `ssot__FormattedE164PhoneNumber__c` (468/612). **The platform overruled this** — a match rule on `ssot__TelephoneNumber__c` returns `INVALID_INPUT: Match method type 'EXACT_NORMALIZED' is not allowed to use for the field`. Phone matching is only permitted on the E164-normalized field. So Phase 3 uses `ssot__FormattedE164PhoneNumber__c`; the ~144 non-E164 phones still resolve via the email rule. The email rule on `ssot__EmailAddress__c` is safe (521/521).

**Escalation:** none needed — verification only, no changes made.

---

### Phase 3 — Complete Identity Resolution ✅ COMPLETE 2026-07-05

**Objective:** Turn ruleset `IND1` (`1irKa0000008Pw0IAE`) from an empty `NEW` shell into a published, running ruleset that produces unified profiles.

**Status:** DONE, fully self-served (Tier 2 REST only). Ruleset `NEW → PUBLISHED`, job `SUCCESS`, **521 source Individuals → 501 unified profiles (20 duplicates consolidated)** — proof the match rules actually merge, not just pass through.

#### EXACT STEPS (proven — reproducible)

**Step 1 — GET current ruleset state** (confirm it's `NEW` with empty `matchRules`; note the pre-existing reconciliation rules so the PATCH preserves them):
```bash
sf api request rest "/services/data/v66.0/ssot/identity-resolutions/1irKa0000008Pw0IAE" -o qbrix_sdo
```

**Step 2 — Write the PATCH body to a file** (avoids shell-escaping hell). Two match rules, `doesRunAutomatically: true`, and all 4 reconciliation rules the ruleset already had:
```json
{
  "label": "Individual Identity Resolution",
  "description": "Identity Resolution Ruleset for Individual Objects - email and phone matching",
  "doesRunAutomatically": true,
  "matchRules": [
    {"label": "Exact Email", "criteria": [{"entityName": "ssot__ContactPointEmail__dlm", "fieldName": "ssot__EmailAddress__c", "matchMethodType": "exactnormalized", "caseSensitiveMatch": false, "shouldMatchOnBlank": false}]},
    {"label": "Exact Phone", "criteria": [{"entityName": "ssot__ContactPointPhone__dlm", "fieldName": "ssot__FormattedE164PhoneNumber__c", "matchMethodType": "exactnormalized", "caseSensitiveMatch": false, "shouldMatchOnBlank": false}]}
  ],
  "reconciliationRules": [
    {"entityName": "ssot__Individual__dlm", "ruleType": "lastupdated", "shouldIgnoreEmptyValue": true, "sources": [], "fields": []},
    {"entityName": "ssot__ContactPointEmail__dlm", "ruleType": "lastupdated", "shouldIgnoreEmptyValue": true, "sources": [], "fields": []},
    {"entityName": "ssot__ContactPointPhone__dlm", "ruleType": "lastupdated", "shouldIgnoreEmptyValue": true, "sources": [], "fields": []},
    {"entityName": "ssot__ContactPointAddress__dlm", "ruleType": "lastupdated", "shouldIgnoreEmptyValue": true, "sources": [], "fields": []}
  ]
}
```

**Step 3 — PATCH the ruleset** (NOT PUT; body via `--body @file`, NOT `--file`; do NOT include `configurationType`):
```bash
sf api request rest "/services/data/v66.0/ssot/identity-resolutions/1irKa0000008Pw0IAE" \
  -o qbrix_sdo --method PATCH --body "@/tmp/ir_patch_ind1.json"
```
The PATCH **auto-publishes** — no separate publish call. Status goes `NEW → PUBLISHING → PUBLISHED`, and because `doesRunAutomatically: true`, the identity job starts immediately (`lastJobStatus: IN_PROGRESS`).

**Step 4 — Poll to completion, then verify** (job took ~1 min to populate profiles here):
```bash
# Ruleset + job status → expect PUBLISHED + SUCCESS
sf api request rest "/services/data/v66.0/ssot/identity-resolutions/1irKa0000008Pw0IAE" -o qbrix_sdo \
  | python3 -c "import json,sys;d=json.load(sys.stdin);print(d.get('rulesetStatus'),d.get('lastJobStatus'))"

# Unified profiles → expect > 0
for t in UnifiedssotIndividualInd1__dlm UnifiedssotContactPointEmailInd1__dlm \
         UnifiedssotContactPointPhoneInd1__dlm UnifiedssotContactPointAddressInd1__dlm; do
  sf api request rest "/services/data/v64.0/ssot/query" -o qbrix_sdo --method POST \
    --body "{\"sql\": \"SELECT COUNT(*) FROM $t\"}" \
    | python3 -c "import json,sys;print('$t',list(json.load(sys.stdin)['data'][0].values())[0])"
done
```

#### FINAL RESULT (2026-07-05)
| Metric | Value |
|---|---|
| `rulesetStatus` | **PUBLISHED** |
| `lastJobStatus` | **SUCCESS** |
| `UnifiedssotIndividualInd1__dlm` | **501** (from 521 source → 20 dups merged) |
| `UnifiedssotContactPointEmailInd1__dlm` | 501 |
| `UnifiedssotContactPointPhoneInd1__dlm` | 521 |
| `UnifiedssotContactPointAddressInd1__dlm` | 520 |

#### GOTCHAS HIT (both cost one retry each — now documented)
1. **`--file` flag rejected** → `Error: No 'mode' found in 'body' entry`. Use `--body "@/path/file.json"`, NOT `--file`, for a raw JSON request body with `sf api request rest`.
2. **`exactnormalized` rejected on `ssot__TelephoneNumber__c`** → `INVALID_INPUT: Match method type 'EXACT_NORMALIZED' is not allowed to use for the field`. Phone match rules are **only allowed on `ssot__FormattedE164PhoneNumber__c`**, regardless of which phone field has more data. This is platform-enforced — use E164 for phone matching, always.

**Escalation:** none needed — completed end-to-end via REST.

**Dependency:** required Phase 1 (profiles) + Phase 2 (contact points) — both done first. ✅

---

<details>
<summary>Original Phase 3 plan (for reference)</summary>

**My method:**
1. Tier 2 (REST, NOT the CLI — CLI has the `${suffix}` bug per `guides/data-cloud/data-cloud.md`): PATCH the ruleset to add match rules. **PATCH must omit `configurationType`.**
   ```bash
   sf api request rest "/services/data/v66.0/ssot/identity-resolutions/1irKa0000008Pw0IAE" \
     -o qbrix_sdo --method PATCH --body '{
       "label": "Individual Identity Resolution",
       "doesRunAutomatically": true,
       "matchRules": [
         {"label":"Exact Email","criteria":[{"entityName":"ssot__ContactPointEmail__dlm","fieldName":"ssot__EmailAddress__c","matchMethodType":"exactnormalized","caseSensitiveMatch":false,"shouldMatchOnBlank":false}]},
         {"label":"Exact Phone","criteria":[{"entityName":"ssot__ContactPointPhone__dlm","fieldName":"ssot__FormattedE164PhoneNumber__c","matchMethodType":"exactnormalized","caseSensitiveMatch":false,"shouldMatchOnBlank":false}]}
       ],
       "reconciliationRules":[{"entityName":"ssot__Individual__dlm","ruleType":"lastupdated","shouldIgnoreEmptyValue":true,"sources":[],"fields":[]}]
     }'
   ```
2. Tier 2: run it — `sf data360 identity-resolution run -o qbrix_sdo --name "Individual Identity Resolution"` (or by ID). It's async.
3. If REST PATCH fails twice → Tier 4 research (Slack `#help-*`, docs) → then Tier 3 browser (Data Cloud → Identity Resolution → edit ruleset → add match rules → Save/Publish).

**Verification:** ruleset `rulesetStatus` → `PUBLISHED`, `lastJobStatus` → `SUCCESS`; unified profiles > 0:
```bash
sf api request rest "/services/data/v64.0/ssot/query" -o qbrix_sdo --method POST \
  --body '{"sql": "SELECT COUNT(*) FROM UnifiedssotIndividualInd1__dlm"}'   # expect > 0
```

**Escalation:** last resort only if both REST and UI paths fail.

**Dependency:** requires Phase 1 (profiles) + Phase 2 (contact points) done first.

</details>

---

### Phase 4 — Build a proof segment (prove the instance is segment-ready) ✅ COMPLETE 2026-07-05

**Objective:** Create + publish at least one segment on a populated PROFILE DMO, proving segments can be built and counted. (Not the final demo segments — a readiness proof.)

**Status:** DONE, fully self-served (Tier 2 CLI, with Tier 4 research to find the right payload). Segment `High_Value_Accounts` created, `ACTIVE`, **40 members** (Accounts with annual revenue > $10M — matches the CRM exactly: 40 of 91). This proves segments can be built, populated, and counted on the Q-Brix'd instance.

#### EXACT STEPS (proven — reproducible)

**Step 1 — Discover materialized columns + pick a threshold that yields a non-trivial count:**
```bash
# Real columns (NOT the full DMO schema — only materialized ones are queryable):
sf data360 query sql -o qbrix_sdo --sql 'SELECT * FROM "ssot__Account__dlm" LIMIT 1'
# Threshold sweep so the segment isn't all-or-nothing:
for thr in 0 1000000 10000000 50000000; do
  sf api request rest "/services/data/v64.0/ssot/query" -o qbrix_sdo --method POST \
    --body "{\"sql\": \"SELECT COUNT(*) FROM ssot__Account__dlm WHERE ssot__AnnualRevenueAmount__c > $thr\"}"
done   # → >10M gives 40/91, a clean proof segment
```

**Step 2 — Write the segment JSON. THE CRITICAL RULE: use FULLY-QUALIFIED table names in the SQL, never a table alias:**
```json
{
  "displayName": "High Value Accounts",
  "developerName": "High_Value_Accounts",
  "description": "Accounts with annual revenue over $10M - readiness proof segment",
  "segmentType": "Dbt",
  "includeDbt": {
    "models": {
      "models": [
        {
          "name": "HighValueAccounts",
          "sql": "SELECT ssot__Account__dlm.ssot__Id__c, ssot__Account__dlm.KQ_Id__c FROM ssot__Account__dlm WHERE ssot__Account__dlm.ssot__AnnualRevenueAmount__c > 10000000"
        }
      ]
    }
  }
}
```

**Step 3 — Create, wait for ACTIVE, then publish:**
```bash
sf data360 segment create -o qbrix_sdo -f /tmp/segment_hva.json --api-version 64.0   # → "Created successfully."
# Segment starts in PROCESSING (~30s) — must reach ACTIVE before publish:
sf data360 segment list -o qbrix_sdo --json   # poll until segmentStatus=ACTIVE
sf data360 segment publish -o qbrix_sdo --name High_Value_Accounts   # → "Segment publish started."
# Member count resolves within ~20s even while publishStatus shows PUBLISHING:
sf data360 segment list -o qbrix_sdo --json    # read lastSegmentMemberCount → 40
```

#### THE KEY DISCOVERY — "Need api name of DMO" is caused by SQL table aliases

The guide's original template used a table alias (`FROM ssot__Account__dlm a ... SELECT a.ssot__Id__c`). The create call kept failing with `Error - Need api name of DMO`. **The server extracts the segment's target DMO by parsing the fully-qualified table name out of the SELECT — an alias defeats that parser.** Chasing it, I added `segmentOnApiName` and `dataSpace` fields (from the GET-response shape) — both were red herrings (`dataSpace` even threw `Unrecognized field`). The real fix came from the CLI plugin's own test fixture (`.../test/workshop/definitions/highly-engaged-low-feedback-segment.json`), which uses only the base fields and **fully-qualified names** (`ssot__Individual__dlm.ssot__Id__c`). Rewriting the SQL that way → `Created successfully` on the first try.

> **How I found it (Tier 4 research path, for reproducibility):** `sf data360 segment create` is a thin passthrough (`endpoint = '/segments'`, source: `~/.sf-community-tools/datacloud/sf-cli-plugin-data360/lib/commands/data360/segment/create.js`) — so the payload contract is 100% the server's. The authoritative working shape is the plugin's shipped test fixture under `test/workshop/definitions/`. When a data360 payload is rejected, read that folder's fixtures rather than guessing fields.

#### GOTCHAS HIT
1. **`Need api name of DMO`** → SQL used a table alias. Use fully-qualified `DMO.column` names, no alias. (root cause)
2. **`Unrecognized field "dataSpace"`** → don't add `dataSpace`/`segmentOnApiName` to the CREATE body; those appear only in the GET response. Base fields only.
3. **`Illegal Segment state: PROCESSING. Segment must be in ACTIVE state for publish`** → after create, poll `segmentStatus` until `ACTIVE` (~30s) before calling publish. Not an error, just timing.

#### FINAL RESULT (2026-07-05) — TWO segments, both DMO types proven
| Segment | onDmo | Filter | Members |
|---|---|---|---|
| `High_Value_Accounts` | `ssot__Account__dlm` | `ssot__AnnualRevenueAmount__c > 10000000` | **40** (of 91) |
| `Executive_Decision_Makers` | `ssot__Individual__dlm` | `ssot__TitleName__c LIKE '%CEO%'/'%CFO%'/'%VP%'/'%President%'/'%Owner%'/'%Chief%'` | **60** (of 521) |

Both `ACTIVE`. The Individual segment additionally proves **`LIKE` + multi-`OR` filters** work (not just numeric comparisons), and Individual is the demo-relevant DMO for MC activation (Phase 5).

> **Segment lifecycle observed:** `PROCESSING → COUNTING → ACTIVE` (~30-45s). Publish requires `ACTIVE`; `lastSegmentMemberCount` resolves within ~15-20s of publish even while `publishStatus` shows `PUBLISHING`. Individual columns are name/title/demographic only — no revenue/score field on the profile DMO, so title-based filtering is the natural individual-level segment axis.

**Escalation:** none needed — completed via CLI + repo-local research (no browser, no user).

**Dependency:** Phase 1 (Account DMO populated). Segment on `ssot__Account__dlm` works after Phase 1 alone; unified-profile segments (Phase 3) also now available.

---

### Phase 5 — Create the Marketing Cloud activation target

**Objective:** Establish the DC → MC activation destination so segments can be activated (the "activatable" half of the end state).

**My method:**
1. **Known constraint:** per `SKILLS.md` and `guides/data-cloud/data-cloud-to-marketing-cloud.md`, the **MC activation target must be created via UI** — API-created targets are broken. So this is a **Tier 3 browser step by design**, not a fallback.
   - Requires MC Connect / OAuth handshake between the org and the MCE business unit first — verify the connector state, then create the target in Data Cloud Setup → (Marketing / MC Engagement).
2. Tier 2 afterward: confirm with `sf data360 activation-target list -o qbrix_sdo` (should go from 0 → 1).
3. Prereq check: MC API creds in `config/.env` current, and the MCE BU identified (both currently "TBD" in CLAUDE.md — I'll resolve during this phase).

**Verification:** `sf data360 activation-target list` shows the MC target; a test `activation create` against the Phase 4 segment succeeds.

**Escalation (genuine possibility here):** MC Connect OAuth may require credentials/permissions only the user controls. If the browser handshake hits an auth wall I can't pass, this is a legitimate last-resort hand-off — I'll report exactly where it stopped.

---

### Phase 6 — Final verification: "is it demo-ready?"

**Objective:** Confirm the end state — a Data Cloud instance where segments can be built and activated.

**Readiness checklist:**
- [ ] Profile DMOs populated: `ssot__Individual__dlm` > 0, `ssot__Account__dlm` > 0, `ssot__Lead__dlm` > 0
- [ ] Contact points populated: `ssot__ContactPointEmail__dlm` > 0
- [ ] Identity Resolution PUBLISHED, unified profiles > 0
- [ ] At least one segment published with member count > 0
- [ ] MC activation target exists (`activation-target list` = 1)
- [ ] A test activation created successfully

**My method:** Tier 2 — re-run `diagnose-org.mjs --json` + the count queries; compare to Phase 0 baseline. Screenshot the segment + activation target in UI for the record.

---

## Logging & knowledge capture

As I execute, per CLAUDE.md rules:
- Whenever a step succeeds via a fallback tier (esp. browser), I add a row to the relevant `setup-guides/` troubleshooting table and note the reliable path.
- I update `docs/workstreams/qbrix-audit.md` after each phase and update the "TBD" fields in `CLAUDE.md` (Data Space, MC BU, MC activation target, IR) as they're resolved.
- I prompt for a commit + push after meaningful progress.

## Execution order summary

```
Phase 0  Baseline snapshot                    (read-only)
Phase 1  Run 26 CRM streams   ⭐ browser        → profiles land
Phase 2  Verify/repair contact-point mappings  → email/phone in DMOs
Phase 3  Complete Identity Resolution (REST)   → unified profiles
Phase 4  Build + publish proof segment         → segment-ready proven
Phase 5  Create MC activation target (UI)      → activatable
Phase 6  Final readiness verification          → demo-ready ✅
```

**The only phases with a realistic user hand-off are Phase 1 (if browser can't reach Setup) and Phase 5 (if MC OAuth needs user-held credentials). Everything else I complete end-to-end myself.**

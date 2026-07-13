# Reference: SSOT / IR / Segment / CI / Activation Payload Gotchas

> **ZONE 2 (reference).** A quick-lookup distillation of the payload-shape and API-surface gotchas
> that recur across the Data Cloud (`ssot`) REST API — the same regardless of org. The step-by-step
> procedure and full context live in the `guides/data-cloud/` guides; this is the "why did my
> payload get rejected" cheat sheet. No org-state here (no IDs/counts/status).

---

## Universal: how to send a raw JSON body

`sf api request rest` — use **`--body "@/path/file.json"`**, NOT `--file`.
`--file` errors with `No 'mode' found in 'body' entry` (it expects a full request-definition
wrapper). Writing the body to a file and passing `--body "@file"` avoids all shell-escaping pain
with big match-rule / activation payloads. This applies to **every** SSOT POST/PATCH below.

The REST `/ssot/query` POST endpoint (`{"sql": "..."}`) does **not** need quotes around table
names; the `sf data360 query sql` CLI **does** need double-quotes. Both accept standard SQL.

---

## Identity Resolution (`/ssot/identity-resolutions`)

| Gotcha | Rule |
|--------|------|
| CLI create is broken | **Do NOT** use `sf data360 identity-resolution create` — it writes `${suffix}` literally into the rulesetId. Use the REST POST. |
| POST vs PATCH | `configurationType` is valid **only in POST**. Including it in a PATCH throws `Unrecognized field`. |
| Update verb | Use **PATCH**, not PUT — PUT returns `METHOD_NOT_ALLOWED`. |
| GET by name fails | GET must use the `1ir…` record **ID**, not the label. |
| PATCH auto-publishes | On a `NEW` ruleset, adding match rules via PATCH flips `NEW → PUBLISHING → PUBLISHED` with no separate publish call (and starts the job if `doesRunAutomatically: true`). |
| Phone matching | Phone match rules work **only** on `ssot__FormattedE164PhoneNumber__c`. Other phone fields fail with `Match method type 'EXACT_NORMALIZED' is not allowed to use for the field`, even if better-populated. |
| Prereq | Needs ContactPointEmail/Phone/Address mapped with `PartyId` → Individual. No contact-point data → skip IR (segments still work on non-unified DMOs). |
| Ships pre-created, unconfigured | DC provisioning creates a **default Individual IR ruleset already present** but in `status: NEW` with `matchRules: []` — it has never run and yields **0 unified profiles** until you PATCH match rules onto it. "A ruleset exists" is **not** proof IR is configured (same false-positive class as "a package exists → the app is set up"). Confirm real state via GET: check `status` (want `PUBLISHED`) and non-empty `matchRules`, not mere existence. |

Full guide: `guides/data-cloud/identity-resolution.md`.

---

## Data Lake Objects (`/ssot/data-lake-objects`) — the reliable "did my streams deploy?" signal

| Gotcha | Rule |
|--------|------|
| Stream list is stale post-deploy | Right after a data-stream deploy (e.g. an MCE/SFMC starter bundle), `sf data360 data-stream list` and the SSOT `/data-streams` REST list are **stale** — they can still report the pre-deploy count, and return **`connectorType: null`** for every row. Do **not** gate "did it deploy?" on the stream list. |
| DLO existence is the truth | The reliable done-signal is that the connector's **Data Lake Objects exist** — e.g. `sfmc_*__dll` for the SFMC/MCE connector. Enumerate `/ssot/data-lake-objects` and check for the expected DLO names. |
| Must paginate | `/ssot/data-lake-objects` returns only ~18–20 rows/page and **ignores a large `limit`**. You **must** follow the response's **`nextPageUrl`** to the end — a single call sees only the first page and will under-count. Loop `nextPageUrl` until it's absent, collect names, then filter. |

Full guide: `guides/marketing-cloud/mce-plus-setup.md` (Step 5a verification).

---

## Segments (`sf data360 segment` / `/ssot/segments`)

| Gotcha | Rule |
|--------|------|
| No table aliases | Use **fully-qualified** `DMO.column` in SQL. `FROM ssot__Account__dlm a ... a.ssot__Id__c` fails with `Need api name of DMO` — the server parses the target DMO out of the qualified name. #1 create failure. |
| Key Qualifier required | SELECT must include `KQ_Id__c` alongside the primary key `ssot__Id__c`. |
| Standard DMOs only | Only PROFILE-category DMOs with `isSegmentable: true` (`ssot__Account__dlm`, `ssot__Individual__dlm`). Custom DMOs → `Object not found`. |
| No JOINs / no subqueries | Segment SQL references the single `segmentOn` DMO only. (JOINs *are* allowed in Calculated Insights — not here.) |
| CREATE body is minimal | Do **not** add `dataSpace` or `segmentOnApiName` to the create body — they appear only in the GET response; adding them throws `Unrecognized field`. |
| API version | Pass `--api-version 64.0` on create — some versions fail without it. |
| PROCESSING timing | After create the segment is `PROCESSING` ~30s; `publish` fails with `Illegal Segment state: PROCESSING` until it flips to `ACTIVE`. Poll `segment list`, then publish. |

Full guide: `guides/data-cloud/data-cloud.md` (Step 6).

---

## Calculated Insights (`/ssot/calculated-insights`)

| Gotcha | Rule |
|--------|------|
| On-demand only via API | `publishScheduleInterval: "0"` is required. Scheduled CIs (`> 0`) can't be created via API — the schedule-start-date field name is undocumented/broken across v64–v66. |
| Alias suffix | All output-column aliases must end in `__c` (e.g. `AS visit_count__c`). |
| Name suffix | System auto-appends `__cio`; the CLI `run` command needs the full `<name>__cio`. |
| JOINs allowed | Unlike segments, CI expressions support JOINs. |
| Materialization lag | Results take 1–5 min after `run`; empty result = still processing, retry. |

Full guide: `guides/data-cloud/calculated-insights.md`.

---

## Activations / DC → MC (`/ssot/activations`, `ActivationTarget` sObject)

| Gotcha | Rule |
|--------|------|
| Target create API | Use the **sObject** API (`POST /sobjects/ActivationTarget`), NOT `/ssot/activation-targets` (which fails with `Required Marketing Cloud Connector Details are not present`). |
| Right config ID | `DataConConfigurationId` must be the **`7M4`** record (created during MC-connection setup), NOT the **`9cg`** MktDataConnection ID. Wrong one → target looks valid but activations fail with `Could not get activation target`. |
| Subject field name | The required field is `activationTargetSubjectConfig` (not `subjectConfig`/`subjects`). Reverse-engineer any field shape by creating one via UI, then GET `/ssot/activations/{name}`. |
| Read-only fields | `AudienceHistoryDmoName` / `AudienceLatestDmoName` auto-populate on first activation — don't set them at target creation. |
| Email via API | `contactPointsConfig` (email) is **silently stripped** on API create (GET shows `contactPoints: []`); `queryPath`/`fieldConfig` throw `Unrecognized field`. To include email in the DE, create the activation via the **UI**. |
| MC Connect ≠ MC Engagement | The `et4ae5` MC Connect package (CRM record sync) is a different product from the Data Cloud MC Engagement connector used for activation. |

Full guide: `guides/data-cloud/data-cloud-to-marketing-cloud.md`.

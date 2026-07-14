# Data Model — Target DMOs & Their Sources

> **Org-agnostic.** This is the *intended* Data Cloud data model for the DC + MCA + MCE+ stack: which
> DMOs we populate, and which sources (CRM/DC · MCA · MCE+) feed each one. **No org IDs, no row
> counts here** — live hydration status (which streams ran, current row counts) lives in
> `org-state/<alias>.md`, re-derived per the VERIFY block below. This file answers *"what is what"*;
> org-state answers *"what's loaded today."*

## How to read this

- **DMO** = the unified `ssot__*__dlm` object the demo queries/segments/activates on.
- **Source** = a **DLO** (`*__dll`) that maps INTO that DMO. One DMO usually has **many** sources —
  that is the point of Data Cloud (harmonize CRM + MCA + MCE+ into one object).
- **Product tag** tells you *where the data originates*, so you can say "this field came from the
  CRM" vs "from Marketing Cloud Engagement" in the demo:

  | Tag | Origin | Source DLO naming pattern |
  |---|---|---|
  | **CRM/DC** | Core CRM objects, pulled by Data Cloud | `*_Home__dll` (e.g. `Contact_Home__dll`), `*_c_Home__dll` for custom |
  | **MCA** | Marketing Cloud Advanced (on-core / MC-Next) | `MessagingEvents*__dll`, `MobileAppMessaging*__dll`, `MarketingIntelligence*__dll` |
  | **MCE+** | Marketing Cloud Engagement via the SFMC connector | `sfmc_*_<eid>__dll` (`<eid>` = the MC enterprise/BU id — org-specific) |

> **⚠️ Mapping ≠ data.** A source being *mapped* to a DMO does **not** mean rows have flowed. A DMO
> stays **empty** until its source **streams are run/hydrated**. This is the #1 source of "the model
> looks done but the DMO is empty" confusion — see the hydration note at the bottom.

## The map — sources → DMOs

```mermaid
flowchart LR
  subgraph CRM["🟦 CRM / DC  (*_Home__dll)"]
    ACC_H[Account_Home]
    CON_H[Contact_Home]
    LEAD_H[Lead_Home]
    PROS_H[Prospect_Home]
    EMLENG_H[EmailEngagement_c_Home]
    MSGENG_H[MessageEngagement_c_Home]
    WEBENG_H[WebsiteEngagement_c_Home]
    WA_H[WhatsAppEngagement_c_Home]
  end
  subgraph MCA["🟩 MCA  (on-core / MC-Next)"]
    MI_PROF[MarketingIntelligenceProfile]
    MI_ENG[MarketingIntelligenceEngagement]
    MI_OTH[MarketingIntelligenceOther]
    MOBAPP[MobileAppMessaging profile]
    ME_EMAIL[MessagingEventsEmail]
    ME_SMS[MessagingEventsSms]
    ME_RCS[MessagingEventsRCS]
    ME_WA[MessagingEventsWhatsApp]
  end
  subgraph MCE["🟨 MCE+  (sfmc_* connector)"]
    SUB[sfmc_subscriber]
    ENTPROF[sfmc_ent_profile_attribute]
    CPE_S[sfmc_contact_point_email]
    CPP_S[sfmc_contact_point_phone]
    CPA_S[sfmc_contact_point_app]
    EMAILENG_S[sfmc_email_engagement_*]
    SMS_S[sfmc_sms_*]
    PUSH_S[sfmc_push_*]
  end

  %% Individual (the profile hub)
  CON_H & LEAD_H & PROS_H --> IND[[Individual]]
  MI_PROF & MOBAPP --> IND
  SUB & ENTPROF --> IND

  %% Party identification (the key ring)
  MOBAPP --> PID[[PartyIdentification]]
  SUB & ENTPROF & CPA_S --> PID

  %% Contact points
  CON_H & LEAD_H & PROS_H --> CPE[[ContactPointEmail]]
  MI_OTH & CPE_S --> CPE
  ACC_H & CON_H & LEAD_H & PROS_H --> CPP[[ContactPointPhone]]
  CPP_S --> CPP
  ACC_H & CON_H & LEAD_H & PROS_H --> CPADDR[[ContactPointAddress]]
  MOBAPP & CPA_S --> CPAPP[[ContactPointApp]]

  %% Account
  ACC_H --> ACCT[[Account]]
  MI_PROF --> ACCT

  %% Engagement
  EMLENG_H --> EMLENG[[EmailEngagement]]
  MI_ENG & ME_EMAIL --> EMLENG
  EMAILENG_S --> EMLENG
  MSGENG_H & WA_H --> MSGENG[[MessageEngagement]]
  MI_ENG & ME_EMAIL & ME_SMS & ME_RCS & ME_WA --> MSGENG
  SMS_S --> MSGENG
  WEBENG_H --> WEBENG[[WebsiteEngagement]]
  MI_ENG --> WEBENG
  EMAILENG_S & SMS_S & PUSH_S --> TOPIC[[EngagementTopic]]

  classDef crm fill:#dbeafe,stroke:#3b82f6,color:#1e3a8a;
  classDef mca fill:#dcfce7,stroke:#22c55e,color:#14532d;
  classDef mce fill:#fef9c3,stroke:#eab308,color:#713f12;
  classDef dmo fill:#f3e8ff,stroke:#a855f7,color:#581c87,font-weight:bold;
  class ACC_H,CON_H,LEAD_H,PROS_H,EMLENG_H,MSGENG_H,WEBENG_H,WA_H crm;
  class MI_PROF,MI_ENG,MI_OTH,MOBAPP,ME_EMAIL,ME_SMS,ME_RCS,ME_WA mca;
  class SUB,ENTPROF,CPE_S,CPP_S,CPA_S,EMAILENG_S,SMS_S,PUSH_S mce;
  class IND,PID,CPE,CPP,CPADDR,CPAPP,ACCT,EMLENG,MSGENG,WEBENG,TOPIC dmo;
```

## The matrix — which product feeds which DMO

> ✓ = at least one source DLO from that product is mapped into the DMO. This is the durable design;
> for **row counts and which sources have actually been hydrated**, see `org-state/<alias>.md`.

| DMO (`ssot__*__dlm`) | Role in demo | CRM/DC | MCA | MCE+ | Notes on "what is what" |
|---|---|:--:|:--:|:--:|---|
| **Individual** | The person / profile hub | ✓ | ✓ | ✓ | CRM Contact/Lead/Prospect + MCA profile + MCE+ subscriber all resolve to one person here. The IDR target. |
| **PartyIdentification** | Key ring (subscriber key ↔ device ↔ party) | | ✓ | ✓ | Holds the cross-system IDs. Feeds identity resolution. |
| **ContactPointEmail** | Email address of a person | ✓ | ✓ | ✓ | CRM email + MCE+ subscriber email + MCA. Send/consent target. |
| **ContactPointPhone** | Phone / mobile number | ✓ | | ✓ | CRM phone + MCE+ SMS subscriber. |
| **ContactPointAddress** | Postal address | ✓ | | | **CRM-only** (Account/Contact/Lead/Prospect). Empty until CRM `_Home` streams run. |
| **ContactPointApp** | Mobile-app / device endpoint | | ✓ | ✓ | Push targeting. MCA mobile profile + MCE+ push app. |
| **Account** | Company / household | ✓ | ✓ | | CRM Account + MCA intelligence. B2B pivot. |
| **EmailEngagement** | Email opens/clicks/bounces/sends | ✓ | ✓ | ✓ | Richest cross-product engagement DMO — CRM + MCA MessagingEvents + all MCE+ `sfmc_email_engagement_*`. |
| **MessageEngagement** | Cross-channel messaging (email/SMS/RCS/WhatsApp) | ✓ | ✓ | ✓ | The multi-channel engagement story. MCA MessagingEvents (all channels) + MCE+ SMS + CRM. |
| **WebsiteEngagement** | Web / behavioral events | ✓ | ✓ | | CRM web events + MCA intelligence. |
| **EngagementTopic** | Topic/subject dimension for engagement | | | ✓ | MCE+ email/SMS/push tracking dimension. |

## Extending the model (the "plug in a new data point later" workflow)

When a new data point needs to flow into the demo:

1. **Find (or create) the DLO** that carries it (`sf api request rest /services/data/v<v>/ssot/data-lake-objects`).
2. **Decide the target DMO** from the matrix above (or add a new DMO row if it's a new entity).
3. **Map it:** `sf data360 dmo mapping-create --source <DLO>__dll --target ssot__<DMO>__dlm`
   (or `dmo map-to-canonical` for auto-matching a full DLO into a canonical DMO).
4. **Hydrate** the DLO's stream (see below), then **re-verify** the DMO count.
5. **Add a row** to the matrix here (design) and record the count in `org-state/<alias>.md` (state).

That is the whole loop — the model is discoverable because every DMO's sources are queryable, and
extending it is a one-line `mapping-create` + a one-row edit here.

## VERIFY — re-derive this map against a live org

```bash
# 1. List all DMOs
sf data360 dmo list -o <alias>

# 2. For a given DMO, list every source DLO mapped into it (+ field-level mappings)
sf api request rest \
  "/services/data/v64.0/ssot/data-model-object-mappings?dmoDeveloperName=ssot__Individual__dlm" \
  -o <alias>
#   → objectSourceTargetMaps[].sourceEntityDeveloperName = the source DLO
#   → objectSourceTargetMaps[].fieldMappings[]           = field-level source→target

# 3. Confirm a DMO actually has rows (mapping ≠ data)
sf data360 query sql --sql 'SELECT COUNT(*) FROM "ssot__Individual__dlm"' -o <alias>
```

> **Gotcha:** the object-mappings endpoint requires a `dmoDeveloperName` (or source) filter — an
> unfiltered call returns `INVALID_INPUT`. Iterating all 50 DMOs via the `sf` CLI in a shell loop is
> slow (CLI cold-start per call); fetch the handful of demo DMOs in **parallel** background calls
> instead of a serial loop.

## Hydration — why a mapped DMO can still be empty

A DMO fills only when its **source streams run**. The three stream types hydrate differently — this
is the crux of "run them all before building the graph/IDR":

| Source type | Example | Hydrates by | Manually runnable? |
|---|---|---|---|
| **CRM/DC pull** | `Account_Home`, `Contact_Home` | On-demand pull from CRM | ✅ **Yes — has a Run button.** This is the real "run them all" work. |
| **MCA push** | `MessagingEvents*`, IngestApi/streaming | App-runtime events only | ❌ No Run button — fills from live app usage (or seed via Ingestion API). |
| **MCE+ connector** | `sfmc_*` | Connector initial sync on deploy | ⚠️ Re-sync pulls only what exists in the MC BU; empties are usually source-empty. |

**Consequence for the model:** DMOs fed *only* by CRM pull streams (e.g. `ContactPointAddress`,
`Account`) stay at **0 rows until those `_Home` streams are run**, even though the mappings exist.
Run the CRM pull streams *first*, verify counts climb, *then* build IDR/Data Graph — never build
identity on empty DMOs (empty DMOs → 0 unified profiles, and publishing IDR against a
not-yet-populated model risks minting parallel unified objects).

---

**Related:** `guides/data-cloud/data-cloud.md` (stream setup), `guides/data-cloud/identity-resolution.md`
(IDR — build *after* hydration), `guides/MASTER-SETUP.md` (cross-product order).

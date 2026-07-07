# Reference — Reusable Knowledge (org-agnostic, non-linear)

> **ZONE 2 of 4.** Schemas, payload gotchas, API surfaces, troubleshooting tables,
> architecture, cached official docs. Not a linear procedure — look things up here.

## The rule for this zone

Reference is org-agnostic like `guides/**`, with **one narrow allowance**: an *example*
ID may appear **only if** it is (a) under a "reference org — yours will differ" note, and
(b) paired with a **discovery recipe** ("how to find yours"). A naked tenant/record ID with
no discovery recipe is a defect — that is exactly how "501 profiles" became inherited truth.

No live status, no counts, no ✅. Those are org-state.

## Contents

| File | What it holds |
|---|---|
| `architecture.md` | System architecture, endpoint map |
| `mc-api-access.md` | Marketing Cloud REST/SOAP auth + key-ID discovery (the **gold-standard template**) |
| `mc-journey-api.md` | Journey Builder API reference |
| `mc-email-and-content-api.md` | Email/Content Builder API reference |
| `ssot-schema-gotchas.md` | Shared SSOT / IR / Data-Graph / segment payload gotchas |
| `browser-automation-tips.md` | Frontdoor trick, a11y navigation, known dead-end URLs |
| `dmo-column-reference.md` | Materialized DMO column reference |
| `data-cloud-mc-connector-notes.md` | DC ↔ MC connector notes (MC Connect vs MC Engagement, connector setup) |
| `mca-official-guide-reference.md` | Distilled reference of the official Spring '26 MCA setup guide |
| `salesforce-docs-cache/` | Mirrored official Salesforce docs (org-agnostic) |
| `deployable-metadata.md` | Pointer + notes for `force-app/` deployable Data Cloud metadata |

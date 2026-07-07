# Archive — Historical (frozen, quarantined, never current)

> **ZONE 4 of 4.** Nothing in here is current truth. Everything is frozen state for an
> org that has expired or a run that is superseded. Kept for reference, never for reuse-as-is.

## Why this zone exists

The project's core failure was that a guide written against `phil_master_sdo` carried
"✅ COMPLETE / 2,126 profiles" claims that a later agent **inherited as truth** for a
different org. This zone quarantines that history so it can never again be mistaken for
current state — **without deleting the hard-won knowledge inside it.**

## Three-layer quarantine signal (all required)

Because a top-of-file banner is invisible to greps and partial reads, every archived
file carries **three** independent signals:

1. **Path** — it lives under `archive/<alias>/`.
2. **Filename marker** — the file name ends in `.EXPIRED.md` (or `.SUPERSEDED.md`).
3. **Banner** — the mandatory first line (below).

## Mandatory banner (first line of every archived file)

```
> ⚠️ HISTORICAL — org <alias> (EXPIRED <date>). NOT current truth. Procedure has moved to guides/**; this file is frozen state kept for reference only. Do NOT copy IDs, counts, or statuses from here.
```

## Rules

- **Never edit an archived file** except to add/repair the banner.
- **Never copy** an ID, count, or status from here into a guide or into a live org-state file.
- Durable *procedure* was harvested into `guides/**` **before** the file was archived — look there for the how-to.

## Contents

- `phil_master_sdo/` — everything true only for the expired reference org (Org `00Dg7000006SuqDEAS`, instance `storm-e3b3a339aa547e`, expired 2026-06-18).
- `qbrix_sdo/` — created only when `qbrix_sdo` expires.

# Org State — <ORG_ALIAS>

> **STATE LOG** — point-in-time facts for ONE org. NOT procedure. NOT current truth for any other org.
> How-to lives in `guides/**`. This file only records what THIS org's run produced.
> Re-derive any value with the relevant guide's VERIFY block before trusting it.
> Archive to `archive/<ORG_ALIAS>/org-state.EXPIRED.md` when the org expires.

| Field | Value |
|---|---|
| Alias | `<ORG_ALIAS>` |
| Org ID | `<00D...>` |
| Instance URL | `<https://...>` |
| Username | `<...>` |
| API version | `<67.0>` |
| SDO type | `<Q-Brix Demo Boost / manual / ...>` |
| Created | `<YYYY-MM-DD>` |
| Expires | `<YYYY-MM-DD or unknown>` |
| Status | `ACTIVE` / `EXPIRED` |
| Credentials | `config/.env` (gitignored) |

## Progress against guides

> Re-derive each row with the named guide's VERIFY block. This table is a snapshot, not authority.

| Guide (guides/**) | Last verified | Result (this org) |
|---|---|---|
| `data-cloud/data-cloud.md` — Step N | `<date>` | `<PUBLISHED; ruleset <ID>; count <N>>` |
| … | | |

## Key IDs (this org only — re-discover per each guide's discovery recipe)

| What | ID / value | How to re-derive |
|---|---|---|
| Data Space "default" | `<0vh...>` | `sf ... /ssot/data-spaces` |
| IR ruleset `<name>` | `<1ir...>` | `GET /ssot/identity-resolutions` |
| MC connection | `<1WM.../9cg...>` | see `guides/data-cloud/data-cloud-to-marketing-cloud.md` discovery |
| MC BU / MID | `<MID / name>` | `/platform/v1/tokenContext` |
| … | | |

## Open issues / carry-forward for THIS org

- [ ] `<blocker — link to the guide's Known Issues section>`

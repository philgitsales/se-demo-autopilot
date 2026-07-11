# Org State — Per-Org Run Logs (ephemeral, archivable)

> **ZONE 3 of 4.** One file per org+run: `org-state/<alias>.md`.
> This is the **only** place a live org's IDs, counts, status, and ✅ may live.
> It **references** guides by name; it **never** copies their steps.

## The rules

1. **Reference, don't duplicate.** The progress table names a guide + a VERIFY result. Never copy the guide's how-to here.
2. **Re-derive, don't inherit.** Every "Result" cell is produced by running the guide's VERIFY block against *this* org. Values are advisory; **the org is the source of truth.** A value in here older than the current session must be re-verified before you trust it.
3. **Archive-on-expiry.** When an org expires:
   - set `Status: EXPIRED` + the `Expires` date,
   - `git mv org-state/<alias>.md archive/<alias>/org-state.EXPIRED.md`,
   - prepend the DO-NOT-TRUST banner (see `archive/README.md`).
   Its knowledge survives; its authority ends.
4. **`config/.env` is the machine-readable source of the *current* org's credentials.** This file is the human/agent-readable companion. The current alias is also named in one line at the top of `CLAUDE.md`.

> **Where does a specific finding go, and when do you start a new file?** See
> `docs/how-to-log-findings.md`. Short version: audit results are org-state — they land in the
> tables below, not a new standalone audit doc.

## Files

- `_TEMPLATE.md` — copy this to start a new org's state log.
- `phil_new_claude_org_v1.md` — **the current org** (fresh SDO; see `docs/workstreams/fresh-sdo-launch.md`).
- `qbrix_sdo.md` — prior build org (Q-Brix Demo Boost SDO); kept authenticated as a reference, not current truth.

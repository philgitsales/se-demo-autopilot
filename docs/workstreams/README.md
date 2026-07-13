# Workstreams — What's In Progress

> Each file tracks ONE workstream (which guide, which step, what's done). Read the relevant one
> **before** starting work. This index says which is currently active.

## ▶ Active / next up

| Workstream | Status | Focus |
|---|---|---|
| [`fresh-sdo-launch.md`](fresh-sdo-launch.md) | **▶ IN PROGRESS** (Phase 0 + DC ingestion + all 3 MCE+ bundles done → next: MCA app enablement) | **Stand up a BRAND-NEW SDO** zero→demo via `guides/MASTER-SETUP.md`. This is the current forward path — *not* more `qbrix_sdo` work. |

## Paused / superseded (qbrix_sdo-specific — not the fresh-org path)

| Workstream | Status | Notes |
|---|---|---|
| [`mce-plus-setup.md`](mce-plus-setup.md) | Complete (required scope) | MCE+ Steps 1–7 done on `qbrix_sdo`. Two open items are that org's state (see `org-state/qbrix_sdo.md`): 0 MC data streams; identity-fragmentation. |
| [`qbrix-audit.md`](qbrix-audit.md) | Paused / superseded | Q-Brix baseline audit. The remaining "MC activation target" gap is `qbrix_sdo` state, not a fresh-SDO task. |
| [`mcp-install.md`](mcp-install.md) | Done | MCP servers installed. |

## How to read a tracker

A workstream tracker records *how a specific run went* — it is **not** durable procedure. The how-to
lives in `guides/**`; this org's concrete IDs/counts live in `org-state/<alias>.md`. When a workstream
completes, harvest its durable knowledge into `guides/**` + `reference/**`, record outcomes in
`org-state/`, then archive or delete the tracker. Do not follow an old tracker as a how-to.

# Run Q-Brix / Demo Boost Programmatically (CLI, not the UI)

> **What this does**: Documents the programmatic / CLI path to run a Q-Brix ("brix") or Demo Boost
> against an org, instead of clicking through the Q Home / Demo Boost UI. Use it to (re-)apply a brix
> that didn't take, script setup, or run headless.
>
> **This is org-agnostic procedure.** Concrete org results (which brix you ran, when, outcome) go in
> `org-state/<alias>.md`.
>
> **Sourcing note**: The mechanics below were confirmed from internal Q-Branch Slack (channel
> `#nextgendemos-dev-external`, framework owners) as of 2026-07. A couple of points are explicitly
> flagged as **inference / unconfirmed** — treat those as leads to verify, not fact. When in doubt,
> re-check against the QX docs linked at the bottom or read the brix repo directly.

---

## The model: Q-Brix is CumulusCI

Each brix is a **CumulusCI project** (a repo with `cumulusci.yml` + `sfdx-project.json`). Applying a
brix = running its CumulusCI flow against a connected org. The UI "Run" button is a layer on top of the
same flow.

**Where the brix live**: GitHub org `sfdc-qbranch-emu` (older refs: `sfdc-qbranch`). Naming convention
`QBrix-<level>-<cloud>-<name>` — e.g. `QBrix-6-SDO-DataCloud-PostSpin`, `Qbrix-6-SDO-DemoBoost`.
Access requires the IdentityIQ groups `GHEC_sfdc-qbranch-emu_Users` +
`GHEC_sfdc-qbranch-emu_NextGen-Extended-ReadOnly` (plus the "Q Partner – Brix Builder" role / Brix
Builder Trail).

---

## Canonical invocation

From inside a cloned brix repo:

```bash
# 1) Connect (or import) the target org into CumulusCI
cci org connect <org-alias> [--sandbox]      # OAuth connect
#   or reuse an existing sf CLI connection:
cci org import <org-alias> <cci-orgname>

# 2) Run the deploy flow
cci flow run deploy_qbrix --org <org-alias>
```

`deploy_qbrix` is the standard CumulusCI flow every brix exposes. Its shape (do **not** author this —
it ships with the framework; you only override if you know why):

```yaml
deploy_qbrix:
    group: Deployment
    steps:
        1:  { task: qbrix_installer_tracking }   # writes deployment tracking
        2:  { task: None }
        3:  { flow: dependencies }
        4:  { task: deploy }                      # deploys the brix metadata
        5:  { flow: post_qbrix_deploy }
        99: { task: qbrix_installer_tracking, options: { explicitexit: true } }
```

> If you override the flow, **retain** `qbrix_installer_tracking` at step 1 and at step 99 (with
> `explicitexit: true`) and `orgconfig_hydrate` — they wire dependency injection and tie child brix to
> the genesis brix for tracking. To skip the deploy step use `4: { task: None }`.

---

## The `qx` wrapper (higher-level CLI)

`qx` wraps `cci` and also connects orgs to both `cci` and `sf`:

```bash
qx org create --org dev      # creates a scratch/dev org AND runs deploy_qbrix in one step
```

There is also a **QX MCP toolkit** (`github.com/sfdc-qbranch-emu/qx_mcp`) for brix development,
bootstrapped via the QX installer. `cci` commands continue to work alongside `qx`.

---

## Demo Boost

**Demo Boost is itself a brix** (`Qbrix-6-SDO-DemoBoost`) — it deploys through the same
`cci flow run deploy_qbrix` path. Its steps include tasks/sub-flows like `enable_messaging_patch` and
`enable_enhanced_omni_channel`, many of which are **Robot Framework** browser automations (headless
Chrome) that click through Setup toggles with no metadata API.

- **In-org trigger**: Demo Boost runs **automatically the first time** a user visits **Q Home** (the Q
  Branch app home page). After that, it is re-triggered manually via an action button in the Q Home
  left-nav. Q Home stores whether it already ran so it won't auto-run again.
- **Programmatic trigger**: because it's a brix, run/re-run it via `cci flow run deploy_qbrix` from a
  clone of `Qbrix-6-SDO-DemoBoost` (or add it as a dependency in a genesis brix). This runs the same
  Robot automation.
- **⚠️ Inference / unconfirmed**: there is **no documented in-org headless API** (no sanctioned Apex
  invocable / REST / platform-event) to fire the Q-Home Demo Boost run. The `xdo__Demo_Boost_MQ__mdt`
  queue object exists but its programmatic entry point is **not documented** in reachable sources —
  treat "trigger Demo Boost via an in-org API" as unverified.

---

## Data Cloud enablement is deliberately async + opt-in (important)

The Data Cloud enablement brix is `QBrix-6-SDO-DataCloud-PostSpin`. Re-runnable the same way
(`cci flow run deploy_qbrix` from that repo, or deploy from Demo Store), **but**:

- SDO templates **cannot** ship with Data Cloud pre-enabled, and it is **not** run at post-spin — by
  design, for capacity control. **SEs opt in per-org.** So a fresh SDO can have DC *licensed* but not
  *enabled*, and that is expected, not a bug.
- Enabling DC **provisions a unique Data Cloud instance** tied to the core org — a **long asynchronous**
  operation (runs of many tens of minutes to a few hours have been reported; the queue can back up).
  The brix *initiates* enablement; it does not make it synchronous.
- **Consequence**: after running the DC brix, DC will not be ready immediately, and the in-org Demo
  Boost tracking log won't reflect the async enablement. **Verify with the `DataSpace` type test +
  `sf data360 data-stream list`** (see `qbrix-verify-provisioning.md`), not by watching the tracking
  objects.
- **Kicking off streams on deploy**: Demo Boost D360 data kits deploy but CRM data streams may not
  auto-refresh. To start them on deploy, the Connect API `POST /ssot/data-kits/{dataKitDevName}` with
  `forceNoRefresh=false` in the `DataStreamBundle` config has been recommended internally. *(Verify
  against current docs before relying on it.)*

---

## Verify a run actually started / finished

There is **no single sanctioned status API** confirmed in reachable sources. Use these, in order of
reliability:

1. **Feature reality (most reliable)** — the native-type + stream-existence tests in
   `guides/00-prerequisites/qbrix-verify-provisioning.md`. This proves the *result*, independent of any
   run log.
2. **The CumulusCI / Robot deploy log** — the live `cci flow run` output (`[InProgress]`, exit handler,
   test pass/fail lines) is the primary real-time status while a brix runs.
3. **The "QBrix Order" record** — SEs check its status in-org; note it can read `Completed` while still
   carrying error summaries, so read the errors, not just the status.
4. **In-org tracking objects** (`XDO_Tool_Tracking_Event__c`, `NXDO__Data_Tool_Status__c`) — the
   framework task `qbrix_installer_tracking` and the `XDO_Tool_TrackingEventSync` Apex Queueable
   populate this layer. **⚠️ Inference**: querying these to check status is *very likely* valid but was
   **not** explicitly documented as "the" status check — and async DC enablement bypasses it. Use for
   color, corroborate with (1).

---

## Hard-stop reminders

- If `cci`/`qx` isn't installed or you lack `sfdc-qbranch-emu` access, that's a **human step** — don't
  hunt for workarounds; request access (IdentityIQ groups above) or ask the operator to run it.
- If a brix run fails twice, **stop** (per `CLAUDE.md` Hard-Stop Rule) and read the deploy log / ask a
  human, rather than re-running a third time.

---

## Reference links (surfaced via internal Slack; pull directly)

- QX General Development Process: `https://qlabs-org.my.site.com/qverse/s/learn?name=QX-General-Development-Process`
- Brix Builder Trail: `https://qlabs.my.trailhead.com/content/developers/trails/brix-builder-certification`
- NXDO / Data Overview: `https://qlabs-org.my.site.com/qverse/s/learn?name=Data-Overview`

> **Best follow-up if you need the unconfirmed pieces nailed down**: with `codesearch` connected, search
> `repo:"sfdc-qbranch-emu"` for `qbrix_installer_tracking`, `XDO_Tool_TrackingEventSync`,
> `Demo_Boost_MQ`, and `Qbrix-6-SDO-DemoBoost/cumulusci.yml` to confirm the exact flow/task names and
> whether any in-org Demo Boost API exists.

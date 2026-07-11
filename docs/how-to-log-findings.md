# How to Log Findings (and When to Create a New Document)

> **Read this before you write anything down.** It tells you where each kind of finding goes,
> and — the question people get wrong — **when to create a new file vs. append to an existing one.**
> The default answer is almost always *append to an existing file*. New files are rare and need a
> reason. Getting this wrong is how stale, org-specific "facts" leak into the durable guides and get
> inherited as truth by a later chat — the exact failure this whole structure exists to prevent.

---

## First principle: chats forget, files remember

A new chat knows nothing about previous chats. Every fact the next agent will need must be written
into a **file**, in the **right zone**, or it is lost. "Logging" is not bookkeeping — it *is* the
handoff to the next session. If it isn't in a file, it didn't happen.

---

## The one question to ask about every finding: *how long will this stay true?*

That determines the zone. Sort every finding before you write it:

| If the finding is… | It is… | Write it in | Example |
|---|---|---|---|
| A concrete value for **one specific org** (ID, count, status, ✅/❌, "done"/"missing") | **org-state** | `org-state/<alias>.md` | "IR ruleset `1ir…` PUBLISHED, 501 unified profiles; no activation target" |
| A reusable **how-to / gotcha** true on *any* org | **procedure** | the relevant `guides/**` file (VERIFY note or Troubleshooting table) — **no IDs** | "The SFDC connector can't sync headless — trigger it via the browser" |
| A durable **schema / API / payload** fact | **reference** | `reference/**` (example IDs only if flagged "yours will differ" + a discovery recipe) | "The connection PATCH body uses `addIngestionBusinessUnits: [MID]`" |
| The **narrative of this run** — what you did, what you decided, what's next | **workstream** | `docs/workstreams/<active>.md` Notes (dated entry) | "Audited 2026-07-10; DC confirmed done; starting Phase 2" |

A single audit produces findings of **all four types at once**. Split them — don't dump everything
in one place. The bulk of an audit is the first row (org-state); only genuinely reusable insight is
promoted up to `guides/**` or `reference/**`.

---

## Worked example: logging a post-install / baseline audit

You just audited a freshly provisioned org. Here's where each finding lands:

1. **"Data Space `default` = `0vh…`; 75 streams; IR ruleset `IND1` PUBLISHED, 501 profiles; ❌ no
   activation target."**
   → **`org-state/<alias>.md`.** Fill the **Progress against guides** table `Result` cells and the
   **Key IDs** table (replace the `<0vh…>` placeholders with the real IDs *and* keep the "how to
   re-derive" recipe next to each). Put every ❌ / gap under **Open issues / carry-forward**.

2. **"On this class of org, the connector pre-provisions streams+perm sets but leaves Identity
   Resolution empty — always audit IR with `GET /ssot/identity-resolutions`."**
   → **`guides/**`** (e.g. a VERIFY note in `data-cloud/identity-resolution.md`). Org-agnostic, no
   IDs. This is the reusable lesson.

3. **"The audit query for unified-profile count is `SELECT COUNT() FROM UnifiedIndividual__dlm`."**
   → **`reference/**`** or the guide's VERIFY block — a durable command, not a result.

4. **"Audited 2026-07-10. DC + MCA reported done by operator; re-derived and confirmed X; found gap
   Y; next: Phase 3."**
   → **`docs/workstreams/<active>.md`** Notes, as a dated entry. Then update the tracker's Current
   Step / checkboxes, and the CURRENT FOCUS banner in `CLAUDE.md` if the focus moved.

**Never** write a value from #1 into a `guides/**` file. That is the "501 profiles became inherited
truth" bug. `scripts/lint-guides.sh guides reference` will fail the commit if you do — run it.

---

## When to create a NEW document (rare) vs. append (almost always)

**Default: append to the file that already owns this kind of fact.** The homes already exist:
- org values → the org's existing `org-state/<alias>.md`
- reusable how-to → the existing `guides/**` file for that platform
- schemas → the existing `reference/**` file
- run narrative → the active `docs/workstreams/*.md`

**Create a new file ONLY when one of these is true:**

| Create a new… | When | Where | How |
|---|---|---|---|
| **org-state file** | You're working a **new org** that has none yet | `org-state/<new-alias>.md` | Copy `org-state/_TEMPLATE.md`; fill identity from `sf org display`. (Onboarding Phase 0 does this.) |
| **workstream file** | A **new, distinct thread of work** begins that the active tracker doesn't cover | `docs/workstreams/<name>.md` | Follow the shape of `fresh-sdo-launch.md`; then add a row to `docs/workstreams/README.md` and flip the CURRENT FOCUS banner. |
| **guide** | A **whole procedure** exists that no current `guides/**` file covers | `guides/<area>/<name>.md` | Org-agnostic, VERIFY blocks, no IDs; add it to `guides/README.md`'s index. |
| **reference file** | A **new durable schema/API surface** worth its own lookup page | `reference/<name>.md` | Add a row to `reference/README.md`. |

**Do NOT create a new file when** the finding is just more detail about work already tracked — that
includes audit results. An audit does **not** get its own top-level document; its findings flow into
the four homes above. (The old `setup-guides/qbrix-baseline.md` was exactly this mistake: a
standalone, org-hardcoded audit doc that a later chat read as current truth. Don't recreate that
pattern.)

**If you think you need a new file, first ask:** "Is there really no existing file that owns this?"
Usually there is. When genuinely unsure, ask the human rather than spawning a document that the next
agent won't know exists.

---

## The loop (do this every time you finish a chunk of work)

1. **Sort** each finding by shelf-life (the table at the top).
2. **Write** it into the correct zone — append by default.
3. **Update the tracker:** `docs/workstreams/<active>.md` — check a box, add a dated Note, set
   Current Step. Update `docs/workstreams/README.md` and the `CLAUDE.md` CURRENT FOCUS banner if the
   active focus changed.
4. **Lint:** `scripts/lint-guides.sh guides reference` — must be clean (no org-state in the durable
   zones).
5. **Commit** (and prompt the human to authorize push), so the next chat inherits it.

---

## Where a fresh agent looks to find all this

`CLAUDE.md` (auto-loaded every chat) → its **CURRENT FOCUS** banner names the active workstream →
that tracker in `docs/workstreams/` says which guide + step → `guides/**` has the how-to →
`org-state/<alias>.md` has this org's live numbers. See `docs/workstreams/README.md` for the index
and `guides/README.md` for the zone model. This file is the "how to write it back" companion to that
"where to read it" chain.

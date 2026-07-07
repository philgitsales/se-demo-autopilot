# Reference: Browser Automation Against a Salesforce Org

> **ZONE 2 (reference).** Reusable techniques for driving the Salesforce Lightning UI with the
> `browser` MCP when no API path exists. These apply to any org — the specific record IDs and
> instance host you plug in are org-state. Guides link here instead of repeating the mechanics.

Use this when a step is **UI-gated at the platform level** (the API rejects it), but an *agent*
can still do it end-to-end. Data-stream sync is the canonical example (see
`guides/data-cloud/data-cloud.md` Step 3); the same techniques apply to MC connection setup and
any other click-through admin task.

> ⚠️ A `tools-*` subagent **cannot** help with these — those agent types don't have the `browser`
> MCP. Do browser work in the main session yourself.

---

## 1. Authenticate the browser (THE key trick)

The `browser` MCP is **not** logged into the org — navigating straight to a Lightning URL just
bounces to the login screen. Bridge the CLI's existing auth into the browser with a **frontdoor
URL**:

```bash
sf org open -o <org> --path "/lightning/o/DataStream/home" --url-only
# → https://<instance>/secur/frontdoor.jsp?otp=<token>&startURL=%2F...&cshc=...
```

`browser_navigate` (e.g. tab_id `research`) to that **entire frontdoor URL**. It plants the
session cookie and lands you authenticated on the target tab.

> **After this one navigation you can go directly to `https://<instance>.lightning.force.com/...`
> URLs for the rest of the session** — no need to re-mint a frontdoor token per page.

---

## 2. Navigate by record ID, not by clicking through list views

List views paginate and render in a cramped viewport. Direct-navigation URLs are far more
reliable. Query the record IDs you need first, then build URLs:

```bash
# Standard objects are queryable — grab the IDs you'll navigate to
sf data query -q "SELECT Id, Name FROM DataStream WHERE Name IN ('Account_Home','Contact_Home')" -o <org> --json
```

- List view:   `/lightning/o/<Object>/home`
- Record view: `/lightning/r/<Object>/<Id>/view`   ← where per-record action buttons live

**Don't guess tab URLs.** If unsure, query it:
`SELECT Name, Label FROM TabDefinition WHERE Label LIKE '%<thing>%'`.

---

## 3. Click via the a11y tree, not screenshots

Drive clicks off the **accessibility tree** (node-ID clicks), not screenshots — the viewport can
render narrow but node clicks work regardless, and screenshots are large/slow.

Typical sequence:
1. `browser_navigate` → the record/action URL
2. `browser_wait` ~10s. *(A "Timeout waiting for DOM ready" message is usually harmless — the page
   is up; proceed and confirm at the next step.)*
3. `browser_a11y_tree` with `preset=interactive` and a `query` for the button label → returns the
   matching node(s) → `browser_click` the right one
4. For modals: `browser_wait` ~3s, then re-query the a11y tree for the modal's controls and click.

> **Node IDs change on every page load.** Re-query the a11y tree for each page/record — **never
> reuse a node ID across pages.** This is the #1 source of misclicks.

---

## 4. Repetitive-but-fast is fine

Many admin tasks are ~5-6 tool calls per item with no working bulk action (e.g. "refresh all"
often doesn't exist). Power through them one at a time. Re-poll status via the API/CLI afterward
rather than assuming a click failed.

---

## Related

- `guides/data-cloud/data-cloud.md` Step 3 — the fully worked data-stream-sync playbook that uses all of the above
- `guides/00-prerequisites/new-sdo-onboarding.md` — the browser MCP needs no re-config on an org switch; you just log into the new org's UI

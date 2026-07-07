> ⚠️ HISTORICAL — org `phil_master_sdo` (EXPIRED 2026-06-18). NOT current truth. Procedure has moved to `guides/marketing-cloud/mca-setup.md`; this file is frozen state kept for reference only. Do NOT copy IDs, counts, or statuses from here. (The Step-8 Scoring blocker + perm-set fix are carried into `org-state/qbrix_sdo.md` — re-verify against the current org.)

# Workstream: MCA Official Setup

| Field | Value |
|---|---|
| Guide | `setup-guides/mca-official-guide-reference.md` |
| Current Step | 8 |
| Status | In Progress |
| Last Updated | 2026-07-01 |

---

## Context

Following the official MCA (Marketing Cloud Advanced) setup guide to configure the org. The guide is step-by-step and each step has instructions and verification.

---

## Progress

- [x] Steps 1-7 complete
- [ ] Step 8 — current
- [ ] Steps 9+ — remaining

---

## Notes

### 2026-07-01 Session
- **Step 8 blocker discovered**: "Go to Scoring Setup" button returned "Page not found" due to missing permission sets
- **Fix**: Assigned `UnifiedMarketingStarterUserPermSet` (Marketing Manager) and `CDPMarketingManagerEnhancedSecurity` (Data Cloud Marketing Manager) via CLI
- **Source**: Known issue found in Slack #help-csg-marketingcloud-next (Jan 2025 thread by Lidija Andrejevic, resolved by Allen Hoem)
- **Scoring Setup URL**: `https://storm-e3b3a339aa547e.my.salesforce-setup.com/lightning/setup/ScoreRuleConfigurationSetup/home`
- **Current state**: Page loads with "New" button. Wizard opened but needs human to complete the multi-step flow (select type → name → choose objects → publish). Guide's original instructions are inaccurate — assumes pre-existing rules, but fresh orgs require creating from scratch.
- **Next**: Complete wizard for People model, then Account model, then Publish both

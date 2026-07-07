# MCA Official Setup Guide Reference

> **Source**: Spring '26 Marketing Cloud Advanced Setup Guide (Slack Canvas F07QUSDQ79T)
> **Last Reviewed (source)**: 2026-01-22
> **Copied to local**: 2026-07-01
> **Purpose**: Clean 1:1 markdown copy of the official internal guide for reliable offline reference.

---

## How to Use This Guide (Agent Instructions)

Follow this escalation path for each step. Do NOT skip levels or guess.

1. **Follow the guide** — Execute the step as written below. Use browser automation (a11y tree, click, type) to perform UI actions.
2. **If stuck → Search documentation** — Use `platform-docs-get` skill or check `setup-guides/` and `docs/` folders for answers. **Important**: Salesforce article IDs are NOT guessable — do not probe random URLs. Navigate from known-good entry points listed in `guides/00-prerequisites/salesforce-docs-retrieval.md`.
3. **If still stuck → Search Slack** — Use Slack MCP tools to search relevant channels (`#help-sell-mc-next`, `#help-csg-marketingcloud-next`, `#salescloud-datakit`).
4. **If still stuck → Try 1-3 methods via CLI** — Attempt the step using `sf` CLI commands or REST API calls. Limit to 3 attempts max.
5. **If none of those work → Ping the user** — Stop, explain what you tried, and ask for guidance.

**After completing each step**: Update the Progress Tracker table below — change the status to ✅ Complete, add any relevant notes (IDs created, gotchas discovered, things that differed from the guide), and advance the "Current Step" and "Next Action" lines to the next incomplete step.

### Evolving This Guide

This guide starts as human-readable UI instructions. As each step is executed, **annotate it with the proven method** so future runs can be fully automated. Only annotate AFTER you have successfully completed a step — never speculatively.

**Add an "Agent Execution" block above the human steps using this format:**

```markdown
#### Agent Execution

**Preferred method**: CLI | API | Browser Automation | Manual (UI-only, cannot automate)

**CLI/API path** (if applicable):
\`\`\`bash
exact command or curl that accomplishes this step
\`\`\`

**Browser path** (if CLI/API not available):
- **URL**: exact URL to navigate to
- **A11y landmarks**: what to look for in the accessibility tree
- **Sequence**: click X → type Y → click Z

**Gotchas**: anything that differed from the human instructions, error messages encountered, timing dependencies
```

**Rules for annotation:**
- Only add the `Agent Execution` block after the step is proven working
- Keep the original human instructions intact below it — they provide context and fallback
- If a step has multiple sub-steps, annotate each sub-step that uses a different method
- Record any IDs created (permission set IDs, ruleset IDs, etc.) in the Gotchas section
- If a method DOESN'T work, note it briefly so future sessions don't retry it

---

## Progress Tracker

| Step | Description | Status | Notes |
|------|-------------|--------|-------|
| 1 | Apply Marketing Admin Permission Set | ✅ Complete | |
| 2 | Setup Data Cloud | ✅ Complete | |
| 3 | Create Salesforce CRM Connector | ✅ Complete | |
| 4 | Confirm Marketing Cloud is Setup | ✅ Complete | |
| 5 | Install Data Kits & Deploy Data Streams | ✅ Complete | |
| 6 | Create Identity Resolution Ruleset | ✅ Complete | |
| 7 | Install Marketing Performance | ✅ Complete | 478/487 tasks successful, 9 warnings (non-blocking). Perm set already assigned. ~10min install time. |
| 8 | Publish Scoring Rules | 🔄 In Progress | Permission sets fixed (Marketing Manager assigned). Scoring Setup page accessible. Wizard started but needs human to complete. |
| 9 | Enable Einstein Features (10.1 & 10.2) | ⬜ Not Started | |
| 11 | Enable Send Time Optimization | ⬜ Not Started | |
| 12 | Create Data Graph for Personalization | ⬜ Not Started | Requires manual UI — cannot fully automate |
| 13 | Adding Company Information | ⬜ Not Started | |
| 14 | Setup Distributed Marketing & Alerts | ⬜ Not Started | |
| 15 | Conversational Email | ⬜ Not Started | |

**Current Step**: 8 — Publish Scoring Rules
**Next Action**: Complete the scoring model wizard (People + Account) and Publish

---

## Related Resources

- [Demo Script & Clickpath](https://salesforce.quip.com/Rrt5AvH6ojwf)
- [MCA Org Request and Q-Brix Deployment (video)](https://drive.google.com/file/d/1DIsbs284vJL5VyKfcjPdrhbFAUKqkdDt/view?usp=sharing)
- [MCA Q-Brix Validation (video)](https://drive.google.com/file/d/1-WfOVa_t--4trODp-k8xRzhb8yMBto40/view?usp=sharing)
- [MCA Agent Setup (video)](https://drive.google.com/file/d/1_0rL9vh3FnPxpM6zNzSRu0mXpIxs3zgF/view?usp=sharing)
- [Salesforce Personalization setup guide](https://salesforce.quip.com/gUaZADvrafEv) (separate add-on, questions in #C07F85D9HCY)

---

## Manual Configuration Guide (15 Steps)

---

### Step 1: Apply Marketing Admin Permission Set (3-5 minutes)

**Navigation**: Setup (gear icon) > Permission Sets > Marketing Cloud Admin > Manage Assignments

**Steps**:
1. Click the gear icon in the upper right corner
2. Navigate to: Setup > Marketing Cloud Admin > Manage Assignments button
3. Click "Add Assignment"
4. Use the search box to find your user
5. Check the box next to your name and click Next
6. No expiration date is fine — click Assign
7. Get the green toaster pop, then click Done

---

### Step 2: Setup Data Cloud (1 minute work + 20-30 minutes waiting)

**Navigation**: Setup (gear icon) > Data Cloud Setup link

**Steps**:
1. Click the setup gear icon in the upper right
2. Click the "Data Cloud Setup" link
3. Scroll down and click "Get Started"
4. Wait ~20 minutes — you'll see checkboxes appear as progress indicators
5. When complete, all steps will show green checkmarks

**Note**: This step takes time. Consider doing something else and checking back in ~20 minutes.

---

### Step 3: Create the Data Cloud "Salesforce CRM" Connector (3-5 minutes)

**Navigation**: Setup > search "CRM"

**If you experience issues**: Post in [#salescloud-datakit](https://salesforce.enterprise.slack.com/archives/C06KDKZHWL9)

**Steps**:
1. Go back to main Salesforce Setup (refresh if returning to an existing tab)
2. Search for "CRM" in Setup
3. Using the table, find Sales Cloud Standard Data Bundle
4. Click the down arrow for Sales Cloud, then click "Install"
5. When prompted, select "Install for All Users" then click Install
6. If you get a message saying the package is taking too long to install — that's fine. Close the tab and move on.

**Pro Tip**: To confirm installation, go to Setup > Installed Packages and check if listed. If you press install again and it says "An earlier version is installed. It can be upgraded while preserving the existing data." — it's already installed.

---

### Step 4: Confirm Marketing Cloud is Setup (2 minutes)

**Navigation**: Setup > search "Marketing Cloud" > Basic Settings

**IMPORTANT**: Use the TOP-LEVEL "Marketing Cloud" navigation in Setup. Do NOT use the sub-navigation for Marketing Cloud under Data Cloud.

**Steps**:
1. In Setup, search for "Marketing Cloud"
2. Click "Basic Settings" (under the top-level Marketing Cloud, not the Data Cloud sub-nav)
3. Confirm all sections have a green checkbox

---

### Step 5: Install Data Kits & Deploy Data Streams (1 minute work + 20-30 minutes waiting)

**Navigation**: Setup > Marketing Cloud > Basic Settings > scroll to "Install the Marketing Data Kits"

**Note**: This one-click install installs ALL listed Data Kits and automatically deploys the data streams. If you encounter errors, it should not impact your ability to demo.

**Steps**:
1. On the Basic Settings page, scroll down to "Install the Marketing Data Kits"
2. Click the "Update" button
3. In the modal pop, click "Update" again
4. You'll see status updates: Not Deployed > In Progress > Deployed
5. Initial update cycle takes about 20 minutes
6. If you get errors, click "Retry" — it only runs for the failed kits (faster)

**Notes**:
- Keep in mind if you get errors on the Flow Data Kit, it shouldn't block your demo
- The retry is quicker since it only re-runs the failed kits

---

### Step 6: Create an Identity Resolution Ruleset (3-5 minutes)

**Navigation**: App Launcher > Data Cloud app > Identity Resolutions tab

**Prerequisite**: Wait until Step 5 is done before doing this.

**Context**: All SDO Orgs by default have Marketing Cloud Engagement + SKU enabled. In order to create an out-of-the-box Identity Resolution Ruleset, additional steps would need to be completed (including Connecting MCE with DC). The below steps outline how to manually create an IR.

**Steps**:
1. Click on the App Launcher and go to the Data Cloud app
2. Navigate to the Identity Resolutions tab
3. Click "New" to start setting up your identity resolution
4. Select "Create New Ruleset" and click Next
5. Select Primary Data Model Object: **Individual**
6. Enter a 4 character Ruleset ID (e.g., "MCAI")
7. Click Next
8. Enter Ruleset Name and click Save

**Resolve Warnings**:

9. On the Identity Ruleset record page, see the warnings in the right column
10. **Data mapping warning: "Map required field Lead_Home"**
    - Click on the hyperlinked field text to open the data mapping screen
    - In left column, map **Phone** to **Contact Point Phone > Formatted E164 Phone Number** (right column)
    - Save mapping update and go back to identity ruleset record page

11. **Reconciliation rule warning**:
    - Click linked object/field: **individual.individual Id**
    - Under reconciliation rules > Individual, select Individual Id
    - **Disable** default reconciliation Rule (enabled by default)
    - Update field reconciliation rule to **source priority**
    - Click Save

**Configure Matching Rules**:

12. Click Match Rules Configure
13. Click Next
14. Click Configure
15. Select "Fuzzy Name & Normalized Email"
16. Click Next, Next, Save
17. Run ruleset (should start automatically once configured)

**Verify**:

18. Go back to Setup > Marketing Cloud > Basic Settings
19. You should see your individual ruleset auto-selected

**Account Ruleset**: Repeat steps above for Account identity ruleset. The account ruleset is more streamlined and doesn't require resolving any warnings.

---

### Step 7: Install Marketing Performance (4 minutes)

#### Agent Execution

**Preferred method**: Browser Automation + CLI (hybrid)

**Browser path** (for Install):
- **URL**: `https://<instance>.my.salesforce.com/lightning/setup/MarketingPerformance/home`
- **A11y landmarks**:
  - Setup tree: Marketing Cloud > Marketing Features > Marketing Performance (treeitem)
  - Install button: `button` named "Install" under the "Install Marketing Performance" heading
  - Progress tab: `tab` named "Marketing Performance" (appears after install starts)
  - Completion: `progressbar` named "Successful: : N of N tasks (100%)" or near-100%
- **Sequence**:
  1. Navigate to Setup > expand Marketing Cloud > expand Marketing Features > click "Marketing Performance" link
  2. Page loads with "Setup" tab active showing Prerequisites and Install sections
  3. Scroll to "Install Marketing Performance" section and click "Install" button (node with `role: button, name: Install`)
  4. Page switches to "Marketing Performance" tab showing installation progress
  5. Wait for completion (~10 minutes) — monitor via the progress bar or task overview counts
  6. Verify: Switch to "Marketing Performance" tab and check progressbar shows 98-100% successful

**CLI/API path** (for Permission Set assignment):
```bash
# Find the permission set name (it's NOT what the UI label says)
sf data query --query "SELECT Id, Name, Label FROM PermissionSet WHERE Label LIKE '%Tableau Next Included%'" -o phil_master_sdo

# Assign it (API name is "TableauEinsteinIncludedAppBusinessUser")
sf org assign permset --name "TableauEinsteinIncludedAppBusinessUser" -o phil_master_sdo
```

**Gotchas**:
- The guide says "3-5 minutes" but actual install took ~10 minutes (478/487 tasks successful, 9 warnings)
- The 9 warnings are non-blocking and do not impact demo functionality
- The "Install" button becomes disabled/greyed after clicking — the page doesn't give immediate visual feedback; switch to the "Marketing Performance" tab to see progress
- The progress bar on the main page view can appear stale (stuck at 65%) — click into the "Create Marketing Performance" event row or refresh to see real progress
- The permission set name in the UI is "Tableau Next Included App Business User" but the API name is `TableauEinsteinIncludedAppBusinessUser` — the obvious guesses (`Tableau_Next_Included_App_Business_User`, `TableauNextIncludedAppBusinessUser`) do NOT work
- Permission set ID: `0PSg7000003mQZXGA2`
- In this org the permission set was already assigned to the admin user (duplicate assignment error = success)
- Direct URL `https://<instance>.my.salesforce.com/lightning/setup/MarketingPerformance/home` works reliably for navigation
- Quick Find search for "Marketing Performance" does NOT filter the tree; you must manually expand Marketing Cloud > Marketing Features in the tree

---

**Navigation**: Setup > Marketing Cloud > Marketing Features > Marketing Performance

**Prerequisite**: Step 5 (Data Kits install and deploy) must be completed first.

**Steps**:
1. In Setup, search for "Marketing Performance"
2. Path: Setup > Marketing Cloud > Marketing Features > Marketing Performance
3. Ensure that the Prerequisites steps are completed
4. Click "Install" button — app will install within 3-5 minutes
5. Once installed, click "Go to Permission Set" to assign users permission to view the dashboards

**What this installs**:
- A "Marketing Performance" tab on the Marketing Cloud app
- A "Performance" tab (left navigation) within a specific campaign
- A "Performance" tab within specific Content

**Optional: Install Analytics Packages (30 minutes)**:

> Recommend to use the Marketing Performance app for any OOTB reporting needs and NOT the DCR analytics packages. A qbrix to support demoing analytics data in embedded dashboards is anticipated.

Navigation: Setup > Marketing Cloud > Reporting and Optimization > Analytics

Install these packages (select "for all users"):
- Marketing Engagement Analytics Package
- SMS Analytics Package
- Flow Reports Analytics Package

Notes:
- Checkboxes do not auto-populate
- While you can set up Opportunity Influence, there will not be any engagement data for this feature to demo

---

### Step 8: Publish Scoring Rules

#### Agent Execution

**Preferred method**: Browser Automation (UI-only, no CLI/API equivalent found)

**Prerequisites discovered**:
- **Permission sets required**: The "Go to Scoring Setup" button returns "Page not found" without the correct permission sets. This is a **known issue** (Slack thread in #help-csg-marketingcloud-next, Jan 2025). Fix: assign **Marketing Manager** (`UnifiedMarketingStarterUserPermSet`) and optionally **Data Cloud Marketing Manager** (`CDPMarketingManagerEnhancedSecurity`) to the admin user. The guide only mentions Marketing Admin but both are needed.
- You may need to log out and back in after assigning permission sets for them to take effect.

**CLI path** (permission set fix):
```bash
sf org assign permset --name "UnifiedMarketingStarterUserPermSet" -o phil_master_sdo
sf org assign permset --name "CDPMarketingManagerEnhancedSecurity" -o phil_master_sdo
```

**Browser path**:
- **URL (Customer Engagement page)**: `https://storm-e3b3a339aa547e.my.salesforce-setup.com/lightning/setup/UnifiedMarketingCustomerEngagement/home`
- **URL (Scoring Setup page)**: `https://storm-e3b3a339aa547e.my.salesforce-setup.com/lightning/setup/ScoreRuleConfigurationSetup/home`
- **Sequence**:
  1. Navigate to Customer Engagement page (URL above)
  2. Click "Go to Scoring Setup" button → lands on ScoreRuleConfigurationSetup page
  3. Page shows "Add a new scoring model to get started" with a "New" button
  4. Click "New" → dialog "Add a Scoring Model" appears with two options: **People** and **Account**
  5. Create People scoring model: select People → enter Model Name → follow wizard → Publish
  6. Create Account scoring model: click New again → select Account → enter Model Name → follow wizard → Publish

**Status**: IN PROGRESS — Permission sets assigned, Scoring Setup page accessible. Wizard started for People model but not yet completed (needs human walkthrough of wizard steps to document fully).

**Gotchas**:
- The "Go to Scoring Setup" button does NOT work without the Marketing Manager permission set — returns "Page not found" (known bug per Slack)
- The Scoring Setup URL is `ScoreRuleConfigurationSetup` (not guessable from the UI label)
- The original guide implies pre-existing scoring rules that just need "Publish" — but on a fresh setup, you must create new scoring models via the "New" button first
- Account scoring is only available on Marketing Cloud **Advanced** (not Growth) per Slack thread in #help-sell-mc-next
- The wizard has multiple steps: select type (People/Account) → name the model → choose objects to score on → (likely more steps) → Publish

---

**Navigation**: Setup > Marketing Cloud > Reporting and Optimization > Customer Engagement > Scoring Setup

**Steps**:
1. In Setup, search for "Marketing Cloud"
2. Navigate: Marketing Cloud > Reporting and Optimization > Customer Engagement
3. Click "Go to Scoring Setup"
4. Click "New" to create a scoring model
5. Select People, name it, configure objects, and Publish
6. Repeat for Account

---

### Step 9: Enable Einstein Features (10 minutes)

> **Note on numbering**: The original guide has a heading "9. Enable Einstein Features" but labels its sub-steps as "10.1" and "10.2". There is no separate "Step 10" heading. The guide then jumps to "11. Enable Send Time Optimization". This markdown preserves that numbering exactly as-is.

#### 10.1: Enable Generative AI

**Reference**: [Agentforce Marketing Campaign Creation Onboarding Guide (PDF)](https://www.salesforce.com/en-us/wp-content/uploads/sites/4/assets/pdf/agentforce-marketing-campaign-creation_onboarding-guide.pdf)

**Navigation**: Setup > Einstein Setup

**Steps**:
1. Navigate to Setup > Einstein Setup
2. Toggle on:
   - Einstein
   - Global Language Support for Prompt Builder
   - Deploy Prompt Templates
3. Once enabled, refresh the page

**Create Campaign Creation Agent**:

4. In Setup, search for "Agents" and click "Agentforce Agents"
5. Toggle on Agentforce
6. Click "+ New Agent"
7. Select "Create from a Template"
8. Select "Campaign Creation" from the menu, click Next
9. Verify that "Marketing Campaigns" topic is added
10. Optionally name the agent, type in your company information. Everything else is preconfigured.
11. Click Next
12. Select your default language(s) and click Create
13. Click "Activate", then click "Activate" again

**Authorize Agent (assign permission sets)**:

14. In Setup, search for "Users", click Permission Sets
15. Click "New Permission Set"
16. Name it (e.g., "Marketing Team Agent access"), click Save
17. After saving, scroll down and click "Agent Access"
18. Click Edit
19. Find the Agent you just activated in "Available Agents"
20. Select and click Add, then Save
21. Verify the agent access for the permission set after saving
22. Assign to desired users by clicking "Manage assignments" and selecting users

#### 10.2: Enable Einstein Segment Creation

**Navigation**: Setup > Feature Manager

**Steps**:
1. In Setup, search for "Feature Manager"
2. Find "Einstein Segment Creation"
3. Click "Enable"

---

### Step 11: Enable Send Time Optimization

**Navigation**: Setup > search "Send Time" > Einstein Send Time Optimization (under "Einstein for Marketing")

**Steps**:
1. In Setup, search for "Send Time"
2. Click "Einstein Send Time Optimization" under "Einstein for Marketing"
3. Click "Enable" (button will change to "Deactivate" once enabled)

**Note**: The status will stay "In Progress" for 72 hours.

---

### Step 12: Create Data Graph for Personalization (5 minutes)

**Navigation**: Setup > Marketing Cloud > Reporting and Optimization > Customer Engagement > "Go to Data Graphs"

**Purpose**: Data Graphs are necessary for the personalization feature set of Marketing Cloud Advanced (Merge Fields and Dynamic Content).

**Steps**:

1. In Setup, search for "Reporting and Optimization"
2. Click on "Customer Engagement"
3. On the "Configure Basic Personalization" section, click "Go to Data Graphs"
4. Click "New"
5. Select "Start From Scratch" > Next > Next
6. Fill in:
   - **Data Graph Name**: Marketing Content Personalization
   - **Primary Data Model Object**: Unified Individual
7. Select fields in the right-side panel that you want available for Merge Fields and Dynamic Content:
   - Birth Date, Created Date, etc. (select what you need for personalization)

**Add Related Objects (object hierarchy)**:

8. Click the **'+'** icon next to **Unified Individual**
   - Add **Unified Link Individual**
9. Click the **'+'** icon next to **Unified Link Individual**
   - Add **Individual** — select the fields you want from the right-side panel
10. Click the **'+'** icon next to **Individual** — add these 4 objects:
    - **Account** — select desired fields from the right-side panel
    - **Campaign Member** — select desired fields from the right-side panel
    - **Email Engagement** — select desired fields from the right-side panel
    - **Message Engagement** — select desired fields from the right-side panel

**Save**:

11. Click "Save and Build"
12. Set Refresh period of Daily or Weekly
13. Click "Save and Build"

**Link in Basic Settings**:

14. In Setup, search for "Reporting and Optimization" and click on "Customer Engagement"
15. Click the checkbox next to "Configure Basic Personalization"
16. Select the Data Graph you just created from the drop-down menu

---

### Step 13: Adding Company Information - Address (2 minutes)

**Navigation**: Setup > Marketing Cloud > Basic Settings (Company Information section)

**Steps**: Add your company/address data in the Company Information section.

(The original guide has minimal detail for this step — just an image reference.)

---

### Step 14: Setup Distributed Marketing & Alerts (10-15 minutes)

**Purpose**: Share marketing-approved Email Templates built in Content Builder with sales end users for easy personalization and sending as Email Content through Salesforce.

**Resources**:
- [Spring '26 Solution Overview](https://docs.google.com/presentation/d/1Fg15EfhGqMgLVnvEaOpvwSQZJxwp_jXkyAI4n7ex_0o/edit?slide=id.g3ad951fe131_0_3085#slide=id.g3ad951fe131_0_3085)
- [Summer '26 Solution Overview](https://docs.google.com/presentation/d/1cxl24GawaLACHUXmHp-r0DVKLVLPksuZvlIt6Rj3UFc/edit?slide=id.g3ad951fe131_0_3085#slide=id.g3ad951fe131_0_3085)
- [High-Level E2E Demo (internal)](https://drive.google.com/file/d/1K53aw3AxBs_DrBiXk3Ig_0ckGf8b8ES8/view)
- [High-Level E2E Demo on Salesforce+](https://www.salesforce.com/plus/experience/release_readiness_live/series/release_readiness_spring_26/episode/episode-s1e17)
- [Demo Script](https://docs.google.com/document/d/1G7DvnBFxpjS_mMiywFstm_2FLTQb6b5pJ7rQ-GSUs8s/edit?tab=t.0#heading=h.i8o2f72i9p9u)
- **Questions?** Post in #C020KTMUFFB or #C06HPPANTRQ
- **Need Distributed Marketing and Alerts addon license for older demo org?** Ask in #C0477BVNSB1

**Prerequisites**:
- Install the Distributed Marketing & Alerts QBrix (new qbrix coming soon)
- Only new SDOs after 2/13/26 have the new license. Older orgs need the license added via BlackTab (request in #C0477BVNSB1)

**What the QBrix installs**:
- Enables Distributed Marketing and Alerts in Setup
- Assigns the "Send Distributed Marketing Messages" permission set
- Adds the OOTB lightning web component to the Contact and Lead record pages
- Adds the action buttons to the Contact and Lead list views and to the Campaign Member related list on a Campaign

**Steps**:

#### Create Email Template:
1. From the App Launcher, navigate to **CMS Workspaces**
2. Select your desired Content Workspace
3. Click **Add** (blue button)
4. Select **Content** > **Email Template** > **Create**
5. Create your Email Template (include any Approved Images or Approved Phrases)
6. Click the grey space on the canvas (outside your email template)
7. **Disable** the setting "Allow users to modify settings, styles, data sources, and layouts in emails that use this template" (initially enabled in blue on the right-hand settings panel) — this locks the entire template down
8. Click on individual content regions you'd like to "unlock":
   - If unlocking an image: toggle on "Allow users to modify this image"
   - If unlocking a text block: toggle on "Allow users to modify this paragraph"
9. Click **Publish**

#### Create Campaign and Flow:
10. From App Launcher, navigate to **Marketing** app
11. Click **Campaigns** tab > **New** button
12. Add: Campaign Name, Business Unit (if multiple BUs), Description, End Date
13. Click **Save**
14. From the **Build Your Own** tab, select **Event-Triggered** flow type
15. Click **Configure Event** to open Flow Builder

#### Configure Flow Builder:
16. Click **+Select Event**
17. From Event Library, select **Distributed Marketing and Alerts Message**
18. (Optional: To enable Scheduled Sending, review the Summer '26 SO for additional configuration steps)
19. Adjust "Send on Behalf of" settings if needed
20. Click the **+ node** on the flow canvas to Add Element
21. Select **Send Email Message**
22. In right-hand panel: add Label, API Name, Description
23. Click **Select Email Template** — navigate to your CMS Workspace and select the template you published
24. Complete: Select Sender field, select CMS Workspace and Folder for saved Email Content
25. Enable: Track Clicks, Track Opens
26. Select a Communication Subscription
27. Click **Activate**, then **Activate** again

#### Demo the Experience:
28. Navigate to any **Contact** record
29. From the **Distributed Messages** lightning web component, click **Send Email Messages**
30. Select your Campaign with activated Flow
31. Click **Next: Personalize** button
    - Note: if you only have 1 activated Flow, you'll skip this screen automatically

---

### Step 15: Conversational Email

**Resources**:
- [Conversational Email Overview Deck](https://docs.google.com/presentation/d/1gmkXhTNYYVRmdIGZU_SQqzQhltZv-CFsZcFt4WKroHA/edit?slide=id.g3b33b9afcc0_882_0#slide=id.g3b33b9afcc0_882_0)
- [Conversational Messaging Demo Playbook](https://docs.google.com/document/d/1IxaR43CLFyB3pIxdfokenD5_gjDhAod6yfCzQUFBrz4/edit?tab=t.0)

(The original guide provides links only — no detailed steps for this section.)

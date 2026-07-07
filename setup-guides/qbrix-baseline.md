# Q-Brix SDO Baseline Audit

> **Org:** `qbrix_sdo` (`storm.87f555d72a0e6b@salesforce.com`)
> **Org ID:** `00DKa00000feW6HMAU`
> **Instance:** `https://storm-87f555d72a0e6b.my.salesforce.com`
> **API Version:** 67.0
> **Audited:** 2026-07-03
> **Q-Brix Applied:** Demo Boost + Marketing Cloud Advanced

---

## Executive Summary

Q-Brix provisioned a **heavily pre-configured SDO** with 68 installed packages, 130+ permission sets pre-assigned, 75 data streams, demo data across all major objects, and key platform features enabled. However, several critical "last-mile" configurations are **not done**:

- ❌ Identity Resolution — not configured
- ❌ Segments — none created
- ❌ DC → MC Activation Targets — not connected
- ❌ Data Model Objects — none visible via API (may need manual publish)
- ✅ Data streams flowing (75 CRM objects ingesting)
- ✅ Permission sets extensively pre-assigned
- ✅ MC Connector package + permissions in place
- ✅ Demo data present (Accounts, Contacts, Leads, Opps, Cases, Campaigns)
- ✅ Calculated Insight active and running

---

## Data Cloud

### Data Space
| Field | Value |
|---|---|
| Name | `default` |
| ID | `0vhKa000000ktrAIAQ` |
| Status | Active |

### Data Streams (75 total)
All using `SalesforceDotCom` connector in `INGEST` mode:

| Category | Source Objects |
|---|---|
| **Core CRM** | Account, Contact, Lead, Opportunity, OpportunityContactRole, Campaign, CampaignMember, Case, CaseHistory2 |
| **Messaging/Email** | EmailMessage, EmailContent__c, EmailEngagement__c, ListEmail, BulkEmailMessage__c, BulkMessage__c, BulkMessage |
| **Marketing** | MarketingFlow__c, MarketSegment__c, MarketSegment, FormContent__c, LpContent__c, WebsiteEngagement__c, WebsitePublication__c |
| **SMS/WhatsApp** | SMSContent__c, WhatsAppContent__c, WhatsAppEngagement__c, MessageEngagement__c, MessagingChannel, MessagingChannelUsage |
| **Engagement** | EngagementChannelType, CommSubscription, CommSubscriptionChannelType, ContactPointEmail, ContactPointPhone |
| **Flows** | FlowRecord, FlowRecordVersion, FlowRecordVersionOccurrence, FlowRecordElement, FlowElement__c, FlowVersion__c |
| **Content** | ManagedContent, ManagedContentPublishedUrl |
| **Survey** | Survey, SurveyVersion, SurveyPage, SurveyQuestion, SurveyQuestionResponse, SurveyResponse, SurveySubject, SurveyInvitation |
| **Service/Workforce** | AgentWork, AgentWorkSkill, BusinessHours, ServicePresenceStatus, Skill, UserServicePresence |
| **User/Org** | User, UserRole, Group, GroupMember, CurrencyType |
| **Other** | Prospect |

### Identity Resolution
**NOT CONFIGURED** — API returns 404 (no rulesets exist)

### Segments
**NONE** — 0 segments created

### Calculated Insights (1)
| Name | Status | Last Run | Schedule |
|---|---|---|---|
| `E360PushActiveUserCountV2` | ACTIVE / SUCCESS | 2026-07-03 13:03 | Every 6 hours |

Counts distinct devices with APP_OPEN engagement in last 30 days.

### Data Model Objects
**0 returned via API** — May need to be published/created via UI, or the data lake objects auto-generated from streams aren't exposed the same way.

### Activation Targets (DC → MC)
**NONE** — No activation targets configured. The MC connection has not been established at the Data Cloud level.

---

## Marketing Cloud

### Installed Packages
| Package | Namespace | Notes |
|---|---|---|
| Marketing Cloud | `et4ae5` | v260.0.0.2 — Core MC Connector |
| CDPAdvertising | `cdpactvstrgptnr` | v3.31.0.1 — Activation/advertising partner |
| Pardot | `pi` | v5.9.0.1 |
| b2bmaIntegration | `pi3` | v1.2.0.1 — B2B Marketing Automation |
| EngageReports | `engage_reports` | v1.33.0.1 |
| MarketingExternalAction | `MktgExtAction` | v1.1.0.1 |

### Connector Status
- **Marketing Cloud Connector Admin** perm set: ✅ Assigned
- **Marketing Cloud Connector** perm set: ✅ Assigned
- **Marketing Cloud Admin** perm set: ✅ Assigned
- **MCA Marketing Performance Write** perm set: ✅ Assigned
- **(Legacy) Data Cloud Marketing Admin** perm set: ✅ Assigned
- **Activation target established:** ❌ No

### What's NOT Set Up
- MC Connect (DC ↔ MC data flow) not established
- No activation targets
- No journeys, data extensions, or content visible via DC APIs
- MC Business Unit mapping not configured in Data Cloud

---

## CRM Demo Data

| Object | Count | Notes |
|---|---|---|
| Accounts | 91 | Types: Small Business, Mid-Market, Enterprise, Partner |
| Contacts | 144 | |
| Leads | 377 | |
| Opportunities | 685 | |
| Cases | 180 | |
| Campaigns | 52 | |

### Sample Account Names
Roseburg Products, Gusto Manufacturing, Harmon Consulting, AJC Corporation, Meridian Partners, Tyconet, Haven Enterprises, Goodman Imports, Wellspring Inc., Zenith Distributors

**Assessment:** Professional, industry-neutral demo data. Not industry-specific (no healthcare, financial services, etc. themes visible).

---

## Installed Packages (68 total)

### Key Packages by Category

| Category | Packages |
|---|---|
| **Data Cloud** | Salesforce Standard Data Model (ssot v1.132), CDPAdvertising, Sales Cloud DK (cdp_crm_dk1), Service Cloud DK (cdp_crm_dk2) |
| **Marketing** | Marketing Cloud (et4ae5), Pardot (pi), b2bmaIntegration (pi3), EngageReports, MarketingExternalAction |
| **AI/Agents** | AI Agents v2.3, Einstein Playground (einsteinplay) |
| **Field Service** | FSL v260, Field Service App (sf_fieldservice), FSAA, FSSK, Field Service Data Generator, Field Service Dashboard V3 |
| **Commerce** | B2B LE Cart Upload, B2B LE Video Player, B2B LE Mood Board, B2B LE Cross-Sell, B2B LE Bundle Item, B2B Featured Products, B2B Order Grid, Multi Cart Switcher |
| **Sales** | Sales Planning (sfsp), Salesforce Maps (maps), SalesforceIQ Inbox/Cloud, Sales Insights (OIQ) |
| **Service** | Case Timer, Knowledge Dashboard, Incident Management Dashboard |
| **Demo Tools** | XDO Automation (xdo — "Demo Boost Tabs Renamed"), QLabs_Utilities (qbranch v1.193), Data Tool (NXDO), Data Mask (datamask), Time Warp (bmpyrckt), Org Customizer, Lightning Mass Delete, SOQLBuildAndExecute |
| **Platform** | Slack platform connector, CMS Content Type Manager, Quip, Tableau Viz LWC, Pulse for Salesforce, OMS Order Entry, Omnistudio |
| **Communities** | myCommunities Playground, Salesforce Communities Management |
| **Other** | Partner Onboarding, Launch Flow Modal, Flow Datagrid Pack, FlowActionsBasePack (usf3), FlowScreenComponentsBasePack, NavigateToSObject, Assign Topics, Mass Edit Related Lists, Events Calendar |

---

## Permission Sets (130+ assigned)

### Data Cloud Related ✅
- Data Cloud User
- Data Cloud Architect
- Data Cloud Base Permissions
- SDO Data Cloud - Default Data Space
- (Legacy) Data Cloud Marketing Admin
- Data Pipelines Base User

### Marketing Cloud Related ✅
- Marketing Cloud Admin
- Marketing Cloud Connector Admin
- Marketing Cloud Connector
- MCA Marketing Performance Write
- Marketing Cloud - All Permissions
- Marketing Intelligence Admin
- Pardot - All Permissions

### AI/Agents ✅
- Agentforce Service Agent Configuration
- Agentforce Default Admin
- Agentforce Developer and Admin Tools
- Agent Platform Builder
- Access Agentforce Default Agent
- Einstein Search Answers
- Service Replies User
- Einstein Predictions Manager Admin
- Einstien - Prediction Builder
- Einstein - All EMC2 Permissions
- NGA Pronto Agent

### Analytics ✅
- CRM Analytics Plus Admin
- Analytics - Base Permissions
- Customer Experience Analytics Admin
- Loyalty Analytics Admin/User
- Sales - CRMA Integration User
- Analytics - Demo Data Tool Permissions
- Tableau Next Admin/Analyst/Consumer

### Field Service ✅
- Field Service - All Permissions
- Field Service - Base Permissions
- xDO Tool - FSL Data Mover
- Field Service Data Generator Permissions
- SFS HC Quick Setup Permissions

### Sales ✅
- Sales - All Permissions
- Sales Cloud User
- Sales Engagement User
- Sales Planning Base Config
- Sales Performance Management Base Access
- Sales - Einstein for Sales

### Service ✅
- Service - All Permissions
- Service Cloud User
- Service - Base Access
- Service - Omni Presence Statuses
- Service - Einstein for Service
- Service - CCaaS Permissions
- Salesforce Voice Contact Center Admin

### Other Notable ✅
- Omnistudio Admin
- Loyalty Management - Base Access
- Order Management Operations Manager
- SDO Salesforce Commerce - Base Access
- Maps - All Permissions
- Slack Demo Admin / Slack Product Permissions
- Community - Base Access

---

## Active Flows (50+ surveyed)

| Category | Examples |
|---|---|
| **Field Service (FSSK)** | ~15 flows — dispatch notifications, time capture, status transitions, resource management |
| **B2B Commerce Checkout** | Main Checkout, Calculate Promotions, Confirm Price, Bundle handling |
| **Order Management** | Cancel Item, Customer Return Order |
| **Field Service AI Agents** | ~15 flows — appointment management, scheduling, cancellation, contact creation, eligibility checks |
| **Service** | Create New Case, Self-Service Scheduling, Service Reports |
| **Other** | Datatable Config Wizard, Create Benefits/Filters, Rebate Program Types |

---

## Gap Analysis vs. Full Demo Requirements

### ✅ Done by Q-Brix (don't need to redo)
1. Data Cloud enabled and configured with data space
2. 75 data streams created and ingesting from CRM
3. All critical permission sets assigned (DC, MC, Agents, Analytics, etc.)
4. MC Connector package installed with admin permissions
5. Demo data loaded (Accounts, Contacts, Leads, Opps, Cases, Campaigns)
6. AI Agents package installed with permissions
7. Field Service fully configured with flows
8. B2B Commerce flows active
9. Analytics/Tableau permissions ready
10. Demo tools installed (Time Warp, Data Mask, XDO, NXDO, etc.)

### ❌ Still Needed (our automation picks up here)
1. **Identity Resolution** — Create and publish rulesets (match/reconcile rules for Individual)
2. **Data Model Objects** — May need to publish/map from data lake objects
3. **Segments** — Create audience segments for demo scenarios
4. **DC → MC Activation** — Establish MC Connect, create activation targets
5. **Marketing Cloud content** — Journeys, emails, data extensions, sender profiles
6. **Industry customization** — Transform generic demo data into industry-specific scenarios
7. **Calculated Insights** — Additional CIs beyond the one pre-built E360 metric
8. **Scoring** — Einstein scoring models (this is where the old org blocked at Step 8)

---

## Comparison: Q-Brix vs. Manual Setup (phil_master_sdo)

| Area | Manual (phil_master_sdo) | Q-Brix (qbrix_sdo) |
|---|---|---|
| Data streams | ~10 (manually added) | 75 (pre-configured) |
| Identity Resolution | Configured + published (2,126 profiles) | Not configured |
| Segments | Created manually | None |
| Activation Targets | 1 configured (pk_test_mc) | None |
| Permission Sets | Manually assigned (hit blockers) | 130+ pre-assigned |
| MC Connector | Installed + connected | Installed, not connected |
| Demo Data | Less | More (91 accounts, 685 opps) |
| Installed Packages | Fewer | 68 packages |
| Scoring Setup | Blocked at Step 8 | Not attempted |

**Key Insight:** Q-Brix does the *breadth* work (packages, permissions, data streams, demo data) but skips the *depth* work (IR rules, segments, MC connection, activations). Our automation should focus on depth.

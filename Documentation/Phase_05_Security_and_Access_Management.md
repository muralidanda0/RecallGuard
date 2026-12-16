# Phase 5 – Security and Access Management

## 5.1 Security Requirements and User Access Matrix

**Project:** RecallGuard – Enterprise Product Recall & Quality Complaint Management System  
**Platform:** Salesforce Lightning  
**Phase status:** Security requirements and baseline review completed; implementation and testing pending.  
**Date:** 16 December 2026

### 5.1.1 Objective

The purpose of this subphase is to define who can access RecallGuard, which operations each user can perform, which sensitive fields they can access, and which individual records they may view or modify. This provides the foundation for subsequent Salesforce security configuration while preserving the existing data model, validation rules, record types, layouts, Quick Actions and other application metadata.

### 5.1.2 Scope and Security Principles

RecallGuard follows the principle of least privilege, role-based access, separation of duties, data confidentiality, accountability and controlled record visibility. Access is granted only where required for a user's responsibilities. Normal business users will not receive unnecessary administrative permissions or Delete access. Distributor access is planned but external user provisioning is outside this subphase.

| ID | Requirement | Planned mechanism |
|---|---|---|
| SR-01 | Allow authorized users to access the application | User authentication and licenses |
| SR-02 | Grant minimum job-specific permissions | License-compatible minimum-access profile and Permission Sets |
| SR-03 | Restrict object operations | Object-level CRUD permissions |
| SR-04 | Protect sensitive information | Field-Level Security (FLS) |
| SR-05 | Restrict record visibility | Organization-Wide Defaults (OWD), hierarchy and sharing |
| SR-06 | Separate recall management from approval authority | Restricted permissions and later approval controls |
| SR-07 | Protect compensation and recall expenses | Finance-specific object, field and record access |
| SR-08 | Prevent unauthorized record deletion | No Delete permission for normal business users |
| SR-09 | Maintain accountability | Existing audit and history features, where configured |
| SR-10 | Restrict distributor access to authorized records | Future external access and sharing design |
| SR-11 | Protect customer personal information | FLS and record sharing |
| SR-12 | Restrict administrative capabilities | Existing administrator access; no unnecessary elevated permissions |
| SR-13 | Verify effective permissions | Positive and negative tests using authorized test users |

### 5.1.3 User Personas and License Strategy

| Persona | Responsibility | Planned access model |
|---|---|---|
| System Administrator | Maintain the org, security and configuration | Existing administrator access |
| Customer Support Executive | Register and manage quality complaints | Internal, job-specific access |
| Quality Inspector | Investigate defects and corrective actions | Internal, job-specific access |
| Quality Manager | Manage investigations, recalls and corrective actions | Internal, job-specific access |
| Warehouse Manager | Manage batches, distribution and recovery | Internal, job-specific access |
| Distributor | Coordinate affected products and recovery | Future external access, restricted to authorized distributor records |
| Finance Manager | Manage compensation and recall expenditure | Internal, finance-specific access |
| Senior Management | Monitor operational performance and risk | Internal, read-only operational access |

User license availability was reviewed in Company Information. Actual license assignments must support each persona's required standard and custom objects. Test users will be provisioned only as necessary within available license capacity. No new users or licenses were provisioned in this subphase. Actual license counts are not reproduced here because they have not been supplied in the documentation conversation; refer to the captured baseline evidence.

### 5.1.4 Existing Security Baseline Verification

The existing Salesforce security configuration was reviewed before making changes. The following checks were reported completed by the project implementer.

| Verification | Salesforce Setup navigation | Status |
|---|---|---|
| User license availability | Company Information → User Licenses | Reviewed |
| Existing users and assignments | Users → Users | Reviewed |
| Existing profiles | Profiles | Reviewed |
| Existing roles | Roles → Set Up Roles | Reviewed |
| Existing Permission Sets | Permission Sets | Reviewed |
| Existing Permission Set Groups | Permission Set Groups | Reviewed |
| Existing default access and sharing | Sharing Settings | Reviewed |

The screenshots in Section 5.1.11 provide the baseline record of actual settings. No Salesforce security settings were intentionally modified during this review.

### 5.1.5 Object-Level Security – Proposed CRUD Matrix

**Legend:** C = Create; R = Read; U = Update (Edit); D = Delete; — = No access. These are planned maximum job-specific object permissions, not current effective permissions. Record-level sharing and FLS will further restrict access.

| Object API name | Admin | Support | Inspector | Quality Mgr | Warehouse | Distributor* | Finance | Senior Mgmt |
|---|---|---|---|---|---|---|---|---|
| `Account` | CRUD | R | R | R | R | R | R | R |
| `Contact` | CRUD | R | R | R | R | R | R | — |
| `Product2` | CRUD | R | R | R | R | R | R | R |
| `Product_Batch__c` | CRUD | R | R | R | CRU | R | R | R |
| `Batch_Distribution__c` | CRUD | R | R | R | CRU | R | R | R |
| `Case` | CRUD | CRU | R | R | — | — | R | R |
| `Quality_Investigation__c` | CRUD | — | CRU | CRU | — | — | — | R |
| `Product_Recall__c` | CRUD | R | R | CRU | R | R | R | R |
| `Recall_Item__c` | CRUD | R | R | CRU | R | R | R | R |
| `Product_Recovery__c` | CRUD | R | R | R | CRU | R | R | R |
| `Compensation__c` | CRUD | R | — | — | — | — | CRU | — |
| `Corrective_Action__c` | CRUD | — | CRU | CRU | R | — | — | R |
| `Recall_Expense__c` | CRUD | — | — | — | — | — | CRU | — |

\* Distributor permissions are a future target, not a grant of access. External licensing, supported objects and record isolation must be validated before provisioning. Support's read access to Compensation is intended for necessary nonfinancial status information only; sensitive fields remain restricted. Review all proposed permissions for actual business necessity before granting them. Existing required-field, relationship, and validation dependencies must also be checked during implementation.

### 5.1.6 Field-Level Security Requirements

| Information category | Planned edit access | Planned read access |
|---|---|---|
| Customer contact information | Administrator or explicitly authorized staff | Authorized operational users only |
| Investigation findings and root cause | Quality Inspector, Quality Manager | Authorized quality users and management |
| Risk assessment | Authorized quality users | Relevant authorized operational users |
| Recall approval information | Authorized approver or controlled automation | Relevant authorized users |
| Batch and distribution information | Warehouse Manager | Relevant authorized operational users |
| Recovery verification | Authorized warehouse personnel | Relevant authorized operational users |
| Compensation amount and unit rate | Finance Manager | Authorized finance personnel |
| Payment and settlement references | Finance Manager | Authorized finance personnel |
| Recall expense amount | Finance Manager | Authorized finance personnel |
| Corrective action information | Quality Inspector, Quality Manager | Relevant authorized users |

FLS will be configured against the actual deployed field API names in Phase 5.7. Required fields and existing business rules must remain usable. Approval authority is not enforceable through FLS alone; approval or other controlled business logic will be addressed separately.

### 5.1.7 Organization-Wide Defaults – Proposed Baseline

| Object API name | Proposed internal default |
|---|---|
| `Account` | Private |
| `Contact` | Controlled by Parent, subject to account access requirements |
| `Product2` | Verify supported sharing options before configuration |
| `Product_Batch__c` | Private |
| `Batch_Distribution__c` | Private |
| `Case` | Private |
| `Quality_Investigation__c` | Private |
| `Product_Recall__c` | Private |
| `Recall_Item__c` | Private |
| `Product_Recovery__c` | Private |
| `Compensation__c` | Private |
| `Corrective_Action__c` | Private |
| `Recall_Expense__c` | Private |

These are target settings, not verified current OWD values. Phase 5.2 will verify supported settings, dependencies and impact before applying changes. Existing lookup relationships will be preserved. Sharing will selectively grant necessary access across related records. External defaults will remain restrictive wherever supported; no external access is being enabled in this subphase.

### 5.1.8 Proposed Role Hierarchy

```text
Senior Management
├── Customer Support Executive
├── Quality Manager
│   └── Quality Inspector
├── Warehouse Manager
└── Finance Manager
```

System Administrator retains existing administrative access independently of this hierarchy. Distributor is a future external persona and is not included in the proposed internal hierarchy. Hierarchy-based access must be reviewed for confidential custom objects. A role does not independently grant object permissions.

### 5.1.9 Proposed Permission Sets and Groups

| Permission Set label | Proposed API name |
|---|---|
| RecallGuard Base Access | `RG_Base_Access` |
| RecallGuard Customer Support | `RG_Customer_Support` |
| RecallGuard Quality Inspection | `RG_Quality_Inspection` |
| RecallGuard Quality Management | `RG_Quality_Management` |
| RecallGuard Warehouse Operations | `RG_Warehouse_Operations` |
| RecallGuard Finance Management | `RG_Finance_Management` |
| RecallGuard Management Read Only | `RG_Management_Read_Only` |

| Permission Set Group label | Proposed API name |
|---|---|
| RecallGuard Customer Support Group | `RG_Customer_Support_Group` |
| RecallGuard Quality Inspector Group | `RG_Quality_Inspector_Group` |
| RecallGuard Quality Manager Group | `RG_Quality_Manager_Group` |
| RecallGuard Warehouse Manager Group | `RG_Warehouse_Manager_Group` |
| RecallGuard Finance Manager Group | `RG_Finance_Manager_Group` |
| RecallGuard Senior Management Group | `RG_Senior_Management_Group` |

These names are reserved design proposals. Create only the necessary sets and groups after checking existing configurations and available licenses. A minimum-access profile will be used where compatible. Profiles and assigned Permission Sets must be evaluated together because permissions are additive. Unnecessary View All Data, Modify All Data, View All Records, Modify All Records, user-management, customization, API and deletion privileges must not be granted to normal business users.

### 5.1.10 Security Test Plan

All tests below are planned; no actual security enforcement test has been executed in Phase 5.1. Allowed operations assume appropriate record access, valid input and all other required permissions. External access tests remain deferred until provisioning is in scope.

| Test ID | Persona | Scenario | Expected result | Status |
|---|---|---|---|---|
| SEC-001 | Support | Create quality complaint | Allowed | Planned |
| SEC-002 | Support | Create product recall | Denied | Planned |
| SEC-003 | Support | Edit compensation amount | Denied | Planned |
| SEC-004 | Inspector | Create quality investigation | Allowed | Planned |
| SEC-005 | Inspector | Approve product recall | Denied | Planned |
| SEC-006 | Inspector | View recall expenses | Denied | Planned |
| SEC-007 | Quality Manager | Create product recall | Allowed | Planned |
| SEC-008 | Quality Manager | Update corrective action | Allowed | Planned |
| SEC-009 | Quality Manager | Edit compensation amount | Denied | Planned |
| SEC-010 | Warehouse | Create product batch | Allowed | Planned |
| SEC-011 | Warehouse | Update product recovery | Allowed | Planned |
| SEC-012 | Warehouse | Create compensation | Denied | Planned |
| SEC-013 | Finance | Create compensation | Allowed | Planned |
| SEC-014 | Finance | Create recall expense | Allowed | Planned |
| SEC-015 | Finance | Edit quality investigation | Denied | Planned |
| SEC-016 | Senior Management | View authorized recall records | Allowed | Planned |
| SEC-017 | Senior Management | Modify recall record | Denied | Planned |
| SEC-018 | Business User | Delete a business record | Denied | Planned |
| SEC-019 | Business User | Access unauthorized private record | Denied | Planned |
| SEC-020 | Distributor | Access authorized own distribution | Allowed | Deferred |
| SEC-021 | Distributor | Access another distributor's records | Denied | Deferred |
| SEC-022 | Administrator | Manage security configurations | Allowed | Planned |
| SEC-023 | Business User | Modify Permission Sets | Denied | Planned |
| SEC-024 | Unauthorized User | Access restricted financial fields through reports | Denied | Planned |

Record the actual result, pass/fail status and screenshot evidence during Phase 5.9. Approval-related tests may require the corresponding approval control to be implemented before execution.

### 5.1.11 Documentation Evidence

Store the following screenshots under `Screenshots/Phase_05/5.1_Security_Requirements/`. Capture or redact sensitive details before publishing. The relative links below assume this Markdown file is located under `Documentation/` and the screenshot filenames match exactly.

#### Figure 5.1-01 – User License Availability

![User license availability](../Screenshots/Phase_05/5.1_Security_Requirements/5.1.01_User_License_Availability.png)

#### Figure 5.1-02 – Existing Users

![Existing users](../Screenshots/Phase_05/5.1_Security_Requirements/5.1.02_Existing_Users.png)

#### Figure 5.1-03 – Existing Profiles

![Existing profiles](../Screenshots/Phase_05/5.1_Security_Requirements/5.1.03_Existing_Profiles.png)

#### Figure 5.1-04 – Existing Role Hierarchy

![Existing role hierarchy](../Screenshots/Phase_05/5.1_Security_Requirements/5.1.04_Existing_Role_Hierarchy.png)

#### Figure 5.1-05 – Existing Permission Sets

![Existing Permission Sets](../Screenshots/Phase_05/5.1_Security_Requirements/5.1.05_Existing_Permission_Sets.png)

#### Figure 5.1-06 – Existing Permission Set Groups

![Existing Permission Set Groups](../Screenshots/Phase_05/5.1_Security_Requirements/5.1.06_Existing_Permission_Set_Groups.png)

#### Figure 5.1-07 – Existing Sharing Settings

![Existing Sharing Settings](../Screenshots/Phase_05/5.1_Security_Requirements/5.1.07_Existing_Sharing_Settings.png)

### 5.1.12 Result and Completion Criteria

Security requirements, user personas, a proposed CRUD matrix, sensitive field requirements, record visibility requirements, role hierarchy, Permission Set strategy and a positive/negative security test plan have been documented. The project implementer has reported completion of the existing security baseline review.

No new users, profiles, roles, Permission Sets, Permission Set Groups, OWD changes or sharing rules were implemented. No Salesforce metadata retrieval or deployment was necessary. Actual security configurations and restricted-user testing will be completed in subsequent subphases.

Phase 5.1 is complete once the baseline evidence is stored, this documentation is reviewed and the documentation-only commit is pushed to the existing GitHub repository.

**Next subphase:** 5.2 – Organization-Wide Defaults (OWD).

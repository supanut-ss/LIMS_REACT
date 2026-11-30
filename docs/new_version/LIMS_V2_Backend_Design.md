# LIMS V2 - Target Design: Database + .NET Backend

> Status: design draft for review · 2026-11-25, naming + sec revision 2026-11-28
> Target stack: **ASP.NET Core Web API on .NET** (same major version as BS-Platform services, currently .NET 9; .NET 10 LTS when the platform moves), **EF Core**, **SQL Server 2019+**, **React** frontend (out of scope here - this document defines everything the frontend will call). Runs as a BS-Platform service behind the Ocelot gateway; authentication by **BS-API-Secure** on schema `sec`.
> Based on: the legacy system's real behaviour as read from source (`LIMS_AJT_NK/WMS_NEW.Access`, `InterfaceLabX`, DB views/SPs on `LIMS_NK`).
> Companion files: [LIMS_V2_Database_Create.sql](LIMS_V2_Database_Create.sql) (create script, core modules: 40 LIMS tables + 20 `sec` tables, verified in a scratch LocalDB; optional modules generated later) · [LIMS_V2_Naming_Convention.md](LIMS_V2_Naming_Convention.md) (rules taken from WCS on `.44`, sec reuse) · [LIMS_V2_BS_Platform_Alignment.md](LIMS_V2_BS_Platform_Alignment.md) (how LIMS plugs into BS-Platform: DynamicController vs LIMS commands, Jasper, Notification, Import) · [LIMS_V2_Data_Dictionary.md](LIMS_V2_Data_Dictionary.md) · [LIMS_NK_Normalization_Tuning_Analysis.md](LIMS_NK_Normalization_Tuning_Analysis.md) · [LIMS_NK_Schema_Reference.md](LIMS_NK_Schema_Reference.md) (legacy schema).

---

## Contents

1. [Goals and principles](#1-goals-and-principles)
2. [How the legacy system works (as-is)](#2-how-the-legacy-system-works-as-is)
3. [Why the legacy system is slow](#3-why-the-legacy-system-is-slow)
4. [Target data model](#4-target-data-model)
5. [Workflow engine (state machines)](#5-workflow-engine-state-machines)
6. [Core algorithms re-designed for performance](#6-core-algorithms-re-designed-for-performance)
7. [Backend architecture (.NET)](#7-backend-architecture-net)
8. [API design](#8-api-design)
9. [Performance design and budgets](#9-performance-design-and-budgets)
10. [Security, e-signature and audit](#10-security-e-signature-and-audit)
11. [Integrations and background jobs](#11-integrations-and-background-jobs)
12. [Reporting and dashboards](#12-reporting-and-dashboards)
13. [Operations: logging, monitoring, deployment](#13-operations-logging-monitoring-deployment)
14. [Migration and rollout](#14-migration-and-rollout)
15. [Decisions to confirm](#15-decisions-to-confirm)

---

## 1. Goals and principles

| Goal | Measure |
|---|---|
| Keep every business rule the plant relies on today | All rules in §2.3 implemented and covered by tests |
| Much faster daily screens | Work queues p95 < 300 ms, submit/approve p95 < 300 ms, QC Center receive (incl. test plan) p95 < 500 ms - see §9 |
| One code path for RM / Bulk-IP / FG / Special Test / Swab / Waste water | Stage is data (`stage_code`), not a copied table/page/class |
| New test method or frequency without code/DDL | Insert rows into `lab.t_lab_test_method`, `lab.t_lab_test_parameter`, `lab.t_lab_frequency_rule` |
| Audit-ready | Immutable `wf.t_wf_action_log`, e-signature on approval steps, no physical delete of GxP records |

Design principles:

1. **Data-driven, not copy-driven**: stage, test method, frequency, workflow steps and transitions are rows.
2. **Write once, read cheap**: derived state (`current_step_id`, `coa_status`, `analysis_status`, counters) is maintained when it changes, so read screens never aggregate history.
3. **One transaction per user action, ≤ 3 database round trips** for the common commands.
4. **One LIMS service inside BS-Platform, modular inside**: LIMS is a single deployable API (`bs_lims_api`, project `BS-API-Lims`) behind the platform's Ocelot gateway, next to the existing platform services (BS-API-Secure for login/JWT, Notification, Report Manager, Import-Export). Inside, LIMS keeps strict module boundaries (Receiving, Lab, Workflow, COA, NC, IQC ...) but is not split further into its own microservices (team size, single database, transactional workflows).
5. **Integrations are asynchronous and idempotent** (inbox/outbox), never linked servers or UI timers.

---

## 2. How the legacy system works (as-is)

### 2.1 Modules and screens

| Module | Legacy screens (WMS_NEW) | Legacy tables |
|---|---|---|
| RM / PM inbound QC | `Transaction/InboundReceive` → `InboundReceiveWHS` → `QAQC/QCCenter` (+`QCCenterSupervisor`) → `Lab/*Lab` → `Lab/*Review` → `QAQC/QCSupervisor` · `QCCoa`/`QACoa` → `QCSupervisor`/`QASupervisor` → `QMR/QMRReview` | `t_lims_inbound_receive`, `t_lims_qaqc_scan`, `t_lims_qaqc_analysis_test`, `t_lims_lab_*`, `t_lims_transaction` |
| Bulk / IP | `Production/BPReceive` → `BPReceiveSupervisor` → `QCBulk/QCCenterBulk` → `LabBulk/*` → `QCBulk/QCSupervisorBulk` → `QMRBulk/QMRReviewBulk`; `ProcessControl/BPProcessControl` → `BPProcessControlApproval` | `*_bulk` copies, `t_lims_qaqc_process_control_bulk_*` |
| FG | `Production/FGReceive` → `FGReceiveSupervisor` → `QCFG/QCCenterFG` → `LabFG/*` → `QCFG/QCSupervisorFG` → `QMRFG/QMRReviewFG`; `ProcessControl/FGProcessControl` → `FGProcessControlApproval` | `*_fg` copies, `t_lims_qaqc_process_control_fg_*`, `t_lims_interface_fg_to_wms` |
| Customer COA | `COA/CoaReport` → `CoaReportReview` → `CoaReportApprove` (and `COAFG/*`) | `t_lims_coa*` |
| Special Test (ST) | `ST/Request/RequestHeader` → `RequestHeaderSupervisor` → `ST/Receive/SpecialTestReceive` → `...Supervisor` → `ST/Lab/*` → `ST/LabReviewer/*` → `ST/QcSupervisor` → `ST/QcManager` → `ST/ViewReport` | `t_st_*`, `t_st_sw_*` |
| Swab (sanitation) | `Swab/SwabPlan` → `SwabReceive` → `SwabReceiveSupervisor` → `SwabQC/SwabLab` → `SwabLabReviewer` → `SwabQCSupervisor` | `t_sw_swab_*`, `t_sw_lab_*` |
| Waste water | `WasteWater/WasteWaterRequest` → `WasteWaterReceive` → `...Supervisor` → `...ReceiveQC` → `WasteWaterQC/WasteWaterLab` → `...Reviewer` → `...QCSupervisor` | `t_sw_waste_water_*`, `t_sw_lab_chemical_*` |
| NC (non-conformance) | `Approve/RequestDocument` → `Approve/Approval` (route levels, conditions, building judgement) → `Approve/History` | `t_nc_*` |
| IQC | `IQC/Standard/*` (BOD, COD, KF, MSG, NaCl, NT, Oil, pH), `IQC/Instrument/*`, `IQC/Micro/*`, `IQC/Duplicate`, `IQC/QcSample` | `t_iqc_*` |
| Reserve sample (Inventory branch) | reserve, issue request, disposal request | `t_inv_*` |
| Masters | `MasterData/LIMS/*` (AnalysisMethod, ManageMethodItem, ManageProcessControl, PrefixLimit, StaffSignature, QmrSignature ...), `MasterData/ST/*`, `MasterData/SW/*`, `MasterData/NC/*` | many copies (see analysis doc §2.1) |
| Dashboards | `DashBoard/*` (lab performance, productivity, abnormal result, NC charts) | views on transactional tables |
| Interfaces | `InterfaceLabX` (WinForms timer reading instrument CSV), `usp_lims_receive_interface` (pull WMS receipts over linked server `10.232.50.55`), FG → WMS table, OCR | `t_host_lims_*`, `t_interface_*` |

### 2.2 RM lot life-cycle (the reference flow - Bulk and FG follow the same shape)

```
WMS receipt (linked server pull)
   │ usp_lims_receive_interface
   ▼
[1] Inbound Receive (WH receiver)         t_lims_inbound_receive.approve_status = PASS
   │ "Inbound Receive / Submit to WH Supervisor"
   ▼
[2] WH Supervisor                          supervisor_submit_status
   │ "WH Supervisor / Submit to QMR" ──► QMR.AutoApprove() (items needing no QC)
   │ auto-receive at QC Center if: fresh food & not 1st lot of month, or JP lot with external refer lot
   ▼
[3] QC Center receive (scan sample parts)  t_lims_qaqc_scan.qc_center_status = COMPLETED, lims_scaned = 'Chemical,Microbio,...'
   │ ReferLotGuard: block if the period's first lot is not received yet
   │ "Auto Add Method": create one analysis test per spec whose frequency applies (§2.3 BR-01)
   │ copy results from first lot for refer frequencies (BR-02)
   │ "QC_Center / Submit to Lab Analysis"
   ▼
[4] Lab (tester) enters raw data per lab form (t_lims_lab_<test>) → result
   │ "Tester / Submit to Reviewer"
[5] Reviewer  PASS → next | NOT PASS → RECHECK back to tester (lab form status = RECHECK)
   │ "Reviewer / Submit to Supervisor"
[6] QC Supervisor per test: PASS / NOT PASS (is_supervisor_submit_status) | RECHECK back to tester
   │ "Supervisor / Submit to QMR"  ──► QMR.AutoApprove()
   │
   │ parallel track (if item requires supplier COA):
   │   QC COA → QC Supervisor   or   QA COA → QA Supervisor   (t_lims_qaqc_scan.qc_coa_* / qa_* columns)
   │   ──► QMR.AutoApprove()
   ▼
[7] QMR  auto decision (BR-05) or manual: APPROVE / QUARANTINE N/C / RECHECK (analysis and/or COA)
```

Every arrow writes one row into `t_lims_transaction` (strings for `transaction_type`/`log_type`) plus, for tests, one row into `t_lims_qaqc_analysis_transaction`.

### 2.3 Business rules extracted from code (must be preserved)

| ID | Rule | Legacy source |
|---|---|---|
| **BR-01** | **Test plan by frequency.** At QC Center receive, for each active spec of (item, supplier) the test is created if its frequency applies to this lot: always `1/L`, `1/1L`, `1/M (Com)`; `1/Y` first lot of year; `1/M` first lot of month; `1/W` first lot of week (week = `GetWeekOfYear(FirstDay, Monday)`); `1/L*` first lot of the day whose lot number ends with `01` (or no such lot yet); Bulk/FG also `1/D` first lot of the mfg-date (by lot number) and `1/5L`, `1/10L`, `1/30L` (every n-th lot of the year, plus the first lot). Scope = item + supplier (RM) or item + warehouse + line (Bulk/FG). "First" = earliest receipt create date (day), then lowest lot number. | `QAQC/QCCenter.cs:1002-1076`, `QCFG/QCCenterFG.cs:749-864`, `QCBulk/QCCenterBulk.cs` |
| **BR-02** | **Refer lot.** For `1/Y`, `1/M`, `1/W`, `1/L*`, `1/D` specs that do not apply to a non-first lot, a test row is still created that copies the result of the first lot (`ref_analysis_test_id`, remark "Refer Lot : x", tester-submitted). If the first lot has no such test, an own pending test is created. | `QCCenter.cs:1134-1243` (`AddReferTest`) |
| **BR-03** | **Refer-lot guard.** A lot cannot be QC-received while the first lot it refers to is not received yet; in a multi-select receive, blocked lots are retried after the others. | `QAQC/ReferLotGuard.cs`, `QCCenter.SupervisorReceive` |
| **BR-04** | **Auto receive.** After WH supervisor submit: fresh-food items skip manual QC Center receive except the first lot of the month; JP warehouse lots with an external refer lot are auto-received and copy results from that lot (`AutoReferAnalysis`). | `InboundReceiveWHS.cs:524-563` |
| **BR-05** | **QMR auto decision.** When QMR status is pending (`QUARANTINE`/`RECHECK`) and the lot is not on hold: if COA track and analysis track are both finished → `QUARANTINE N/C` if any NOT PASS or contaminant; `APPROVE` if all PASS/N-A and no contaminant. COA track = N/A when item needs no COA; analysis track = N/A when item needs no analysis or is special-low-risk with no tests. Signed with the active QMR signature, remark "Auto Approve By System". | `QMR/QMRReview.cs:222-314`, view `v_lims_qmr_review` |
| **BR-06** | **Recheck semantics.** Reviewer NOT PASS → tester flag reset, lab form status `RECHECK`. Supervisor NOT PASS → tester + reviewer reset. Tester re-submit clears a previous reviewer/supervisor rejection. QMR RECHECK can reopen the analysis track (clear supervisor decisions) and/or the COA track (clear QC/QA supervisor). | `QAQC/AnalysisTest.cs:118-266`, `QMRReview.cs:129-173` |
| **BR-07** | **Edit/recheck before and after receive.** QC Center Supervisor can send a record back to Receive (status rollback to PENDING/CHECKING) before the sample is received; after receive, edit limited fields (RM: lot, qty, external lot; Bulk: shift, lot, mfg date, qty; FG: + machine). | Requirements L-14, L-15 |
| **BR-08** | **FG receive validation.** Bulk lot must exist for the bulk item (except items configured as no-bulk - legacy hard-codes F112/F242/F243/F258 and warehouse `JP(FG)`); duplicate = same lot + warehouse + item + packing machine + shift in the same year; QR content must match item, lot, machine, shift, packing date. | `Production/FGReceive.cs:36-89`, L-08, L-12 |
| **BR-09** | **Process control auto-add.** When Bulk/FG receive is submitted, one process-control test is created per active process-control spec of the item; result prefilled with the standard when prefix limit is `NONE`, else `PASS`. Missing spec for an item flagged as process-control = error. | `FGReceive.cs:400-519`, `BPReceive.AutoInsertProcessControl` |
| **BR-10** | **Packaging (PM) lots** get a packing-inspection worksheet per test at receive; sampling type "Packaging Inspection". | `QCCenter.cs:1103-1118` |
| **BR-11** | **Spec snapshot.** The test keeps the limit text, prefix, unit and frequency that were valid at creation. | `QCCenter.cs:1091-1099` |
| **BR-12** | **Delete cascade** of a receipt removes scan, tests, lab forms and documents, logging a "Delete ..." transaction. | `InboundReceiveWHS.cs:300-457` |
| **BR-13** | **Instrument results** (LabX CSV: pH, LOD/moisture, NaCl incl. weight/standard/duplicate, fat, MSG, dry basis, KF, pH meter, repeatability) are matched by barcode to the RM/Bulk/FG/ST lab form and auto-filled. | `InterfaceLabX/fmr_Main.cs` |
| **BR-14** | **User data scope.** Receivers/supervisors only see lots of warehouses they are mapped to (`t_wms_wh_user`); ST/SW users by building. | `InboundReceiveWHS.cs:52-56` |

### 2.4 Status vocabulary seen in data

| Where | Values |
|---|---|
| Receipt / supervisor | `PENDING`, `PASS`, `DELETE`, `RECHECK` |
| QC Center | `CHECKING`, `COMPLETED` |
| Test (supervisor) | `PASS` 194,136 · `NOT PASS` 2,455 · `NULL` 371 |
| Lab form | `PENDING`, `SUBMIT`, `RECHECK`, `RECHECK (REPEAT)`, `COMPLETED` |
| QMR | `QUARANTINE`, `RECHECK`, `APPROVE`, `QUARANTINE N/C` |
| `t_lims_transaction` | 41 (type, log_type) combinations, e.g. `Tester / Submit to Reviewer` |

---

## 3. Why the legacy system is slow

| # | Pattern | Example | Effect | V2 fix |
|---:|---|---|---|---|
| P1 | Load whole history into memory to decide "first lot" | `v_lims_qaqc_scan.Where(item, supplier).ToList()` then filter by year/month/week in C# (`QCCenter.cs:1002`, `ReferLotGuard.cs:35`) - repeated 3 times per receive | Cost grows with history; the view itself joins receipts + scans + masters | `lab.t_lab_frequency_counter` - one PK seek per period (§6.2) |
| P2 | Heavy view per row | `v_lims_qaqc_scan_fg` computes `ROW_NUMBER()` over the whole FG table and calls scalar UDF `usf_lims_fg_analysis_all_method` per row | Full scan + row-by-row UDF on every queue load | `seq_in_year` stored at create; judgement stored on test |
| P3 | Re-aggregate to decide QMR | `AutoApprove` reads `v_lims_qmr_review` (UNION + GROUP BY over all tests of the lot) after **every** submit | Extra seconds per click at peak | Roll-up counters on `lab.t_lab_receipt` updated in the same statement as the test change (§6.4) |
| P4 | N+1 queries and many `SaveChanges()` | per selected row: read receipt, item_rm, wh_item, method, scan; `SaveChanges()` several times inside loops | 10-30 round trips per lot, partial commits on error | One transaction, set-based reads, single `SaveChanges()` |
| P5 | Giant switch over lab tables | `RecheckResult` - one `if` per chemical/micro/sensory table (`AnalysisTest.cs:268+`) | Slow to change, easy to miss a table | Generic `lab.t_lab_test_run.run_status` |
| P6 | Random GUID keys + no FK indexes | 99 % fragmentation, key lookups | IO amplification | Identity keys + indexed FKs |
| P7 | String statuses everywhere | `transaction_type`, `is_active = 'YES'` | Larger rows, non-SARGable mixes | `bit` flags; status `varchar` words + CHECK (no free text) |
| P8 | Polling integrations | WinForms timer for LabX, SQL linked-server pull from WMS | Locks, no retry/observability | Hosted workers + inbox/outbox |

---

## 4. Target data model

Create script: [LIMS_V2_Database_Create.sql](LIMS_V2_Database_Create.sql) - full design **78 tables = 58 LIMS + 20 `sec`** (legacy 506 + Security DB), 102 FKs, 32 sequences; the create script builds only the **core: 60 tables = 40 LIMS + 20 `sec`**, 68 FKs, 20 sequences - the 18 tables of optional modules (Special Test, NC incl. `wf.t_wf_step_condition`/`t_wf_approval_task`, IQC, Reserve sample, LabX/OCR) are generated with `--with Ox` when the module starts ([LIMS_V2_Implementation_Plan.md](LIMS_V2_Implementation_Plan.md) §4). Naming follows WCS (`<schema>.t_<module>_<entity>`, `PK_/FK_/DF_/CK_/UX_/IX_<table>_...`) - see [LIMS_V2_Naming_Convention.md](LIMS_V2_Naming_Convention.md). Created successfully in a scratch LocalDB database (not on any existing server).

| Schema | Tables | Purpose |
|---|---:|---|
| `sec` | 20 | **reused from WCS unchanged**: users, user groups, menus + group-menu permissions, refresh tokens, sessions, activity/process logs, resources (TH/EN), combobox lists, email repository, schedule jobs, barcode formats |
| `mst` | 13 | `t_mst_uom`, `t_mst_partner`, `t_mst_item` (+`_qc_profile`, `_partner`, `_relation`), `t_mst_location` (with `flow_code`), `t_mst_equipment`, `t_mst_user_profile`, `t_mst_user_location`, `t_com_attachment`, `t_com_config`, `t_com_running` |
| `lab` | 17 | `t_lab_test_method`, `_test_parameter`, `_mpn_reference`, `_frequency_rule`, `_frequency_counter`, `_spec`, `_sampling_plan(+_item)`, `_receipt`, `_sample`, `_sample_part`, `_document_review`, `_test`, `_test_run`, `_test_measurement`, `_special_request(+_item)` |
| `wf` | 6 | `t_wf_workflow`, `_workflow_step` (→ `sec` menu), `_transition`, `_step_condition`, `_approval_task`, `_action_log` |
| `coa` | 4 | `t_coa_template`, `_template_item`, `_certificate`, `_certificate_line` |
| `nc` | 4 | `t_nc_document`, `_document_item`, `_item_disposition`, `_email_template` |
| `iqc` | 3 | `t_iqc_check_run`, `_check_measurement`, `_acceptance_standard` |
| `inv` | 4 | `t_inv_reserve_sample`, `_request`, `_request_item`, `_transaction` |
| `intg` | 6 | `t_intg_instrument_reading`, `_message_log`, `_inbox`, `_outbox`, `_ocr_result(+_item)` |
| `rpt` | 1 | `t_rpt_daily_lab_summary` |

### 4.1 Mapping the legacy flow onto V2 tables

```
WMS ─► intg.t_intg_inbox ─► lab.t_lab_receipt (stage RM)              [1][2] WH receive / supervisor
                         │ requires_coa / requires_analysis snapshot from mst.t_mst_item_qc_profile
                         ├─► lab.t_lab_document_review (QC | QA)  COA track
                         └─► lab.t_lab_sample ─► lab.t_lab_sample_part  [3] QC Center scan (one row per sampling type)
                                  └─► lab.t_lab_test (one per applicable lab.t_lab_spec; origin A/R/M/P)
                                         └─► lab.t_lab_test_run (attempt / repeat) ─► lab.t_lab_test_measurement (raw values)
every action ─► wf.t_wf_action_log (root_receipt_id = lot)       steps [4]..[7]
pending work ─► entity.current_step_id (+ wf.t_wf_approval_task for named approvers, e.g. NC)
QMR decision ─► lab.t_lab_receipt.qmr_status ─► intg.t_intg_outbox (LOT_RELEASED / LOT_QUARANTINED) ─► WMS
```

| Legacy column group | V2 location |
|---|---|
| `approve_*`, `supervisor_submit_*`, `qmr_review_*` (receipt) | `lab.t_lab_receipt.current_step_id`, `qmr_status`, `qmr_by`, `qmr_date` + `wf.t_wf_action_log` |
| `qc_center_*`, `lims_scaned` (scan) | `lab.t_lab_sample` + `lab.t_lab_sample_part` + action log |
| `qc_coa_*`, `qc_supervisor_*`, `qa_coa_*`, `qa_supervisor_*` (scan) | `lab.t_lab_document_review` (QC / QA) + action log |
| `is_tester_*`, `is_reviewer_*`, `is_supervisor_*`, `is_manager_*` (test) | `lab.t_lab_test.current_step_id`, `judgement` + action log |
| `standard_result`, `prefix_limit`, `test_unit`, `frequency_type` (test) | `lab.t_lab_test.spec_id` → immutable `lab.t_lab_spec` version |
| `ref_analysis_test_id` | `lab.t_lab_test.refer_test_id`, `test_origin = 'REFER'` |
| lab form `status`, `recheck_round`, `is_repeat` | `lab.t_lab_test_run.run_status`, `run_no`, `is_repeat` |
| `sequence_lot_year` (computed in view) | `lab.t_lab_receipt.seq_in_year` (stored) |
| `wh_id = 'RM' / 'PM' / 'JP' / 'JP(FG)'` hard-coded | `mst.t_mst_location.flow_code` + `mst.t_mst_item_qc_profile.is_fresh_food / requires_bulk_link` |

### 4.2 Status values (UPPERCASE words + CHECK constraint, WCS style)

The values reuse the words users already see in legacy LIMS, so screens, reports and the ETL keep the same vocabulary.

| Column | Allowed values |
|---|---|
| `t_lab_receipt.receipt_status` | `OPEN`, `RELEASED`, `QUARANTINED`, `DELETED` |
| `t_lab_receipt.coa_status` | `N/A`, `PENDING`, `PASS`, `NOT PASS` |
| `t_lab_receipt.analysis_status` | `N/A`, `PENDING`, `PROCESSING`, `PASS`, `NOT PASS` |
| `t_lab_receipt.qmr_status` | `PENDING`, `APPROVE`, `QUARANTINE N/C`, `RECHECK` |
| `t_lab_sample.qc_center_status` | `CHECKING`, `COMPLETED` |
| `t_lab_test.judgement` / `t_lab_document_review.review_result` | `PASS`, `NOT PASS` (`N/A` for tests) |
| `t_lab_test.test_origin` | `AUTO`, `MANUAL`, `REFER`, `PROCESS` |
| `t_lab_test_run.run_status` | `PENDING`, `SUBMIT`, `RECHECK`, `COMPLETED` |
| `t_lab_special_request.request_status` | `DRAFT`, `SUBMITTED`, `LAB ANALYZE`, `WAITING APPROVE`, `FINISH`, `CANCELLED` (L-17) |

Workflow position is not a status: it is `current_step_id` → `wf.t_wf_workflow_step`. TH/EN display texts come from `sec.t_com_resource`; user-maintained dropdowns from `sec.t_com_combobox_item`.

---

## 5. Workflow engine (state machines)

### 5.1 Model

- `wf.t_wf_workflow` - one per (entity type × stage), e.g. `RM_RECEIPT`, `BULK_RECEIPT`, `FG_RECEIPT`, `TEST_ANALYSIS`, `PROCESS_CONTROL`, `COA_REVIEW_QC`, `COA_REVIEW_QA`, `CUSTOMER_COA`, `ST_REQUEST`, `SWAB`, `WASTE_WATER`, `NC_DOCUMENT`, `IQC_CHECK`, `INV_REQUEST`.
- `wf.t_wf_workflow_step` - ordered steps with the role allowed to act.
- `wf.t_wf_transition` - `(from_step, action) → to_step` + optional `guard_code` + `requires_esign`. **If no row exists, the action is rejected** (HTTP 409). This replaces scattered `if (status == "...")` logic.
- `wf.t_wf_action_log` - append-only audit of every executed transition, keyed by entity and by lot (`root_receipt_id`).
- `wf.t_wf_approval_task` - only for steps routed to named people (NC route levels, building judgements). Step queues for roles do not need task rows: the queue is `WHERE current_step_id = @step`.

### 5.2 Workflows seeded from legacy behaviour

**RM / PM / JP receipt** (`RM_RECEIPT`)

| Step | Role | Actions → next step | Guards / side effects |
|---|---|---|---|
| `WH_RECEIVE` | WH_RECEIVER | `SUBMIT` → `WH_SUPERVISOR` · `DELETE` → end | remark required if appearance/contaminant/metal flagged |
| `WH_SUPERVISOR` | WH_SUPERVISOR | `SUBMIT` → `QC_CENTER` (or `QMR` if item needs no QC) · `DELETE` | BR-04 auto receive; runs QMR evaluation |
| `QC_CENTER` | QC_CENTER | `RECEIVE` → `IN_LAB` · `RECHECK` → `WH_RECEIVE` (BR-07) · `DELETE` | BR-03 guard, BR-01/02 test plan, creates document_review rows |
| `IN_LAB` | system | (moves automatically when all tests closed and COA track finished) → `QMR` | roll-up driven |
| `QMR` | QMR | `APPROVE` · `QUARANTINE` · `RECHECK_ANALYSIS` → `IN_LAB` · `RECHECK_COA` → `IN_LAB` | BR-05 auto decision; e-sign; outbox event |
| `RELEASED` / `QUARANTINED` | - | terminal | |

**Test analysis** (`TEST_ANALYSIS`, used by RM/Bulk/FG/ST/Swab/WW tests)

| Step | Role | Actions |
|---|---|---|
| `TESTER` | TESTER (lab group by `analysis_group`) | `SUBMIT` → `REVIEWER` |
| `REVIEWER` | REVIEWER | `PASS` → `SUPERVISOR` · `RECHECK` → `TESTER` |
| `SUPERVISOR` | QC_SUPERVISOR | `PASS` / `NOT_PASS` → closed (judgement `PASS` / `NOT PASS`) · `RECHECK` → `TESTER` |
| `MANAGER` (ST only) | QC_MANAGER | `APPROVE` → closed · `RECHECK` → `TESTER` |

Refer tests (`test_origin = 'REFER'`) are created directly at `REVIEWER` with the copied result (legacy: tester-submitted).

"Role" in these tables = the `sec` menu of the screen that performs the step (`t_wf_workflow_step.menu_id`). A user may act when the user group in `sec.t_com_user_group_menu` has `is_edit_view = 1` for that menu (`is_delete_view` for DELETE actions), plus the location scope in `mst.t_mst_user_location`.

**COA review** (`COA_REVIEW_QC` / `COA_REVIEW_QA`): `QC_COA` (or `QA_COA`) `SUBMIT` → `QC_SUPERVISOR` (or `QA_SUPERVISOR`) `PASS`/`NOT_PASS`/`RECHECK`.

**Bulk / FG receipt**: `PROD_RECEIVE` → `PROD_SUPERVISOR` (BR-09 auto process control) → `QC_CENTER` → `IN_LAB` → `QMR` → `RELEASED` (+ FG → WMS outbox). **Process control** tests: `PC_TEST SUBMIT` → `PC_APPROVAL PASS/RECHECK` (L-03) → closed.

**Special test**: `REQUEST` → `REQUEST_SUPERVISOR` → `ST_RECEIVE` → `ST_RECEIVE_SUPERVISOR` → tests (with `MANAGER` step) → `REPORT`. **Swab / Waste water**: `PLAN/REQUEST` → `RECEIVE` → `RECEIVE_SUPERVISOR` (→ `RECEIVE_QC` for WW) → tests → closed. **NC**: route levels from `t_nc_approval_route_level*` become steps + `wf.t_wf_step_condition`; building judgements become `nc.t_nc_item_disposition` + `wf.t_wf_approval_task` per assignee. **IQC**: `ENTRY SUBMIT` → `SUPERVISOR PASS/RECHECK`.

### 5.3 Executing a transition (one round trip for the write)

```csharp
// Application layer - generic for every workflow
public async Task<TransitionResult> ExecuteAsync(EntityRef target, string action, ActionInput input, CancellationToken ct)
{
    var wf = await _workflowCache.GetAsync(target.WorkflowCode, ct);           // cached definition (no DB hit)
    var current = await _repo.GetStateAsync(target, ct);                       // current_step_id + rowversion (1 seek)
    var t = wf.Find(current.StepId, action)
            ?? throw new ConflictException($"Action {action} not allowed at {current.StepCode}");
    await _permissions.EnsureAsync(t.FromStep.MenuId, t.IsDelete ? Perm.Delete : Perm.Edit, ct); // sec group-menu (cached)
    await _scope.EnsureLocationAsync(current.LocationId, ct);                   // mst.t_mst_user_location
    if (t.RequiresEsign) await _esign.VerifyAsync(input.Signature, ct);        // §10.2
    await _guards.EnsureAsync(t.GuardCode, target, input, ct);                  // named guard rules

    await using var tx = await _db.Database.BeginTransactionAsync(ct);
    await _repo.MoveAsync(target, current.RowVersion, t.ToStepId, ct);          // UPDATE ... WHERE rowversion = @rv (optimistic)
    _db.ActionLogs.Add(ActionLog.From(target, t, input, _user));                // audit row
    await _sideEffects.RunAsync(t, target, ct);                                 // roll-ups, auto QMR, outbox rows
    await _db.SaveChangesAsync(ct);
    await tx.CommitAsync(ct);
    return TransitionResult.Ok(t.ToStep);
}
```

Batch actions (the legacy multi-check "approve selected") call the same method per item inside one request and return a per-item result list; one failing item does not roll back the others (each item = own transaction), exactly like legacy behaviour but without partial commits inside a single item.

---

## 6. Core algorithms re-designed for performance

### 6.1 Receive from WMS (idempotent)

1. A worker calls the WMS API/export (or reads the WMS export table on its own connection - no linked server) every N seconds using a watermark.
2. For each line: `INSERT intg.t_intg_inbox (channel, external_id)`; a PK violation means "already imported" → skip. In the same transaction insert `lab.t_lab_receipt` (status `WH_RECEIVE`), resolve `item_id`/`partner_id`/`uom_id` from cached masters, and register frequency counters (§6.2) so the first lot is fixed at creation time like legacy.
3. Acknowledge to WMS (if WMS supports it) via `intg.t_intg_outbox`.

### 6.2 Frequency decision in O(1): `lab.t_lab_frequency_counter`

Legacy loads the whole lot history (P1). V2 keeps one row per (scope, period). When a receipt is **created** (legacy orders by create date, so the first lot is decided at creation):

```sql
-- inside the receipt-create transaction; @scope = 'P:{item}:{partner}' (RM) or 'L:{item}:{location}:{line}' (Bulk/FG)
-- one statement per period type needed by the item's specs (Y, M, W, D, S); typically 2-4 statements in one batch
-- legacy tie-break: same create day and lower lot number wins, unless the first lot is already QC-received
UPDATE lab.t_lab_frequency_counter WITH (UPDLOCK, HOLDLOCK)
   SET first_receipt_id = CASE WHEN first_received = 0 AND first_create_day = @create_day AND @lot < first_lot_number
                               THEN @receipt_id ELSE first_receipt_id END,
       first_lot_number = CASE WHEN first_received = 0 AND first_create_day = @create_day AND @lot < first_lot_number
                               THEN @lot ELSE first_lot_number END,
       lot_count        = lot_count + 1
 OUTPUT inserted.first_receipt_id, inserted.lot_count
 WHERE scope_key = @scope AND period_type = @ptype AND period_key = @pkey;
IF @@ROWCOUNT = 0
   INSERT lab.t_lab_frequency_counter (scope_key, period_type, period_key, first_receipt_id, first_lot_number, first_create_day, lot_count)
   VALUES (@scope, @ptype, @pkey, @receipt_id, @lot, @create_day, 1);
```

> `first_received` is set to 1 when the first lot is QC-received, which freezes "first" (see decision #2). `UPDLOCK, HOLDLOCK` serialises concurrent receives of the same scope/period only - other items are not blocked.

- `period_key`: `yyyy` (Y), `yyyy-MM` (M), `yyyy-Www` with **.NET `GetWeekOfYear(FirstDay, Monday)`** (W - not ISO week, to match legacy), `yyyy-MM-dd` of **mfg date** (D), `yyyy-MM-dd` of receive date for lots ending `01` (S = `1/L*`).
- `seq_in_year` = `lot_count` of the Y counter → `1/5L`, `1/10L`, `1/30L` = `seq % n == 0 || seq == 1`.
- At QC Center receive the service reads the counters by PK (no history scan), applies `lab.t_lab_frequency_rule`, and for refer rules reads the first lot's test by `(sample_id, spec)` index - 1 seek per refer spec.
- **BR-03 guard** = "is `first_receipt_id`'s sample received?" → one PK lookup per refer period, instead of re-reading history.
- Deleting a receipt: decrement `lot_count`; if it was the first, recompute that single period from `lab.t_lab_receipt` (rare path, indexed by `IX_t_lab_receipt_item_lot`).

Result: QC Center receive = ~6 queries regardless of history size (legacy grows with every lot ever received).

### 6.3 Test plan creation (QC Center receive)

```
load (cached) active specs for item+partner+stage            -> memory cache, version-stamped
load counters for needed periods (PK seeks)                  -> 1 round trip (batched)
decide applicable specs (pure function, unit-tested)          -> no DB
for refer specs: load first-lot tests (1 query, IN list)      -> 1 round trip
INSERT sample, sample_parts, tests, refer runs, action_log    -> 1 SaveChanges (EF batches inserts)
UPDATE receipt roll-ups (tests_total, analysis_status, step)  -> same SaveChanges
```

The decision function is pure (`IReadOnlyList<Spec>`, `PeriodFacts`) → `TestPlan`, so all frequency combinations are covered by fast unit tests reproduced from legacy cases.

### 6.4 Roll-ups and automatic QMR decision (replaces `v_lims_qmr_review`)

When a test is closed by the supervisor (or reopened by recheck), the same transaction runs:

```sql
UPDATE lab.t_lab_receipt
   SET tests_closed   = tests_closed + @closedDelta,
       tests_failed   = tests_failed + @failedDelta,
       analysis_status = CASE WHEN requires_analysis = 0 THEN 'N/A'
                              WHEN tests_total = 0 THEN 'PENDING'
                              WHEN tests_closed + @closedDelta < tests_total THEN 'PROCESSING'
                              WHEN tests_failed + @failedDelta > 0 THEN 'NOT PASS' ELSE 'PASS' END
 OUTPUT inserted.analysis_status, inserted.coa_status, inserted.is_hold, inserted.chk_contaminant
 WHERE receipt_id = @receipt_id;
```

Then the pure function (BR-05):

```csharp
static QmrDecision? Decide(char coa, char analysis, bool hold, bool contaminant) =>
    hold || coa == "PENDING" || analysis is "PENDING" or "PROCESSING" ? null   // not ready
  : coa == "NOT PASS" || analysis == "NOT PASS" || contaminant ? QmrDecision.QuarantineNc
  : (coa is "PASS" or "N/A") && (analysis is "PASS" or "N/A") ? QmrDecision.Approve
  : null;
```

If a decision results, the same transaction sets `qmr_status` (`APPROVE` / `QUARANTINE N/C`), writes the action log signed by the active QMR signature user ("Auto Approve By System") and inserts an `intg.t_intg_outbox` event. Cost: 1 UPDATE + at most 2 INSERTs - instead of re-aggregating the lot.

### 6.5 Lab result entry (metadata-driven)

- `GET /lab/forms/{testMethodCode}` returns the parameters (`lab.t_lab_test_parameter`) → the React form is generated, one component for all 227 legacy lab tables.
- Calculations (`calc_code`, e.g. `MIC_TPC`, `CHE_LOD`, `CHE_NACL`, `MPN_LOOKUP`) are C# strategies registered in DI (`ICalculation`), unit-tested against legacy formulas; the server recomputes on save (never trust client-calculated values).
- Save = `test_run` + N `test_measurement` rows + result on `lab.t_lab_test` in one `SaveChanges` (EF Core batches; for very large forms like packing inspection, use `SqlBulkCopy` / TVP).
- Recheck = `run_status = 'RECHECK'` on the current run and a new `run_no` for the repeat (legacy `RECHECK (REPEAT)`); no per-table code.

### 6.6 Instrument (LabX) ingestion

```
LabX CSV folder ─► LabxIngestWorker (FileSystemWatcher + periodic sweep for missed files)
   ├─ parse by instrument profile (pH, LOD/Moisture, NaCl, Weight NaCl, Fat, MSG, DryBasis, KF, pH meter, Repeat)
   ├─ INSERT intg.t_intg_instrument_reading (payload_json, barcode, reading_status NEW)   -- file hash prevents double import
   └─ move file to archive
InstrumentMappingWorker
   ├─ batch of NEW readings → resolve barcode → sample_number → open test of matching method
   ├─ create/append test_run (run_source 'INSTRUMENT') + measurements, recompute via ICalculation
   └─ status M (mapped) or E (with error_message, visible on an admin screen and retried after fixes)
```

Standard / duplicate NaCl readings map to `iqc.t_iqc_check_run` instead of a lab test (legacy `Interface_NaClStandard`, `Interface_NaClDuplicate`).

### 6.7 Outbox delivery to WMS

`OutboxDispatcher` reads `intg.t_intg_outbox WHERE outbox_status IN ('NEW','ERROR') AND next_attempt_date <= now` (filtered index `IX_t_intg_outbox_due`), sends, marks `SENT`, or schedules retry with exponential back-off; after N attempts → `D` + alert. Exactly-once effect is achieved with an idempotency key (`outbox_id`) sent to WMS.

### 6.8 Running numbers

`mst.t_com_running` updated with `UPDATE ... SET last_value = last_value + 1 OUTPUT inserted.last_value` in the business transaction (no `MAX()+1`, no race). For pure counters without period reset use SQL `SEQUENCE` objects.

---

## 7. Backend architecture (.NET)

### 7.1 Solution layout (one BS-Platform service, modular inside)

```
BS-Platform
  BS-API-Secure / ApiGateway (Ocelot)   /gateway/v1/api/lims/*  ->  bs_lims_api:8080   (new routes, Bearer + rate limit)
  BS-API-Secure / Authentication        login, JWT, refresh token on schema sec   (reused, unchanged)
  BS-Notification, BS-Report-Manager-Viewer, BS-Import-Export-Manager             (reused when needed)
  BS-API-Core / DynamicController      /gateway/v1/api/dynamic/*  masters, views, queues (BSDataGrid)  (reused, add LIMS schemas to AllowedSchemas)
  bs_lims_api  (this solution)  +  bs_lims_workers (same solution, separate process)
```

```
src/
  Lims.Api/                      ASP.NET Core host: controllers/endpoints, JWT validation (platform TokenManagement), sec menu policies, ProblemDetails, OpenAPI, rate limits
  Lims.Application/              use cases per module (commands/queries), validation, workflow engine, ports
    Receiving/  Sampling/  Lab/  Workflow/  Coa/  Nc/  Iqc/  Inventory/  MasterData/  Reporting/  Admin/
  Lims.Domain/                   entities, value objects, pure rules (FrequencyPlanner, QmrDecider, Calculations)
  Lims.Infrastructure/           EF Core DbContext + configurations, Dapper read queries, caching, files, email, clock
  Lims.Integration/              WMS client, LabX parsers, OCR client, outbox dispatcher
  Lims.Workers/                  hosted services (can run in the API process or as a separate Windows service)
tests/
  Lims.Domain.Tests/             rule tests reproduced from legacy cases (BR-01..BR-14)
  Lims.Application.Tests/        use-case tests with SQL Server in Testcontainers / LocalDB
  Lims.Api.Tests/                contract tests (WebApplicationFactory)
  Lims.Performance/              k6 / NBomber scripts for the budgets in §9
```

Dependency rule: `Api → Application → Domain`; `Infrastructure`/`Integration` implement interfaces declared in `Application`. Modules talk through application interfaces, never through each other's tables directly (one DbContext, but each module owns its entity configurations).

### 7.2 Libraries (license-safe choices)

| Need | Choice | Note |
|---|---|---|
| ORM (writes, simple reads) | EF Core 10 (SqlServer provider) | DbContext pooling, no lazy loading |
| Hot read queries (queues, reports) | Dapper (or EF `SqlQuery<T>` on raw SQL) | hand-tuned SQL with exact indexes |
| Validation | FluentValidation | request validation in a filter |
| Mapping | manual / Mapster source gen | AutoMapper and MediatR moved to commercial licences in 2025 - avoid or budget for them |
| Background jobs | `BackgroundService` driven by `sec.t_com_schedule_job` | platform convention; Quartz.NET only if cron features are needed |
| Auth | BS-Platform `TokenManagement` (JWT validation, blacklist) | login itself in BS-API-Secure |
| Caching | `HybridCache` (memory + optional Redis) | masters, specs, workflow definitions, lookup texts |
| Resilience | `Microsoft.Extensions.Http.Resilience` (Polly) | WMS/OCR HTTP calls |
| Logging / tracing | Serilog + OpenTelemetry | SQL command timings included |
| API docs / client | OpenAPI (built-in) + generated TypeScript client for React | |
| Excel export | ClosedXML or MiniExcel (streaming) | |
| Reports (PDF COA) | keep SSRS/RDL during transition; QuestPDF for new generated PDFs (check licence tier) | |

### 7.3 EF Core configuration that matters for performance

```csharp
services.AddDbContextPool<LimsDbContext>(o => o
    .UseSqlServer(cs, sql => { sql.EnableRetryOnFailure(3); sql.CommandTimeout(30); sql.MaxBatchSize(500); })
    .UseQueryTrackingBehavior(QueryTrackingBehavior.NoTracking)   // track only when modifying
    .ConfigureWarnings(w => w.Throw(RelationalEventId.MultipleCollectionIncludeWarning)));
```

- Projections (`Select(new Dto{...})`) for every read; never return entities to the API.
- `ExecuteUpdateAsync` / `ExecuteDeleteAsync` for set-based changes (roll-ups, queue moves).
- `rowversion` mapped as concurrency token → HTTP `ETag`/`If-Match` (§8.3).
- Compiled queries (`EF.CompileAsyncQuery`) for the 10 hottest lookups.
- `AsSplitQuery()` only for detail screens with 2+ collections.
- Keys: `bigint` identity → `long` in C#; the frontend gets them as strings in JSON if > 2^53 is ever possible (configure `JsonNumberHandling` or a dedicated converter).
- `datetime2` ↔ `DateTime` (local plant time, Asia/Bangkok, single site) - store server-generated times, never client clocks.

---

## 8. API design

> Adjusted by [LIMS_V2_BS_Platform_Alignment.md](LIMS_V2_BS_Platform_Alignment.md) §2.1: master CRUD, lists, queues and history are **generic reads/writes through BS-API-Core `DynamicController`** (BSDataGrid on tables and `v_*` views, enhanced SP mode for scoped queues). The LIMS service `bs_lims_api` implements only the commands and logic-heavy reads below.

### 8.1 Conventions

- REST over HTTPS, JSON; browser path `/gateway/v1/api/lims/...` (Ocelot route per endpoint, Bearer auth, rate limit). OpenAPI document generated → TypeScript client for React (called through `AxiosMaster`).
- Errors: RFC 9457 `ProblemDetails` with `code` (e.g. `WF_ACTION_NOT_ALLOWED`, `REFER_LOT_NOT_RECEIVED`, `CONCURRENCY_CONFLICT`) and Thai/English message.
- Grids (queues, history, masters) use BSDataGrid offset paging through DynamicController; queue views carry their open-work predicate so the filtered indexes keep the row count small. Keyset paging (`?after={lastId}`) only for large exports from the LIMS service.
- Filtering by query params mapped to indexed columns only (stage, step, location, date range, item, lot); free text search on lot/item code uses prefix `LIKE 'x%'`.
- Commands are explicit actions (`POST /tests/{id}/actions/submit`), not generic `PUT` of status fields.
- `Idempotency-Key` header on all `POST` commands (stored 24 h) so double-clicks/retries never create duplicates.

### 8.2 Endpoint catalogue (first release)

| Module | Endpoint | Purpose |
|---|---|---|
| Queue | *DynamicController* enhanced SP `lab.usp_lab_queue_get` (`@in_vchUserId`, step) or views `lab.v_lab_queue_*` | any work list (WH supervisor, QC Center, tester, reviewer, supervisor, QMR ...) - one SP, scoped by `mst.t_mst_user_location` |
| Queue | `GET /queues/summary` (LIMS) | counts per step for the current user (dashboard badges) |
| Receiving | `POST /receipts` · `GET /receipts/{id}` · `PATCH /receipts/{id}` (BR-07 editable fields) | manual receive (Bulk/FG production, ST, Swab, WW) |
| Receiving | `POST /receipts/{id}/actions/{action}` · `POST /receipts/actions/{action}` (batch) | submit, delete, recheck, approve ... |
| Receiving | `POST /receipts/fg/validate-qr` | BR-08 QR check before save |
| Sampling | `POST /samples/receive` `{receiptIds[], parts[], receiveDate?}` | QC Center scan → test plan (BR-01..03) |
| Lab | `GET /lab/forms/{methodCode}` · `GET /tests/{id}` · `PUT /tests/{id}/runs/{runNo}` | form definition, test detail, save raw data |
| Lab | `POST /tests/{id}/actions/{submit|pass|not-pass|recheck}` · batch variant | tester / reviewer / supervisor |
| Lab | `POST /tests` (manual add) · `DELETE /tests/{id}` (before results only) | legacy Add/Edit/Delete Method |
| COA review | `POST /receipts/{id}/document-reviews/{QC|QA}/actions/{action}` | supplier COA track |
| QMR | `GET /receipts/{id}/qmr-summary` · `POST /receipts/{id}/actions/{approve|quarantine|recheck-analysis|recheck-coa}` | QMR review |
| History | *DynamicController* view `wf.v_wf_lot_history` (`bsObjWh` by receipt / lot) | from `wf.t_wf_action_log` by `root_receipt_id` |
| Customer COA | `POST /coa` · `GET /coa/{id}` · `POST /coa/{id}/actions/{action}` · `GET /coa/{id}/pdf` | |
| Special test | `/st/requests`, `/st/requests/{id}/actions/{action}`, `/st/report` | |
| Swab / WW | `/sanitation/plans`, `/sanitation/plans/{id}/generate`, `/waste-water/requests` | |
| NC | `/nc/documents`, `/nc/documents/{id}/actions/{action}`, `/nc/tasks/mine` | |
| IQC | `/iqc/checks?method=&equipment=`, `/iqc/checks/{id}/actions/{action}` | |
| Inventory | `/inv/reserve-samples`, `/inv/requests`, `/inv/requests/{id}/actions/{action}` | |
| Masters | *DynamicController* (BSDataGrid) on `mst.*`, `lab.t_lab_test_method/_parameter/_frequency_rule`, `sec.t_com_combobox_item` · spec via enhanced SP `lab.usp_lab_spec_crud` | spec edits create a new version (never a plain update) |
| Admin | users / groups / menus = BS-API-Secure screens; workflows = DynamicController on `wf.*` definitions; `POST /admin/instrument-readings/{id}/reprocess`, `POST /admin/outbox/{id}/retry` (LIMS) | |
| Files | `POST /attachments` (multipart, streamed to storage) · `GET /attachments/{id}` | |
| Export | `GET /exports/{report}?...` (streamed CSV/XLSX) | e.g. L-16 item export |

### 8.3 Concurrency

`GET` returns `ETag: "<rowversion base64>"`; every command on that entity must send `If-Match`. A mismatch returns `412` with the latest state, so two supervisors approving the same lot cannot overwrite each other (legacy: last write wins).

---

## 9. Performance design and budgets

### 9.1 Budgets (production, 50 concurrent users, data volume = 10 years)

| Operation | DB round trips | p95 target |
|---|---:|---:|
| Work queue page (50 rows) | 1 (+1 count, cached 30 s) | 300 ms |
| Lot / test detail | 2 | 150 ms |
| Save lab run (≤ 30 values) | 1 | 200 ms |
| Submit / approve one test (incl. roll-up + auto QMR) | 2 | 300 ms |
| QC Center receive one lot (test plan of ~12 tests) | ≤ 6 | 500 ms |
| Lot history | 1 | 200 ms |
| Dashboard tile | 1 on `rpt.*` | 200 ms |

### 9.2 How the budgets are met

**Database**

- Work queues read one filtered index each (`IX_t_lab_test_queue`, `IX_t_lab_receipt_queue`, `IX_t_lab_document_review_queue`, `IX_t_lab_receipt_qmr_ready`) - size proportional to *open* work, not history.
- Roll-ups (§6.4) and counters (§6.2) remove all history aggregation from interactive paths.
- RCSI on: readers never block writers; no `NOLOCK`.
- PAGE compression on append-only tables; integer keys keep rows/indexes small (a `lab.t_lab_test` row ≈ 120 B vs ~600 B legacy).
- Query Store on; regressions caught by comparing top queries weekly.
- Statistics: auto + async; nightly update on `lab.t_lab_test`, `lab.t_lab_receipt`, `wf.t_wf_action_log`.

**Application**

- Cache (HybridCache): lookups, items, partners, locations, test methods/parameters, specs, frequency rules, workflow definitions, QMR signature. Invalidate by version key on master save (single API instance: memory; multiple instances: Redis backplane).
- Response compression (Brotli/Gzip), `OutputCache` for lookup endpoints (5 min, tag-evicted on change).
- Async I/O end-to-end, `CancellationToken` honoured (React aborts superseded requests).
- No N+1: every handler declares its reads; integration tests assert the number of SQL commands per use case (EF interceptor counter).
- Large uploads/exports streamed (no full buffering in memory).
- Background work (emails, PDFs, WMS calls, dashboard refresh) never runs on the request thread.

**Verification**

- Load test scripts per budget (k6/NBomber) against a copy of migrated production data; run in CI nightly.
- OpenTelemetry traces show DB time per request; alert if p95 > budget for 15 min.

### 9.3 Capacity

| Table | Rows / year (from legacy volumes) | 10-year size (compressed) |
|---|---:|---:|
| `lab.t_lab_receipt` | ~25 k | < 50 MB |
| `lab.t_lab_test` | ~150 k | ~200 MB |
| `lab.t_lab_test_measurement` | ~700 k | ~250 MB |
| `wf.t_wf_action_log` | ~500 k | ~400 MB |
| total DB | | **< 3 GB** (legacy already 2.4 GB after ~4 years) |

Partitioning is not needed at this size; archive by year to `LIMS_ARCHIVE` when retention is defined.

---

## 10. Security, e-signature and audit

### 10.1 Authentication and authorization

- **Authentication = BS-API-Secure** (BS-Platform, same as WCS): `POST /gateway/v1/api/login` issues JWT + refresh token stored in `sec.t_com_refresh_token`; it supports AD/LDAP or local accounts (`sec.t_com_user.domain`). The LIMS API never handles passwords - it validates the JWT with the platform `TokenManagement` library (signature, expiry, blacklist middleware) and is published through the Ocelot gateway (`/gateway/v1/api/lims/*` → `lims_api:8080`).
- **Authorization = sec menus**: each screen and each workflow step is a row in `sec.t_com_menu` (app = LIMS row in `sec.t_com_application`); the user's group (`sec.t_com_user.user_group_id`) grants `is_view` / `is_add_view` / `is_edit_view` / `is_delete_view` in `sec.t_com_user_group_menu`. The API caches the group-menu matrix per group (invalidated when `usp_update_menu_assign` is used) and checks it with a policy handler, e.g. `[RequireMenu("LAB_REVIEW", Perm.Edit)]`. The legacy LIMS_NK_Security matrix (`t_com_user_group_menu`) is migrated into this table.
- **Data scope** (BR-14): `mst.t_mst_user_location`; a global EF query filter adds `location_id IN (@userLocations)` for scoped entities; the frontend never filters scope itself.
- One user = one group in sec. Plants where one person is tester and reviewer get a group whose menus cover both steps; segregation of duties (tester ≠ reviewer on the same test) is enforced by a workflow guard (`DIFFERENT_USER_FROM_PREVIOUS_STEP`), not by groups.
- App SQL login has only `SELECT/INSERT/UPDATE` on business schemas, `INSERT/SELECT` on `wf.t_wf_action_log` (DENY UPDATE/DELETE), no DDL, no `sa`. Connection strings and keys in a secret store (environment / Windows DPAPI / vault), never in source control.

### 10.2 Electronic signature (approval steps)

Transitions with `requires_esign = 1` (supervisor approve, QMR decision, COA approve, NC approve) require re-authentication in the same request: the LIMS API forwards the credential to BS-API-Secure for verification (no password check inside LIMS); failures count in `sec.t_com_user.access_failed_count` via `usp_update_access_failed`. The action log row stores user, time, meaning (action + result), and the signature image reference for printed COA/reports. System decisions are logged as `action_by = 'SYSTEM'` with the configured QMR signatory, matching legacy "Auto Approve By System".

### 10.3 Audit trail

- Every state change = one `wf.t_wf_action_log` row; every master/spec change = new version row (`lab.t_lab_spec`) or SQL Server temporal table for other masters (`SYSTEM_VERSIONING = ON` on `mst.t_mst_item`, `mst.t_mst_item_qc_profile`, `mst.t_mst_location`); permission changes are logged by BS-API-Secure in `sec.t_activity_log`.
- GxP records are never physically deleted by the app: "delete" = transition to a `DELETED` terminal step (legacy physically deleted - BR-12 behaviour is preserved from the user's point of view, but data stays).
- On SQL Server 2022, `wf.t_wf_action_log` can be an **append-only ledger table** for tamper evidence.

---

## 11. Integrations and background jobs

| Worker | Trigger | Replaces | Notes |
|---|---|---|---|
| `WmsInboundWorker` | every 1 min | `usp_lims_receive_interface` over linked server | idempotent via `intg.t_intg_inbox`; watermark per channel |
| `OutboxDispatcher` | every 10 s | `t_lims_interface_fg_to_wms`, host export tables | retry/back-off, dead-letter, admin screen |
| `LabxIngestWorker` | file events + 1 min sweep | `InterfaceLabX` WinForms timer | one parser per instrument profile; file hash dedup |
| `InstrumentMappingWorker` | every 15 s | mapping part of `InterfaceLabX` | errors visible and re-processable |
| `OcrWorker` | callback + poll | `t_interface_lims_ocr_*` | results to `intg.t_intg_ocr_result` |
| `EmailDispatcher` | every 30 s | `t_nc_email_sending_repository` | queue = `sec.t_com_email_sending_repository` (platform table), templates in `nc.t_nc_email_template`, SMTP credentials from worker secrets |
| `DashboardRefresher` | every 15 min (last 3 days) + nightly full day | dashboard views | writes `rpt.t_rpt_daily_lab_summary` |
| `HousekeepingJob` | nightly | manual cleanup | expire NC docs, purge idempotency keys, archive by year |

Workers run in a separate process (`Lims.Workers` as a Windows service or container) so API latency is not affected. Jobs are registered in `sec.t_com_schedule_job` (platform convention: `occurs_every`, `occurs_unit`, `status`, `last_run`, `next_run`); a worker claims a due job with `UPDATE ... SET status = 'RUNNING' ... WHERE status <> 'RUNNING'` so a job runs once even with several instances, and writes each run to `sec.t_com_process_log`.

---

## 12. Reporting and dashboards

- Interactive dashboards read only `rpt.*` (pre-aggregated) and queue counts.
- Operational reports (COA PDF, lab result report, special test report): target = **BS-Report-Manager-Viewer (Jasper)** configured in `rpt.t_com_config_report` / `_filter`, or BS-Printing-Manager (DinkToPdf) for fixed HTML documents. The existing RDL templates may be kept only during transition, re-pointed to compatibility views such as `lab.v_lab_form_mic_tpc` (example in the create script).
- Ad-hoc analysis / trending (spec vs result over time, supplier performance): nonclustered columnstore on `lab.t_lab_test` or a reporting replica (Always On readable secondary or nightly copy) - keeps OLTP fast.
- Exports are streamed (CSV/XLSX) and limited by date range; large exports run as background jobs with a download link.

---

## 13. Operations: logging, monitoring, deployment

- **Logging**: Serilog structured logs (request id, user, entity ids, elapsed DB time) to file + central store (Seq/ELK); no personal data beyond user login.
- **Tracing/metrics**: OpenTelemetry (ASP.NET Core, HttpClient, SqlClient) → Prometheus/Grafana or Azure Monitor; dashboards for p95 per endpoint, worker lag (inbox/outbox/instrument backlog), DB waits.
- **Health checks**: `/health/live`, `/health/ready` (DB, file share, WMS reachability).
- **Deployment**: API + workers on Windows Server IIS (in-process hosting) or Linux containers; React served as static files from IIS/Nginx or the API. Blue/green deployment, DB migrations applied by a dedicated migration step (EF Core migration bundle or DbUp scripts reviewed by DBA) - never automatic on app start in production.
- **Environments**: DEV (LocalDB/Docker SQL), TEST (restored anonymised copy), UAT (migrated production copy), PROD.
- **Backup**: FULL recovery, log backups every 15 min, nightly full, restore test monthly.

---

## 14. Migration and rollout

1. **Build V2 empty** with `LIMS_V2_Database_Create.sql`; seed the LIMS row in `sec.t_com_application`, `sec.t_com_menu` (screens + workflow steps), `sec.t_com_user_group` / `t_com_user_group_menu` (from the legacy LIMS_NK_Security matrix), users in `sec.t_com_user` (no password copy - AD or reset), `sec.t_com_combobox_item` lists, `sec.t_com_resource` texts, workflows/transitions (§5.2), frequency rules (BR-01), test methods and parameters (generated from the 227 legacy lab-table column lists).
2. **ETL** from a *restored copy* of LIMS_NK (legacy stays read-only): masters → specs (versions built from distinct snapshots found on tests) → receipts → samples/parts → tests → runs/measurements → action log (legacy strings mapped to step/action codes) → COA / NC / IQC / inventory → attachments. `legacy_id` keeps traceability; counters and roll-ups are recomputed after load.
3. **Reconcile**: counts per stage/year, PASS/NOT PASS per year, 100 random lots compared end-to-end, QMR decision recomputed by BR-05 equals legacy decision.
4. **Rollout order** (each behind its own menu so legacy and V2 can coexist for a period):
   1. Masters + RM/PM inbound QC (largest volume, defines the common engine)
   2. Bulk/IP + process control, then FG + FG → WMS
   3. Customer COA
   4. Special Test, Swab, Waste water
   5. NC, IQC, Reserve sample, dashboards
5. **Cut-over per module**: freeze legacy screens of that module, final delta ETL, switch menu. LIMS_NK remains as read-only archive.

---

## 15. Decisions to confirm

| # | Question | Default proposed |
|---:|---|---|
| 1 | Is `10.10.60.117` production or a copy? (data almost stops early 2026; server not reachable at the end of this analysis) | re-run extraction on production before ETL design |
| 2 | "First lot" tie-break: keep legacy (earliest create day, then lowest lot no.) - and freeze once the first lot is QC-received? | yes (legacy can re-assign "first" after receive, which is inconsistent) |
| 3 | Week number: keep legacy `.NET FirstDay/Monday` week or switch to ISO week? | keep legacy for continuity |
| 4 | WMS integration: does WMS offer an API, or should LIMS read the WMS export tables directly (without a linked server)? | read export tables via own connection until an API exists |
| 5 | Which items are "no bulk link" today besides F112/F242/F243/F258? | move to `item_qc_profile.requires_bulk_link` |
| 6 | Retention period and e-signature policy (21 CFR Part 11 style?) | 7 years online, e-sign on approval steps |
| 7 | Keep SSRS for COA PDF or move to generated PDF? | keep RDL first, migrate later |
| 8 | Single plant/time zone? | yes - Asia/Bangkok, `datetime2` local |
| 9 | Physical delete is required anywhere (legacy deletes receipts)? | no - soft delete via terminal step |

# LIMS_NK - Normalization & Tuning Analysis for LIMS V2

> Source analysed: `10.10.60.117` / `LIMS_NK` (SQL Server 2019, compat 120), catalog extracted read-only on 2026-11-25.
> **The legacy database was not modified.** Every statement used was a `SELECT` against `sys.*` catalog views / DMVs or a sample `GROUP BY` on data. The proposed DDL was syntax-checked with `SET PARSEONLY ON` on `master` (parse only, nothing executed or created).
>
> Companion files
> - [LIMS_NK_Schema_Reference.md](LIMS_NK_Schema_Reference.md) - every table, column, key, index (with usage stats), FK
> - [LIMS_NK_Programmability.md](LIMS_NK_Programmability.md) - views / SPs / functions / triggers with dependencies and flags
> - [LIMS_NK_Module_Definitions.sql](LIMS_NK_Module_Definitions.sql) - full source of all 243 modules (reference only)
> - [LIMS_V2_Database_Create.sql](LIMS_V2_Database_Create.sql) - create script for a **new** database (WCS naming, `sec` reused) · [LIMS_V2_Naming_Convention.md](LIMS_V2_Naming_Convention.md) · [LIMS_V2_Data_Dictionary.md](LIMS_V2_Data_Dictionary.md)

---

## 1. Executive summary

| Metric | LIMS_NK today | Proposed V2 | Change |
|---|---:|---:|---:|
| Tables | 506 (+ LIMS_NK_Security) | 58 LIMS + 20 `sec` reused from WCS = 78 | **-85 %** |
| Columns (tables) | 8,976 | ~600 | -93 % |
| Lab-result tables (one per test x material) | 227 | 3 (`test`, `test_run`, `test_measurement`) | -99 % |
| Receive / scan / test / log "copies" per material type | 3-6 each | 1 each | - |
| Running-number tables | 17 | 1 (+ native SEQUENCE) | - |
| Lookup / combobox / uom / building copies | 14 | 4 | - |
| Clustered key | random GUID (`NEWID()`) on 413 tables, ~99 % fragmented | `bigint` sequence (transactions) / `int IDENTITY` (masters) | no page splits |
| Measurement data type | `float` (1,471 cols) / numbers stored as `nvarchar` | `decimal(18,6)` | exact |
| Largest table | `t_lims_transaction` 1.47 M rows / 1.1 GB (47 % of DB) | `wf.t_wf_action_log`, est. ~150 MB (compressed, coded) | ~-85 % |

Root causes found:

1. **Structure is copied instead of parameterised.** The same entity was cloned per material stage (RM / Bulk-IP / FG / Special-Test / Swab-Waste-water) and per test type (TPC, E.coli MPN, LOD, NaCl ...). 78 families contain 263 structurally duplicated tables.
2. **Workflow steps are hard-coded as column groups** (`is_tester_submit_*`, `is_reviewer_submit_*`, `qc_coa_*`, `qa_supervisor_*`, `qmr_review_*` ...) - 368 such columns, plus a separate log table per entity.
3. **Weak integrity & physical design**: 372 GUID `*_id` columns with no FK (e.g. `manage_method_item_id` in 158 tables), 343 FKs with no supporting index, random-GUID clustered keys, strings for dates/flags/status.
4. **Dead weight**: 144 empty tables, 65 tables referenced by no application branch and no DB module, temp/backup tables left in production.

---

## 2. Current-state findings (evidence)

### 2.1 Table explosion by cloning

**Lab result tables - 227 tables, 74 of them empty**

| Prefix (stage) | Tables | Example |
|---|---:|---|
| `t_lims_lab_*` (RM) | 42 | `t_lims_lab_microbio_tpc` |
| `t_lims_bulk_lab_*` (Bulk/IP) | 42 | `t_lims_bulk_lab_microbio_tpc` |
| `t_lims_fg_lab_*` (FG) | 46 | `t_lims_fg_lab_microbio_tpc` |
| `t_st_lab_*` (Special test) | 27 | `t_st_lab_microbio_tpc` |
| `t_sw_lab_*` (Swab / Waste water) | 30 | `t_sw_lab_microbio_tpc_air` |
| `t_st_sw_lab_*` (Special test swab) | 30 | `t_st_sw_lab_microbio_tpc` |
| `t_host_lims_lab_*` (LabX staging) | 10 | `t_host_lims_lab_chemical_lod` |

`t_lims_lab_microbio_tpc` vs `t_lims_bulk_lab_microbio_tpc` are column-for-column identical except the PK name and the parent FK (`qaqc_scan_id` vs `qaqc_scan_bulk_id`). Every table repeats the same 10 "header" columns (`item_rm_code, item_rm_name, lot_number, status, receive_date, test_by, test_date, remark, manage_method_item_id, <scan_id>`) and adds 2-15 raw-value columns. Adding a new test today = 3-6 new tables + new screens + new views.

**Workflow tables cloned per stage**

| Concept | Legacy tables |
|---|---|
| Receipt | `t_lims_inbound_receive` (40 cols), `_bulk` (42), `_fg` (51), `t_sw_swab_receive`, `t_sw_waste_water_receive`, `t_st_special_test_receive` |
| Sample scan | `t_lims_qaqc_scan`, `_bulk`, `_fg`, `t_st_qaqc_scan`, `t_sw_swab_qaqc_scan`, `t_sw_waste_water_qaqc_scan` |
| Test (sample x method) | `t_lims_qaqc_analysis_test`, `_bulk`, `_fg`, `t_st_qaqc_analysis_test`, `t_sw_swab_qaqc_analysis_test`, `t_sw_waste_water_qaqc_analysis_test`, `t_lims_qaqc_process_control_bulk_test`, `_fg_test`, `t_lims_qaqc_coa_parameter_test` |
| Action log | `t_lims_transaction`, `t_lims_qaqc_analysis_transaction`, `_bulk`, `_fg`, `t_lims_qaqc_process_control_bulk_transaction`, `_fg_transaction`, `t_lims_qaqc_coa_parameter_transaction`, `t_st_transaction`, `t_st_qaqc_analysis_transaction`, `t_sw_transaction`, `t_sw_qaqc_analysis_transaction`, `t_com_transaction`, `t_com_tran_log` (13 tables, **1.35 GB = 57 % of DB**) |
| Specification | `t_lims_manage_method_item`, `t_sw_manage_method_item`, `t_st_manage_method_item`, `t_lims_manage_process_control`, `t_lims_manage_coa_parameter`, `bulkmethod`, `tempCOA_SPEC` |
| Test method master | `t_lims_analysis_method`, `t_st_analysis_method`, `t_sw_analysis_method`, `t_lims_process_control`, `t_lims_coa_parameter` |
| Lookup lists | `t_com_combobox_item`, `t_st_com_combobox_item`, `t_sw_com_combobox_item`, `t_nc_com_combobox_item`, `t_lims_selection_status`, `t_lims_prefix_limit`, `t_nc_trouble`, `t_nc_condition`, `t_wms_reason` |
| UOM | `t_lims_uom`, `t_st_uom`, `t_sw_uom`, `t_nc_uom`, `t_wms_item_uom`, `item_uom` |
| Building / location | `t_wms_wh`, `t_wms_location`, `t_inv_location`, `t_st_building`, `t_sw_building`, `t_nc_building`, `t_wms_wh_item_line` |
| User mapping | `t_wms_wh_user`, `t_wms_owner_user`, `t_st_building_user`, `t_sw_building_user`, `t_nc_user_position`, `t_nc_user_department`, `t_lims_staff_signature`, `t_lims_qmr_signature` |
| MPN reference | 6 identical `*_lab_microbio_mpn_standard` tables (2 empty, rest same 64/24 rows) |
| Running numbers | 17 tables (`t_lims_running_lot_bulk`, `t_sw_running_swab_plan`, `t_com_serial_running`, `t_lims_Update_bulk_Seq` ...) |
| Supplier / Manufacturer | `t_wms_supplier` and `t_lims_manufacturer` share the same 35-column address structure |

### 2.2 Normal-form violations

| Rule | Where | Example |
|---|---|---|
| **1NF - repeating groups** | approval steps as columns | `t_lims_qaqc_analysis_test`: `is_tester_submit, _by, _date, _remark` x tester / reviewer / supervisor (+ manager in ST) |
| | `t_lims_qaqc_scan` | `qc_center_*`, `qc_coa_*`, `qa_coa_*`, `qc_supervisor_*`, `qa_supervisor_*` (5 steps x 4 columns) |
| | `t_lims_inbound_receive*` | `approve_*`, `supervisor_submit_*`, `qmr_review_*` |
| | `t_lims_manage_method_item` | 17 bit columns `chemical_fat, chemical_msg, chemical_nacl ...` + string `microbio_lab`/`sensory_lab` that select which lab table to use |
| | `t_wms_item_rm` | `is_sensory/sensory_name/sensory_unit`, `is_chemical/...`, `is_physical/...`, `is_microbio/...`, `is_reserve/...`, `is_packaging_inspection/...` |
| | `t_nc_document` | 6 bits `is_raw_material ... is_other` (one category) |
| | `t_nc_document_item` | `handle_by_factory_*`, `consider_by_technical_unit_*`, `consider_by_business_unit_*`, `is_request_special_concession_opt1..4` |
| | `t_lims_lab_packing_inspection_detail` | 93 `nvarchar` columns (`thinkness_roll_1/2/3/average`, `sealing_strength_left_top/bottom/min` ...) |
| | `t_iqc_standard_bod` | `bod_standard_*` / `bod_blank_*` duplicated column sets |
| **2NF / 3NF - redundant attributes** | item code/name copied | `item_rm_code` in 146 tables, `item_rm_name` in 131, `lot_number` in 156, `supplier_name`/`supplier_code`/`uom_code`/`wh_id` copied next to their FK id |
| | spec copied into each test | `standard_result, standard_result_between, prefix_limit, frequency_type, test_unit` repeated on every test row (snapshot without spec versioning) |
| | free-text status repeated | `t_lims_transaction.transaction_type/log_type` store strings like `'Bulk/IP - Submit to Supervisor'` 1.47 M times |
| **Missing domain constraints** | flags as strings | `is_active` is `nvarchar(3)` 'YES'/'NO' in 86 tables, `nchar(3)` in 8, `varchar(3)` in 8, `bit` in only 5 |
| | dates as strings | `expiry_date nvarchar(8)` ('yyyyMMdd') in 20 tables; `analysis_date nvarchar(25)` in LabX staging |
| | numbers as strings | `result nvarchar(50)` for all test results; all packing-inspection measurements `nvarchar` |
| | approximate numerics | 1,471 `float` columns for lab values (rounding risk on COA) |
| **Polymorphic references without FK** | `t_lims_qaqc_scan.receipt_detail_id` (and `_bulk`, `_fg`) - no FK, points to one of three receipt tables | |

### 2.3 Integrity & keys

| Finding | Count | Notes |
|---|---:|---|
| Tables without PK | 15 | `t_lims_interface_fg_to_wms` (22,638 rows), `RM_master`, `bulkmethod`, `item_uom`, temp tables |
| Heaps | 54 | incl. `t_wms_item`, `t_wms_supplier`, `t_wms_wh`, `t_com_tran_log`, `t_com_transaction` (PK declared NONCLUSTERED) |
| GUID `*_id` columns without FK | 372 | `manage_method_item_id` x158, `analysis_method_id` x59, `qaqc_scan_special_test_id` x28 |
| FKs without supporting index | 343 of 378 | e.g. `t_lims_transaction.(supplier_id, uom_id, wh_master_id ...)`, every lab table's `qaqc_scan_id` |
| PK default bugs | 2 | `t_host_wms_item_bom.host_bom_id DEFAULT N'newid()'` (string literal), `t_com_config_printer.printer_id DEFAULT 'idel'` |
| Clustered key type | GUID 413 / int 18 / string 21 | 145 use `NEWID()`, 289 have no default (app-generated `Guid.NewGuid()`), only 5 `NEWSEQUENTIALID()` |
| FK cascade | 4 of 378 | everything else NO ACTION (fine; keep explicit) |

### 2.4 Index health (usage since 2026-03-10 restart)

- **Fragmentation**: all clustered GUID PKs > 500 pages are 99 %+ fragmented (`t_lims_transaction` 79,026 pages, `t_lims_qaqc_analysis_test` 10,174 pages ...) - direct consequence of random GUID keys.
- **Duplicate / redundant indexes** (pure write overhead):
  - `t_wms_item.item_master_id` indexed 4 times (PK + `idx_wms_item_item_master_id`, `idx_item_item_master_id`, `idx_wms_item`)
  - `t_wms_category.category_id` x3, `t_wms_supplier.supplier_id` x2, `t_com_locale.locale_id` x2
  - `t_lims_qaqc_analysis_test.qaqc_scan_id` x2 (`idx_lims_qaqc_analysis_test`, `_dta_index_..._K2_21`)
  - `t_lims_qaqc_process_control_bulk_test.receipt_detail_id` x2, `t_lims_inbound_receive_bulk.receipt_detail_id` (= PK), `t_lims_manage_process_control` (= PK), `t_wms_wh_user.wh_master_id` x2, `t_wms_item_rm.item_master_id` x2
- **Unnamed / tool-generated**: 12 `_dta_index_*` (Tuning Advisor, very wide INCLUDE lists), 3 named `<Name of Missing Index, sysname,>`, 1 named `index_name`.
- **Unused nonclustered indexes**: 21 with zero seeks/scans/lookups.
- **Top missing-index requests** (SQL Server DMV, score = seeks x cost x impact):

| Score | Table | Equality | Inequality |
|---:|---|---|---|
| 2,499 | `t_lims_inbound_receive_fg` | item_master_id, approve_status | - (huge INCLUDE) |
| 745 | `t_nc_document_apporve_detail` | approve_id, approve_status, approval_route_level_id | document_item_id, approval_route_level_condition_id |
| 567 | `t_lims_qaqc_scan_fg` | receipt_detail_id | - |
| 345 | `t_nc_document_item` | document_id | - |
| 143 | `t_lims_manage_method_item` | item_rm_id, is_active, supplier_id | - |
| 127 | `t_lims_documents` | pk_id, document_group | - |
| 112 | `t_lims_qaqc_process_control_bulk_transaction` | - | receipt_detail_id |

These map 1:1 onto the access paths the V2 indexes are designed for (lot by item, scans by receipt, tests by sample, approvals by entity, attachments by entity).

### 2.5 Programmability

- 126 views, 75 SPs, 35 scalar functions, 4 triggers.
- 3 views call scalar UDF `usf_lims_fg_analysis_all_method` per row (row-by-row execution under compat 120).
- 7 modules use CURSOR, 4 dynamic SQL, 6 `NOLOCK`, 25 `SELECT *`.
- Linked-server dependency: `usp_lims_item_rm_to_wms_item_qa`, `usp_lims_receive_interface` read `10.232.50.55.WM3..*` directly - tight coupling to WMS.
- Cross-database references to `WM3_Security`, `LIMS_NK_Security`, `ConSOH_Security`, `msdb`.

### 2.6 Unused / disposable objects

- **65 tables referenced by no source branch (COA / Improve / Inventory / IQC, excluding EDMX/generated classes) and no DB module** - e.g. all `t_com_api_*`, `t_com_web_*`, `t_com_style_device`, 22 `t_host_wms_*`, `t_interface_datamap_*`, `RM_master`, `bulkmethod`, `item_amway`, `tempCOA_SPEC`, `tempFixUnit`, `temp_approve`, `_tmpAna`, `_tmpMachineData`, `t_lims_Update_bulk_Seq`. Full list in the Schema Reference (column "Code usage" = `-` and "DB refs" = 0).
- **144 empty tables**, mostly placeholders for stage x test combinations never used (e.g. all `t_lims_fg_lab_sensory_*` except two).
- WMS framework leftovers (`t_wms_pick_area`, `t_wms_item_pm`, `t_wms_item_qa`, `t_host_wms_ship_*`) - LIMS does not do warehouse picking.

### 2.7 Data profile (drives sizing)

| Measure | Value |
|---|---|
| `t_lims_transaction` rows by year | 2022: 137 k · 2023: 453 k · 2024: 480 k · 2025: 405 k · 2026: 0.6 k |
| RM analysis tests per sample | avg 6.5, max 12 |
| Log rows per RM test | 1.35 |
| `t_lims_qaqc_analysis_transaction.log_type` | only 2 values (`Auto Add Method`, `Final Result`) |
| `t_lims_transaction` distinct (type, log_type) | 41 combinations |
| Test judgement | PASS 194,136 · NOT PASS 2,455 · NULL 371 |

> Note: very few rows after 2025 on this server and usage stats only since 2026-03-10 - confirm whether `.117` is a copy of production. Re-run the extraction scripts against production before final index decisions.

---

## 3. Target design principles

1. **One entity = one table**, discriminated by `stage_code` (RM / BLK / FG / PCB / PCF / SWB / WWT / SPT) instead of one table per stage.
2. **Tests are configuration, not schema**: `lab.t_lab_test_method` + `lab.t_lab_test_parameter` describe a lab form; results are rows in `lab.t_lab_test_measurement`. New test = insert rows, no DDL, no new screen if the UI is metadata-driven.
3. **Workflow is data**: `wf.t_wf_workflow` / `wf.t_wf_workflow_step` define steps; `wf.t_wf_action_log` records every action; `wf.t_wf_approval_task` holds pending work. Entities keep only `status_id` + `current_step_id` (deliberate, indexed denormalisation for work queues).
4. **Immutable spec versions**: a test references the exact `lab.t_lab_spec` row used for judgement, so limits are no longer copied into each test row (removes 5 columns x 600 k rows) while keeping audit correctness.
5. **Master data once**: item, partner, location, equipment, user, uom, lookup - shared by all modules.
6. **Physical design for SQL Server**: ever-increasing integer clustered keys, exact numerics, `date`/`datetime2`, `bit`, page compression on append-only tables, filtered indexes for work queues, RCSI instead of `NOLOCK`.
7. **Traceability**: every migrated table carries `legacy_id` (+ `legacy_table` where many sources merge) so V2 rows can be reconciled with LIMS_NK.

---

## 4. Proposed V2 model (58 LIMS tables + 20 `sec` tables)

> Aligned to the legacy business flow ([LIMS_V2_Backend_Design.md](LIMS_V2_Backend_Design.md)) and to the WCS naming convention with the whole `sec` schema reused ([LIMS_V2_Naming_Convention.md](LIMS_V2_Naming_Convention.md)).

```
sec  20 tables reused unchanged from WCS (users, groups, menus, permissions, tokens, sessions,
     resources, combobox, email repository, schedule jobs, process/activity logs, barcode formats)
mst  t_mst_uom, t_mst_partner, t_mst_item, t_mst_item_qc_profile, t_mst_item_partner,
     t_mst_item_relation, t_mst_location, t_mst_equipment, t_mst_user_profile,
     t_mst_user_location, t_com_attachment, t_com_config, t_com_running            (13)
lab  t_lab_test_method, t_lab_test_parameter, t_lab_mpn_reference, t_lab_frequency_rule,
     t_lab_frequency_counter, t_lab_spec, t_lab_sampling_plan, t_lab_sampling_plan_item,
     t_lab_receipt, t_lab_sample, t_lab_sample_part, t_lab_document_review, t_lab_test,
     t_lab_test_run, t_lab_test_measurement, t_lab_special_request,
     t_lab_special_request_item                                                   (17)
wf   t_wf_workflow, t_wf_workflow_step, t_wf_transition, t_wf_step_condition,
     t_wf_approval_task, t_wf_action_log                                          (6)
coa  t_coa_template, t_coa_template_item, t_coa_certificate, t_coa_certificate_line (4)
nc   t_nc_document, t_nc_document_item, t_nc_item_disposition, t_nc_email_template (4)
iqc  t_iqc_check_run, t_iqc_check_measurement, t_iqc_acceptance_standard           (3)
inv  t_inv_reserve_sample, t_inv_request, t_inv_request_item, t_inv_transaction    (4)
intg t_intg_instrument_reading, t_intg_message_log, t_intg_inbox, t_intg_outbox,
     t_intg_ocr_result, t_intg_ocr_result_item                                    (6)
rpt  t_rpt_daily_lab_summary                                                      (1)
```

Core flow:

```
mst.t_mst_item ─┬─< lab.t_lab_spec >── lab.t_lab_test_method ──< lab.t_lab_test_parameter
          │        │
          └─< lab.t_lab_receipt ──< lab.t_lab_sample ──< lab.t_lab_test ──< lab.t_lab_test_run ──< lab.t_lab_test_measurement
                 │  (parent_receipt_id: FG -> Bulk)   │
                 │                                    └── spec_id (exact version)
                 └──< coa.t_coa_certificate ──< coa.t_coa_certificate_line ── test_id

any entity (receipt / sample / test / nc / coa / iqc / inv request)
   ── <x>_status (CHECK), current_step_id ── wf.t_wf_workflow_step (menu_id → sec.t_com_menu) ── wf.t_wf_workflow
   ──< wf.t_wf_action_log      (who did what, when, result, remark, signature)
   ──< wf.t_wf_approval_task   (pending: user/role inbox)
   ──< mst.t_com_attachment    (files, signatures)

intg.t_intg_instrument_reading (LabX / balance JSON) ── test_run_id ──> lab.t_lab_test_run
```

Create script with a description of which legacy tables each new table replaces (MS_Description on every table): [LIMS_V2_Database_Create.sql](LIMS_V2_Database_Create.sql); column detail in [LIMS_V2_Data_Dictionary.md](LIMS_V2_Data_Dictionary.md).

### 4.1 Why measurement rows (not 227 tables, not one wide table)

| Option | Pros | Cons | Verdict |
|---|---|---|---|
| Keep 1 table per test | strong typing per column | 227 tables, DDL per new test, copy x stage | rejected |
| 1 wide table with all parameters | simple SQL | 300+ sparse columns, still DDL per new test | rejected |
| JSON column per run | flexible, 1 row per run | weak typing, harder trending/statistics | used only for raw instrument payloads (`intg.t_intg_instrument_reading`) |
| **Parameter rows** (`test_measurement`) | no DDL for new test, typed `decimal`, easy trending (`WHERE test_parameter_id = x`), one UI component | needs pivot for legacy-shaped reports | **chosen** - pivot views (`lab.v_lab_form_mic_tpc` example) keep RDL reports working |

Size check: today the 227 lab tables hold 428 k rows x ~5 value columns ≈ 2.1 M measurement rows; with a 3-column PK (`bigint, int, smallint`) + `decimal(18,6)` + small text and PAGE compression this is ~60-80 MB - well within single-index seek territory.

### 4.2 Legacy → V2 mapping (main entities)

| V2 table | Legacy source(s) | Key transformation |
|---|---|---|
| `mst.t_mst_item` (+`item_qc_profile`) | `t_wms_item`, `t_wms_item_rm/_fg/_bulk/_pm/_qa`, `t_sw_item`, `t_st_item`, `RM_master` | `item_type` from subtype table; QC flags → profile; `is_active 'YES'` → `1` |
| `mst.t_mst_partner` | `t_wms_supplier` (S), `t_lims_manufacturer` (M) | `partner_type`; address lines concatenated |
| `mst.t_mst_location` | `t_wms_wh`, `t_st_building`, `t_sw_building`, `t_nc_building`, `t_wms_wh_item_line`, `t_inv_location*`, `t_sw_building_item` | hierarchy via `parent_location_id`; de-duplicate building codes across modules |
| `sec.t_com_combobox_item` | 4 combobox tables, `t_lims_prefix_limit`, `t_lims_selection_status`, `t_nc_trouble`, `t_wms_reason`, distinct status strings | `group_code` per source list |
| `lab.t_lab_test_method` / `test_parameter` | 3 analysis-method tables, `t_lims_process_control`, column lists of the 227 lab tables | one method per lab form; one parameter per value column |
| `lab.t_lab_spec` | `t_lims_manage_method_item`, `t_sw_/t_st_manage_method_item`, `t_lims_manage_process_control`, `t_lims_manage_coa_parameter` | parse `standard_result(_between)` into `limit_min/max/text`; build versions from distinct snapshots found in tests |
| `lab.t_lab_receipt` | `t_lims_inbound_receive` (RM), `_bulk` (BLK), `_fg` (FG, `bulk_receipt_detail_id` → `parent_receipt_id`), swab / waste-water / special-test receive | `expiry_date 'yyyyMMdd'` → `date`; drop copied names |
| `lab.t_lab_sample` | 6 `*_qaqc_scan*` tables | step columns → `wf.t_wf_action_log` |
| `lab.t_lab_test` | 9 analysis/process-control test tables | `result nvarchar` → `result_num` (+qualifier `<`, `ND`) or `result_text`; step columns → `wf.t_wf_action_log` |
| `lab.t_lab_test_run` / `test_measurement` | 227 lab tables + packing inspection header/detail | 1 lab row → 1 run (`is_repeat`, `recheck_round`) + N measurements; packing `box_id` → `replicate_no` |
| `wf.t_wf_action_log` | 13 log tables + all `*_submit_*/approve_*/review_*` column groups | `transaction_type/log_type` strings → `step_id` + `action_code` |
| `wf.t_wf_approval_task` / `workflow*` | `t_nc_approval_route*`, `t_nc_document_apporve(_detail)`, judgement-building approve | NC route engine generalised for all modules |
| `coa.*` | `t_lims_coa`, `t_lims_coa_additional_*`, `t_lims_coa_mapping_item`, `t_lims_coa_parameter(_mapping)` | certificate linked to receipt; lines linked to tests |
| `nc.*` | `t_nc_document`, `t_nc_document_item`, `t_nc_document_item_judgement(_building)` | 6 category bits → `product_class_id`; consideration column groups → `item_disposition` rows |
| `iqc.t_iqc_check_run/measurement` | 20 `t_iqc_*` tables | same method/parameter pattern |
| `inv.*` | 12 `t_inv_*` tables | issue + disposal requests merged by `request_type` |
| `mst.t_com_running` | 17 running tables | `(sequence_code, period_key)` |
| `mst.t_com_attachment` | `t_lims_documents`, `t_lims_upload_document`, `t_lims_master_file`, `t_nc_document_import_file`, all `image` signature columns | binary content out of the DB (file share / blob) |
| `intg.*` | 11 `t_host_lims_*`, `t_iqc_machine_data/scale_data`, `t_interface_*`, `t_lims_interface_fg_to_wms`, used `t_host_wms_*_export` | JSON payload + status |
| **dropped** | 65 unreferenced tables, 144 empty placeholders, temp/backup tables, WMS framework (`t_com_api_*`, `t_com_web_*`, picking) | archive a one-time backup before cut-over |

---

## 5. Tuning recommendations for V2

### 5.1 Keys and data types

| Topic | Recommendation | Reason |
|---|---|---|
| Clustered PK | `bigint` + `<schema>.seq_<entity>_id` sequence (transactions, allows EF Core HiLo batching), `int/smallint IDENTITY` (masters) | random GUIDs caused 99 % fragmentation and 16-byte FKs everywhere |
| External / API ids | if needed, add `uniqueidentifier DEFAULT NEWSEQUENTIALID()` as a unique NC column, never as the clustered key | |
| Measurements | `decimal(18,6)`; results split into `result_num` / `result_text` / `result_qualifier` | `float` rounding on COA; numeric trending impossible on `nvarchar` |
| Dates | `date` for business dates (mfg/expiry/receive), `datetime2(0)` for audit, `datetime2(3)` for logs | `nvarchar(8)` dates cannot be range-searched or validated |
| Flags | `bit NOT NULL DEFAULT` | replaces 'YES'/'NO' strings |
| Status / types | FK to `sec.t_com_combobox_item` or `char(1..3)` code with CHECK | 1.47 M repeated status strings today |
| User columns | `varchar(50)` login (or `int` FK to `sec.t_com_user`) | |
| Files / signatures | metadata in `mst.t_com_attachment`, content on file storage | `image` type is deprecated and bloats backups |
| Concurrency | `rowversion` only on mutable aggregates (receipt, sample, test, spec, nc, coa) | today 193 tables carry it, incl. append-only logs |

### 5.2 Index strategy

- Index **every FK** used for navigation (create script already includes them: `IX_t_lab_sample_receipt`, `IX_t_lab_test_sample`, `IX_t_lab_test_receipt` ...).
- **Work-queue filtered indexes** - the app's main screens are "what is waiting for my step":
  `lab.t_lab_test (current_step_id, created_at) WHERE judgement IS NULL`, `wf.t_wf_approval_task (...) WHERE status = 'P'`, `intg.t_intg_instrument_reading ... WHERE status = 'N'`, `sec.t_com_email_sending_repository ... WHERE status = 'P'`.
- **Lot traceability**: `lab.t_lab_receipt (item_id, lot_number)` and `(lot_number)` - covers the top missing-index requests on `t_lims_inbound_receive_fg` and `t_lims_transaction`.
- **Spec lookup**: filtered `lab.t_lab_spec (item_id, stage_code, partner_id) WHERE is_active = 1 AND effective_to IS NULL` - covers the `t_lims_manage_method_item (item_rm_id, is_active, supplier_id)` request.
- **Audit**: `wf.t_wf_action_log (entity_type, entity_id, action_at)`; avoid more than 2 NC indexes on log tables.
- Rules: no index on low-selectivity columns alone (`approve_status`), no duplicate keys, name indexes `ix_<table>_<purpose>`, review `sys.dm_db_index_usage_stats` quarterly and drop indexes with zero reads.

### 5.3 Database-level settings

| Setting | Value | Why |
|---|---|---|
| Compatibility level | 150 (SQL 2019) / 160 (SQL 2022) | scalar UDF inlining, batch mode on rowstore, better CE (legacy DB is 120) |
| `READ_COMMITTED_SNAPSHOT` | ON | readers do not block writers; remove all `NOLOCK` hints |
| Query Store | ON (READ_WRITE, capture AUTO) | regression detection, plan forcing |
| Recovery model | FULL + log backups (prod) | LIMS data is regulated (ISO 17025 / GMP audit trail); legacy is SIMPLE |
| Files | pre-size data/log, fixed MB growth (not 10 %), separate drive from `C:\Program Files` | legacy log = 1 MB with 10 % growth on system drive |
| Compression | PAGE on `wf.t_wf_action_log`, `lab.t_lab_test_measurement`, `intg.t_intg_message_log` | append-only, highly repetitive |
| Statistics | AUTO_UPDATE_STATISTICS_ASYNC ON; weekly `UPDATE STATISTICS` on hot tables | |
| Maintenance | with ever-increasing keys, index rebuild rarely needed; reorganise only > 30 % fragmentation and > 1,000 pages | |

### 5.4 Volume management

- Current growth ≈ 450 k log rows/year. `wf.t_wf_action_log` reaches ~5 M rows in 10 years - a single clustered table with compression is sufficient. Partitioning (by year on `action_at`) only becomes worthwhile above ~50 M rows or if archive switching is required.
- Retention: keep online the regulatory period (e.g. 5-7 years), move older years to an `LIMS_ARCHIVE` database via scheduled job.
- Reporting / trending (spec vs result over time, supplier performance): add a **nonclustered columnstore** on `lab.t_lab_test (spec_id, receipt_id, result_num, judgement, created_at)` or feed a reporting replica, instead of heavy views on OLTP.

### 5.5 Code & integration practices

- Replace scalar UDFs used in views with inline TVFs or computed in the app.
- No cursors for set operations; no `SELECT *` in views (breaks when columns change).
- Replace linked-server reads of `10.232.50.55.WM3` with an integration service writing to `intg.t_intg_message_log` (decoupled, retryable, observable).
- Number generation through `mst.t_com_running` with `UPDATE ... OUTPUT` in one statement (or native `SEQUENCE`) - no `SELECT MAX()+1`.
- Keep credentials out of tables (`t_nc_email_template.email_password_encode_sender`) and out of `Web.config`/`App.config` in source control (currently `sa` credentials are committed) - use a secrets store and a least-privilege SQL login for the app.

---

## 6. Migration approach (legacy DB stays read-only)

1. **Build V2 empty** with `LIMS_V2_Database_Create.sql` on a new database; seed `sec` (application, menus, groups, combobox, resources), `workflow`, `test_method`, `test_parameter` (generated from the lab-table column lists in the Schema Reference).
2. **ETL in read-only mode** from LIMS_NK (SSIS / .NET job / `INSERT ... SELECT` from a *restored copy*), order: masters → spec → receipt → sample → test → run/measurement → action_log → coa/nc/iqc/inv → attachments. Use `legacy_id` to resolve FKs.
3. **Reconcile** per entity: row counts, sum of numeric results, count of PASS/NOT PASS per year, sample of 100 lots compared end-to-end (receipt → COA).
4. **Compatibility views** for reports that still need the old shape (`lab.v_lab_form_*`).
5. **Parallel run** one month: legacy app on LIMS_NK, V2 app on V2, nightly delta ETL; compare outputs.
6. **Cut-over**: freeze LIMS_NK (read-only), final delta, switch app. Keep LIMS_NK as read-only archive.

Open points to confirm with the business:

- Is `10.10.60.117` production or a copy (data almost stops in early 2026)?
- Which of the 65 unreferenced tables are used by external tools (Crystal/RDL reports on `LIMS_NK_Report`, Excel links)?
- Required retention period and e-signature rules (21 CFR Part 11 style?) - affects `wf.t_wf_action_log` immutability (consider ledger tables on SQL 2022).
- Should Swab/Waste-water and Special Test stay in the same database (proposed) or become separate bounded contexts?

---

## 7. Quick reference - largest wins

| # | Change | Effect |
|---:|---|---|
| 1 | 227 lab tables → `test_run` + `test_measurement` | -224 tables; new test without DDL |
| 2 | 13 log tables + 368 step columns → `wf.t_wf_action_log` | -1 GB, one audit trail, flexible approval routes |
| 3 | 6 receive / 6 scan / 9 test tables → `receipt` / `sample` / `test` | one code path for RM / Bulk / FG / Swab / Special |
| 4 | Integer clustered keys + FK indexes | eliminates 99 % fragmentation and key lookups |
| 5 | Spec versioning | removes copied limit columns, correct audit of judgement basis |
| 6 | Shared masters (item / partner / location / lookup / uom / user) | -40 tables, no cross-module inconsistency |
| 7 | Drop 65 unused + 144 empty tables | smaller surface, faster deployments |

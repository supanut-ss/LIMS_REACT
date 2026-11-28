# LIMS V2 - Alignment with BS-Platform (from BS-Skills)

> Source: team skill repo `phayungsakp/BS-Skills` (commit `5938c30`: skills `bs-platform`, `bs-platform-design-system`, `bs-wm3`), cross-checked on 2026-11-28 against the local BS-Platform source (`D:\GitSource\auot_sortation_cp_all`: `BS-API-Core/ApiCore/appsettings.json`, `Services/Implementation/DynamicCrudService.cs`, `BS-API-Secure/Authentication`).
> This document changes how the V2 design is applied; where it conflicts with [LIMS_V2_Backend_Design.md](LIMS_V2_Backend_Design.md), this document wins and the design has been updated accordingly.

---

## 1. What the skills tell us

| Skill | Scope | Meaning for LIMS |
|---|---|---|
| `bs-platform` | React (CRA/CRACO, React 19, MUI 7, MUI X Pro `7.29.9` exact) + Ocelot gateway + .NET services; metadata-driven CRUD (`DynamicController`), DB-managed menus/permissions/resources in `sec` | **Target platform for LIMS V2** |
| `bs-platform-design-system` | theme tokens, 6 presets, dark mode, BS components, dense data screens | Rules for the future React frontend |
| `bs-wm3` | WM3 / WMS_NEW: WebForms .NET 4.5.2, EF6 edmx, `WM3` + `WM3_Security`, `is_active 'YES'/'NO'` | **Legacy LIMS_AJT_NK is a WMS_NEW fork** (same projects `WMS_NEW`, `WMS_NEW.Access`, `WMS_NEW.Source`, `SecurityM.*`, `Prototype.Providers 2`): these rules apply to maintaining the current LIMS until cut-over |

Facts verified in the local platform source:

| Fact | Evidence |
|---|---|
| `DynamicCrud:AllowedSchemas` = `dbo, sec, tmt, imp, ams, rfi, inv, oms, noti, rpt, ais` (this fork adds `oms`) | `BS-API-Core/ApiCore/appsettings.json:16` |
| Security service reads `SERVERDB_SECURITY` and schema `DB_SCHEMA` (default `sec`) | `BS-API-Secure/Authentication` |
| Dynamic insert supports PK defaults `NEXT VALUE FOR <seq>`, skips identity / `timestamp` / `rowversion`, fills `create_by`, `update_by`, `update_date` from the JWT user | `DynamicCrudService.cs:468-516` |
| Dynamic update skips PK / identity / rowversion and sets `update_date`; **no optimistic-concurrency check** | `DynamicCrudService.cs:570-580` |
| Grid paging = `OFFSET/FETCH` + `COUNT(*)` | `DynamicCrudService.cs:106, 211, 293` |
| Reports = Jasper (`BS-Report-Manager-Viewer/JasperRunner`), document printing = `BS-Printing-Manager` (DinkToPdf) | folder structure |

The V2 naming convention already taken from WCS (`create_by`/`create_date`/`update_by`/`update_date`/`rowversion`, `seq_<entity>_id` defaults, `sec` schema) is exactly what `DynamicCrudService` expects - LIMS masters work with BSDataGrid without extra code.

---

## 2. Adjusted approach

### 2.1 Two kinds of endpoint (biggest change)

| Kind | Served by | Used for | Rule |
|---|---|---|---|
| **A. Generic data** | existing `BS-API-Core` `DynamicController` (`/gateway/v1/api/dynamic/*`) | master CRUD screens, read-only lists, work queues, history, lookups (`combobox`, `autocomplete`) | only tables/views **without business invariants**; schema must be in `AllowedSchemas` |
| **B. LIMS commands** | new service `bs_lims_api` (`/gateway/v1/api/lims/*`) | receive, QC Center scan + test plan, save lab run, workflow transitions, QMR decision, COA issue, NC routing, instrument mapping | everything that enforces BR-01..BR-14, roll-ups, outbox, e-signature |

Consequences for [LIMS_V2_Backend_Design.md](LIMS_V2_Backend_Design.md) §8.2: the `/masters/*`, `/queues/*`, `/receipts/{id}/history` and most `GET` endpoints are **not** written in the LIMS service; they are BSDataGrid/DynamicController reads of tables and `v_*` views. The LIMS service keeps only commands and the few reads that need logic (`/lab/forms/{methodCode}`, `/receipts/{id}/qmr-summary`, QR validation).

### 2.2 Which tables go through DynamicController

| Through `dynamic/*` (BSDataGrid) | Through `lims/*` only (read via views, write via commands) |
|---|---|
| `mst.t_mst_uom`, `t_mst_partner`, `t_mst_item`, `t_mst_item_qc_profile`, `t_mst_item_partner`, `t_mst_item_relation`, `t_mst_location`, `t_mst_equipment`, `t_mst_user_profile`, `t_mst_user_location`, `t_com_config` | `lab.t_lab_receipt`, `t_lab_sample`, `t_lab_test`, `t_lab_test_run`, `t_lab_test_measurement`, `t_lab_frequency_counter`, `t_lab_document_review` |
| `lab.t_lab_test_method`, `t_lab_test_parameter`, `t_lab_mpn_reference`, `t_lab_frequency_rule`, `t_lab_sampling_plan(_item)` | `lab.t_lab_spec` (immutable versions - edit via enhanced SP `lab.usp_lab_spec_crud` or a LIMS command, never plain update) |
| `wf.t_wf_workflow`, `t_wf_workflow_step`, `t_wf_transition`, `t_wf_step_condition` (admin) | `wf.t_wf_action_log` (read-only), `wf.t_wf_approval_task` |
| `coa.t_coa_template(_item)`, `nc.t_nc_email_template`, `iqc.t_iqc_acceptance_standard` | `coa.t_coa_certificate(_line)`, `nc.t_nc_document*`, `iqc.t_iqc_check_*`, `inv.*` transactions, `intg.*` |

Add to `BS-API-Core` `DynamicCrud:AllowedSchemas`: **`mst, lab, wf, coa, nc, iqc`** (`inv`, `rpt`, `sec`, `imp`, `noti` are already there). Put `intg` in it only for the admin monitoring views. Writes to the right-hand column are blocked by not granting the grid any add/edit/delete permission and, for defence in depth, by an `ForbiddenTables`-style write list (or DB permission: the Core API login has `SELECT` only on those tables).

### 2.3 Views for grids and queues

BSDataGrid reads `bsPreObj` (schema) + `bsObj` (table/view) with OFFSET paging, server filter/sort and `COUNT(*)`. To keep queues fast:

- One view per screen: `v_lab_queue_qc_center`, `v_lab_queue_tester`, `v_lab_queue_reviewer`, `v_lab_queue_supervisor`, `v_lab_queue_qmr`, `v_lab_receipt_history`, `v_lab_lot_trace` ...
- **Put the open-work predicate inside the view** (`WHERE t.judgement IS NULL AND t.current_step_id = <step>`), with literals, so SQL Server can use the filtered indexes (`IX_t_lab_test_queue` etc.) - a predicate passed later through `bsObjWh` with parameters may not match a filtered index.
- Always expose the key column and set `bsKeyId` in the page (views have no PK metadata).
- No `SELECT *`, no scalar UDFs per row (legacy `v_lims_qaqc_scan_fg` problem), join only masters needed for display.
- Data scope (BR-14): the Core API does not know `mst.t_mst_user_location`. Queue views join a scope view (`v_mst_user_location_scope`) and the page passes the user via enhanced SP mode, or the queue is served in **enhanced stored procedure mode** (`bsStoredProcedure="usp_lab_queue_get"`, `@in_vchUserId` filled by the platform) - recommended for every scoped queue.
- Keyset paging from the earlier design is dropped for grids (BSDataGrid uses offset); filtered views keep the row count small, so offset is fine. Keyset remains only for large exports in the LIMS service.

### 2.4 Enhanced stored procedure contract

For SP-mode grids (scoped queues, spec editing) follow the platform parameter names so mapping needs no config:

| Parameter | Type | Meaning |
|---|---|---|
| `@in_vchOperation` | `varchar(10)` | `SELECT` / `INSERT` / `UPDATE` / `DELETE` |
| `@in_intPage`, `@in_intPageSize` | `int` | paging |
| `@in_vchUserId` | `nvarchar(40)` | current user (from JWT) → scope + audit |
| `@in_vchSortModel`, `@in_vchFilterModel` | `nvarchar(max)` | JSON from BSDataGrid |

Name: `<schema>.usp_<module>_<object>_<verb>` (e.g. `lab.usp_lab_queue_get`, `lab.usp_lab_spec_crud`). Command timeout in the platform is 120 s - LIMS SPs must stay well below the §9 budgets.

### 2.5 Concurrency

DynamicController updates have no `rowversion` check (last write wins). Accepted for low-contention masters. All GxP-relevant changes go through LIMS commands, which keep `rowversion` → `ETag`/`If-Match` (design §8.3).

### 2.6 LIMS service conventions (same as other BS services)

| Item | Convention |
|---|---|
| Project / container | `BS-API-Lims` (solution layout of design §7.1), compose service `bs_lims_api` on port 8080 in the internal network |
| Config | `DotNetEnv.Env.Load()`; `SERVERDB` and `SERVERDB_SECURITY` (both point to the LIMS database because `sec` lives inside it), `DB_SCHEMA=sec`, `DB_PROVIDER=SqlServer`, JWT `ISSUER_SIGIN_KEY` / `EXPIRES` / `REFRESH` shared with `auth_api`; `.env.example` with names only |
| DB access | Dapper reads through the platform `ISqlConnectionFactory`; EF Core for command aggregates. **LIMS is SQL Server only** (sequences, filtered indexes, `OUTPUT`, `UPDLOCK`, RCSI are part of the performance design) - state this in the service README; no `ISqlDialect` branches |
| Gateway | every endpoint = controller + Ocelot route with `AuthenticationOptions` (Bearer) + `RateLimitOptions`; anonymous routes: none |
| Auth / permission | JWT validated with `TokenManagement`; menu permission `is_view/is_add_view/is_edit_view/is_delete_view` from `sec.t_com_user_group_menu` (design §10.1) |
| Activity log | API calls logged to `sec.t_activity_log` like other services; business audit in `wf.t_wf_action_log` |
| Version | .NET of the platform (currently `net9.0`) |

### 2.7 Use platform services instead of building them

| Need in LIMS | Platform service | DB objects required in the LIMS database |
|---|---|---|
| COA PDF, lab result report, special test report | `BS-Report-Manager-Viewer` (Jasper) / `BS-Printing-Manager` (DinkToPdf) | `rpt.t_com_config_report`, `rpt.t_com_config_report_filter` (copy from WCS `rpt`) |
| Master import (items, specs, suppliers), legacy data staging | `BS-Import-Export-Manager` (staging tables, column mapping) | `imp.*` (5 tables in WCS) |
| "Sample arrived", "test waiting for review", NC assignment alerts | `BS-Notification` (SignalR) | `noti.*` (3 tables + 8 SPs in WCS) |
| Handheld scan at QC Center / warehouse (optional) | `BS-API-Mobile` | as needed |

Reporting section of the design changes: SSRS/RDL only for the transition period; target = Jasper templates driven by `rpt.t_com_config_report`, reading the `v_lab_form_*` / report views.

### 2.8 Frontend rules to carry into the (later) React work

Not designed now, but the backend must fit them:

- Pages use `BSDataGrid` (server CRUD / views / SP mode), `BSDialog`, `BSAutoComplete`, `BSFilterCustom`; HTTP only via `AxiosMaster` / hooks; no raw MUI table or fetch.
- Labels from `sec.t_com_resource` with **resource group = table/view name** (`getResources("t_lab_receipt", lang)`) → seed resources per LIMS table/view for TH/EN.
- Permissions from the menu row (`PermissionRoute` → `permission.is_add/is_edit/is_delete`); menu changes need re-login.
- MUI X `@mui/x-data-grid` and `-pro` **exactly `7.29.9`** (team licence) - run `bs-profile.ps1` before every frontend build.
- Theme tokens only, light + dark + 6 presets, dense data screens, status = color + text.
- The lab result entry form (one component for all test methods, driven by `GET /lims/lab/forms/{methodCode}`) is the only screen that is not a BSDataGrid page; build it from BS inputs (`BSTextField`, `BSDatepicker`) inside `BSDialog`.

---

## 3. Migration notes from the WM3-style security DB

Legacy `LIMS_NK_Security` follows the **WM3_Security** model (bs-wm3), the target `sec` follows **BS-Platform**:

| Legacy (WM3_Security style) | Target `sec` |
|---|---|
| `t_com_menu.menu_id` GUID `varchar(40)`, `process` = `~/Folder/Page.aspx` | `menu_id int` (sequence `MenuID`), `process` = React route |
| `t_com_resource_master` + `t_com_resource_detail` | `t_com_resource` (`resource_group`, `resource_name`, `resource_en`, `resource_th`) |
| `is_active 'YES'/'NO'` | `bit` |
| `t_com_user_group_menu.is_active` | `is_view`, `is_add_view`, `is_edit_view`, `is_delete_view` |
| user ↔ group mapping of the legacy DB (WM3 `GetMenu` is called with the user's groups - verify whether a LIMS user has more than one) | one `user_group_id` per user → where a legacy user has several groups, create a combined group |

Menus are rebuilt for the new screens (not copied 1:1); the legacy group-menu matrix is used to decide which new group gets which menu.

## 4. Team practice: a `bs-lims` skill

BS-Skills' own rule: "a skill with stale facts is worse than none". Once the V2 design is approved, add `skills/bs-lims/` to BS-Skills (same format: `SKILL.md` with `description: Use when ...`, long content in `references/`):

- `SKILL.md` - schemas, naming, endpoint kinds (A/B), workflow engine rules, BR-01..BR-14 one-liners, verification commands.
- `references/schema.md` - generated from `LIMS_V2_Data_Dictionary.md`.
- `references/workflow.md` - steps/transitions per workflow (design §5.2).
- `scripts/` - the DDL generator check (create on LocalDB, fail on system-named constraints).

Update it in the same PR whenever schema, routes or rules change.

## 5. Decisions needed

| # | Question | Proposed |
|---:|---|---|
| 1 | Besides `sec`, also copy `rpt`, `imp`, `noti` platform tables from WCS into the LIMS database so Report Manager, Import-Export Manager and Notification can be used? | yes (structure only, same as `sec`) |
| 2 | Add `mst, lab, wf, coa, nc, iqc` to `DynamicCrud:AllowedSchemas` of the LIMS deployment of BS-API-Core | yes |
| 3 | Scoped queues: enhanced SP mode (`@in_vchUserId`) vs views + client-side scope | enhanced SP mode |
| 4 | COA certificate print: Jasper (Report Manager) or DinkToPdf (Printing Manager)? | Jasper for reports, DinkToPdf only if a fixed HTML layout is preferred |
| 5 | Create the `bs-lims` skill in BS-Skills after approval | yes |

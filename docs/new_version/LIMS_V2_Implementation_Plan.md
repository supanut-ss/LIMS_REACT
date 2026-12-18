# LIMS V2 - Implementation Plan (Database first, LocalDB)

> Status: draft for review · 2026-11-28 (rev. 3: database name `LIMS2`; Special Test, NC, IQC, Reserve sample and LabX/OCR are optional modules and their tables are **not** created at start - the baseline contains only what the core uses)
> Inputs: [LIMS_V2_Backend_Design.md](LIMS_V2_Backend_Design.md) · [LIMS_V2_BS_Platform_Alignment.md](LIMS_V2_BS_Platform_Alignment.md) · [LIMS_V2_Naming_Convention.md](LIMS_V2_Naming_Convention.md) · [LIMS_V2_Data_Dictionary.md](LIMS_V2_Data_Dictionary.md) · [LIMS_V2_Database_Create.sql](LIMS_V2_Database_Create.sql) · [LIMS_NK_Normalization_Tuning_Analysis.md](LIMS_NK_Normalization_Tuning_Analysis.md)
> Scope of this plan: the **database layer per module** (tables, seed, views, stored procedures, test data, DB tests). API (`bs_lims_api`) and React work are listed only as the follow-on of each phase.

---

## 1. Approach

1. **Database first, module by module.** Each phase delivers a working slice of the database for one module: tables checked against the design, reference/seed data, the views BSDataGrid reads, the stored procedures that hold set-based logic, test data, and an automated DB check. The API and screens of that module start only after its DB slice is done.
2. **LocalDB until the schema is stable.** Development runs on `(localdb)\MSSQLLocalDB` (SQL Server 2019, 15.0.4382 - installed), database **`LIMS2`**. The database is rebuilt from scripts at any time; nothing is created on `10.10.60.x` servers before phase 10.
3. **Scripts are the source of truth.** No manual change in SSMS without a script in the repo. Tables come from the generator ([tools/gen_lims_v2_ddl.py](tools/gen_lims_v2_ddl.py)); everything else (seed, views, SPs) is hand-written SQL in versioned folders.
4. **Core first, optional later.** The core scope is masters + RM/PM inbound QC (defines the common engine), then Bulk/FG, Customer COA, Swab and Waste water (design §14.4 order). **Special Test, NC, IQC, Reserve sample inventory and the LabX/OCR integrations are optional modules** (§4): planned, not scheduled, built in the future on top of the core.
5. **Team skills are the working rules.** All DB, API, gateway and frontend work follows the `bs-platform` skill (DynamicController / `AllowedSchemas`, Ocelot routes, `sec` menus and resources, enhanced SP contract, MUI X `7.29.9` exact); every screen, dialog and component follows `bs-platform-design-system` (theme tokens, presets, dark mode, BS components). Where the live platform source differs from a skill, the source wins and the skill is updated. Legacy LIMS_AJT_NK maintenance until cut-over follows `bs-wm3`.

### 1.1 Current state (checked 2026-11-28)

| Item | State | Impact on the plan |
|---|---|---|
| Create script (core) | **60 tables = 40 LIMS + 20 `sec`**, 20 sequences (12 + 8 `sec`), 68 FKs, schemas `sec, mst, lab, wf, coa, intg, rpt`; generated with the default (core) option and created on a scratch LocalDB on 2026-11-28: exit code 0, 0 system-named constraints outside `sec` | tables are ready; phases mostly add seed, views and SPs |
| Optional-module tables | 18 tables (`lab.t_lab_special_request(_item)`, `wf.t_wf_step_condition`, `wf.t_wf_approval_task`, `nc.*`, `iqc.*`, `inv.*`, `intg.t_intg_instrument_reading`, `intg.t_intg_ocr_result(_item)`) + the column `lab.t_lab_receipt.special_request_item_id` and the CHECK words `'ST'` (stage) and `'INSTRUMENT'`/`'OCR'` (run source) stay **defined** in the generator but are **not created**; no core table references them (the generator stops if one does) | each optional module is created later with `gen_lims_v2_ddl.py --with Ox` → reviewed migration script (§4) |
| LIMS views | only `lab.v_lab_form_mic_tpc` (example) | all queue/history/lookup views still to write |
| LIMS stored procedures | none (only 21 `sec` SPs) | `usp_lab_queue_get`, `usp_lab_spec_crud`, roll-up SPs still to write |
| Seed data | none | `sec` application/menus/groups/resources/combobox, workflows, frequency rules, test methods still to write |
| Schema change mechanism | create script only works on a **new** database | fine for LocalDB (drop + recreate); a migration mechanism is needed before the first shared server (phase 10) |
| Platform tables `rpt`, `imp`, `noti` | not in the create script | depends on decision D1 (§6) |
| `BS-API-Core` `AllowedSchemas` | `dbo, sec, tmt, imp, ams` | core adds `mst, lab, wf, coa, rpt`; `nc`, `iqc`, `inv` are added only when that optional module starts |
| LocalDB | `LIMS2` created by `db/lims_v2/scripts/Reset-LimsLocalDb.ps1` (phase 0); the 58 leftover `LimsApiTests_*` databases were dropped | - |
| Docker | root `docker-compose.yml` points to `10.10.60.60` (`Timesheet`) | LocalDB uses named pipes and **cannot be reached from containers** → in the LocalDB period run the .NET services with `dotnet run` on the host, or switch to SQL Server in Docker (decision D6) |

---

## 2. Repository layout for database work

Proposed new folder `db/lims_v2/` (root of the repo, next to the BS-* services):

```
db/lims_v2/
  (baseline = docs/new_version/LIMS_V2_Database_Create.sql, generated; one copy only, read from there)
  seed/                              # idempotent MERGE scripts, run in name order
    010_sec_application.sql
    020_sec_user_group.sql
    030_sec_menu_<module>.sql
    040_sec_resource_<module>.sql
    050_sec_combobox.sql
    100_mst_<entity>.sql
    200_wf_<workflow>.sql
    300_lab_<config>.sql
  views/<schema>/v_<module>_<name>.sql          # CREATE OR ALTER VIEW
  procedures/<schema>/usp_<module>_<object>_<verb>.sql   # CREATE OR ALTER PROCEDURE
  functions/<schema>/fn_<name>.sql
  testdata/NN_<module>/*.sql         # demo / test data only, never run outside DEV (NN = module order)
  tests/<module>/*.sql               # assertion scripts (RAISERROR on failure)
  config/                            # examples for local service configuration (no secrets)
  scripts/
    Reset-LimsLocalDb.ps1            # drop + create LIMS2 + functions + views + SPs + seed + (optional) testdata + tests
    Test-LimsDb.ps1                  # run tests/ only
```

Rules:
- Views, SPs and functions are `CREATE OR ALTER` so they can be re-run without dropping.
- Seeds are `MERGE` on natural keys (menu code, workflow code + step code, combobox group + value) so they are idempotent and safe to re-run.
- Every phase adds its files here; one PR per phase (or per module inside a phase).
- Only tables the core really uses are created. Optional modules get their tables (migration) and their own sub-folders (`seed/…_st_…`, `views/nc/…`) when they start, so the core never depends on them.
- `testdata/` is never deployed beyond DEV/TEST.

---

## 3. Core phases

Each phase lists the DB deliverables and the Definition of Done (DoD). "Tables" = already in the create script; the phase reviews them against the module rules and changes the generator if needed (then regenerates).

### Estimates and targets

| Item | Value | Basis |
|---|---|---|
| Size per phase | S ≈ up to 1 week, M ≈ 1-2 weeks, L ≈ 2-4 weeks, one developer, DB work only | **first guess**, not based on measured team velocity; re-estimate after phase 0 and after the phase 4 spike |
| Agreed performance budgets | work queue p95 300 ms, submit/approve p95 300 ms, QC Center receive p95 500 ms ... | design §9.1 - measured at the **API**, production server, 50 users, 10-year volume |
| Provisional DB targets (this plan) | queue view page of 50 rows + `COUNT(*)` ≤ 50 ms; dashboard refresh SP ≤ 5 s | **working targets** chosen to leave room inside the API budgets; measured on LocalDB with generated data, so they only catch gross problems (scans, missing index). Replace with measured values once a server and migrated volume exist (phases 10-11) |

### Overview

| Phase | Module | Schemas / main tables | Depends on | Size |
|---:|---|---|---|:-:|
| 0 | Local DB foundation (`LIMS2`) | all (baseline) | - | S |
| 1 | Security & platform (`sec`) | `sec.*` | 0 | S |
| 2 | Master data (`mst`) | `mst.*` | 1 | M |
| 3 | Workflow engine (`wf`) | `wf.*` | 1 | M |
| 4 | Lab configuration (methods, specs, frequency) | `lab.t_lab_test_method` … `t_lab_sampling_plan_item` | 2, 3 | L (re-estimate after spike) |
| 5 | **RM / PM inbound QC** (reference flow) | `lab.t_lab_receipt` … `t_lab_test_measurement`, `intg.t_intg_inbox/outbox` | 4 | L |
| 6 | Bulk / IP + process control, FG + FG→WMS | same `lab` tables (stage data) + `intg.t_intg_outbox` | 5 | M |
| 7 | Customer COA | `coa.*` | 5 (6 for FG COA) | M |
| 8 | Swab, Waste water | `lab` core (stage `SWAB`, `WW`) + `lab.t_lab_sampling_plan(_item)` | 5 | M |
| 9 | Reporting & scheduled jobs | `rpt.*`, `sec.t_com_schedule_job`, `intg.t_intg_message_log` | 5-8 | S |
| 10 | Shared DEV server + migration mechanism | - | 0-9 stable | S |
| 11 | Legacy ETL & reconciliation (core modules) | core schemas | 10 | L |

```
0 ─► 1 ─┬─► 2 ─┐
        └─► 3 ─┴─► 4 ─► 5 ─┬─► 6 ─► 7(FG COA)
                           ├─► 7
                           └─► 8
                    5..8 ─► 9 ─► 10 ─► 11
optional (§4): O1..O5 start any time after their dependency is done
```

Phases 2 and 3 can run in parallel; after phase 5, phases 6/7/8 can run in parallel if there is more than one developer.

---

### Phase 0 - Local DB foundation

**Status 2026-11-28: done.**

| Deliverable | Detail | Status |
|---|---|---|
| Clean LocalDB | drop the 58 `LimsApiTests_*` databases (all created 2026-11-18 within one minute, ~0.9 GB) | done - dropped after confirmation, 0 left, `LIMS2` kept |
| `db/lims_v2/` folder | layout of §2 + [README](../../db/lims_v2/README.md); the baseline is read from `docs/new_version/LIMS_V2_Database_Create.sql` (no copy, so it cannot drift) | done |
| `Reset-LimsLocalDb.ps1` | drop `LIMS2` if exists → baseline with `-v DatabaseName="LIMS2"` → functions → views → procedures → seed → optional `-WithTestData` → tests. `sqlcmd -b -I` (QUOTED_IDENTIFIER ON). Refuses any server other than LocalDB (checked). Seed runs after procedures so it can call SPs | done - 2 s |
| `Test-LimsDb.ps1` | runs `tests/**/*.sql`, reports PASS/FAIL per file, exit code 1 on any failure | done |
| Structure check (`tests/00_structure.sql`) | core counts: 40 LIMS + 20 `sec` tables, 20 sequences, 68 FKs; no `nc`/`iqc`/`inv` schema; PK on every table; no system-named constraints; PK_/FK_/DF_/CK_/UX_/IX_ + table-name pattern; FK index rule; audit columns; collation `Thai_CI_AS`, RCSI ON, Query Store ON. Negative test done (a probe table without PK/index/audit produced 7 violations) | done |
| Local connection for platform services | [config/lims2.localdb.env.example](../../db/lims_v2/config/lims2.localdb.env.example): keys to replace in the service `.env` files (Windows authentication, no password). Existing `.env` files are **not** changed - they are switched in phase 1 | done |
| `AllowedSchemas` | `BS-API-Core/ApiCore/appsettings.Development.json` → `dbo, sec, tmt, imp, ams, mst, lab, wf, coa, rpt` (full list, because .NET binds arrays by index). Must be in appsettings: `DotNetEnv.Env.Load()` runs after `CreateBuilder()`, so `.env` cannot set it. `dotnet build` of ApiCore: 0 errors | done |

Findings while building the check (rules adjusted to the design, not to the data):
- **FK indexes**: 37 FKs have no supporting index. The design rule is "index every FK *used for navigation*" (tuning analysis §5.2), not every FK. They are listed as reviewed exceptions in the test (lookups to small masters, workflow-step references served by the filtered queue indexes, and 6 rarely navigated links: refer/retest tests, refer lots, COA lines, inbox, swab plan). A new FK fails the test until it is indexed or added to the list; review the 6 links with phase 5 query plans.
- **Audit columns**: 7 tables are designed without `create_by`/`create_date` (`lab.t_lab_test_measurement`, `wf.t_wf_action_log` with its own `action_by`/`action_date`, `coa.t_coa_certificate_line`, `mst.t_com_running`, `rpt.t_rpt_daily_lab_summary`, `lab.t_lab_mpn_reference`, `lab.t_lab_frequency_counter`) - listed as exceptions.

DoD: `Reset-LimsLocalDb.ps1` rebuilds `LIMS2` from zero in one command with exit code 0; structure check passes. **Met.**

---

### Phase 1 - Security & platform (`sec`)

**Status 2026-11-28: done on LocalDB.** Result of the work:

| Item | Result |
|---|---|
| Platform version | The BS-API-Secure that was in this repo (same as BS-Platform `main`) stores flags as `'YES'`/`'NO'` and could not log in against the WCS `sec` schema of LIMS2 (`bit`). **Replaced by the BS-API-Secure of `auot_sortation_cp_all`** (the version WCS runs, `bit` flags) - decided 2026-11-28. Old copy kept in `_backup/BS-API-Secure_before_sortation_20261128` (git-ignored). `dotnet build` Authentication + ApiGateway: 0 errors |
| Services → LocalDB | `.env` of `BS-API-Secure/Authentication`, `BS-API-Secure/ApiGateway`, `BS-API-Core/ApiCore`: `SERVERDB`, `SERVERDB_SECURITY` = LIMS2 on LocalDB (Windows auth), `DB_SCHEMA=sec`, `DB_PROVIDER=SqlServer`; previous ApiCore `.env` kept in `_backup/` |
| Seed | `seed/010_sec_application.sql` (LIMS row, license placeholder), `020_sec_user_group.sql` (15 core groups), `030_sec_menu.sql` (8 headers + 7 System screens), `040_sec_user_group_menu.sql` (ADMIN all rights, others view on their module headers). Idempotent: a second run leaves `@@DBTS` unchanged |
| License + dev users | `scripts/Set-LimsDevSecurity.ps1` (called by the reset): license fields and passwords must be encrypted with the BS-API-Secure key, so plain SQL cannot bootstrap a database. The script reproduces the platform encryption (key read from the platform source, not copied), issues the license and creates `dev_<group>` for all 15 groups; license key + shared dev password in `db/lims_v2/.local/dev-security.json` (git-ignored, reused across resets). LocalDB only |
| Local gateway | `scripts/New-LimsLocalGatewayConfig.ps1` writes `db/lims_v2/.local/gateway` (ocelot.json with Docker hosts → localhost ports); gateway runs with `--contentRoot` - platform files unchanged |
| Tests | `tests/sec/010_sec_seed.sql`: application, 15 groups, headers/screens consistent, ADMIN full rights, every group sees ≥ 1 header, no orphan permissions, only ADMIN on System, `usp_get_menu_assign` returns a visible header for every group - PASS |
| Verified end to end | Authentication `:5102` + Gateway `:5290` (`dotnet run`): login OK for `dev_admin`, `dev_tester`, `dev_qmr`, `dev_qc_supervisor` (JWT + refresh token), wrong password rejected, `/v1/api/menu` without token → 401; menus per group as seeded (ADMIN 15/15, TESTER 4, QMR 4, QC_SUPERVISOR 6) |
| Combobox | moved to the phase that uses each list (values must come from legacy): `ITEM_CATEGORY`, `EQUIPMENT_TYPE` → phase 2, `PREFIX_LIMIT`, `SAMPLING_TYPE` → phase 4, `DOC_TYPE` → phase 5; platform list `menu_type` with the System screens when the frontend is set up |
| Not done | D1 (`rpt`/`imp`/`noti` platform tables) still open - not needed for login; BS-API-Core not yet started against LIMS2 (phase 2 DoD) |

Findings to raise with the platform team (not changed in LIMS):
- Passwords and license fields are **reversibly encrypted** (AES) with a key hard-coded in `Encryption.cs` (the same string is used as the `sa` password in the root `docker-compose.yml`). Anyone with the source and DB read access can decrypt all passwords. Recommended: one-way hash (PBKDF2/Argon2) for passwords and the key from a secret store.
- After a failed login followed by successful logins, `access_failed_count` of `dev_admin` stayed at 1 although `AuthService` intends to reset it - to investigate.

Original deliverables:

| Deliverable | Detail |
|---|---|
| Application | `sec.t_com_application` row for LIMS |
| User groups (core) | WH_RECEIVER, WH_SUPERVISOR, PROD_RECEIVER, PROD_SUPERVISOR, QC_CENTER, TESTER (per analysis group), REVIEWER, QC_SUPERVISOR, QC_COA, QA_COA, QA_SUPERVISOR, QMR, SW_RECEIVER, SW_SUPERVISOR, ADMIN. **Provisional list**, taken from the roles in design §2.1 / §5.2: the real group-menu matrix lives in `LIMS_NK_Security` on `10.10.60.117`, which is not reachable now (design decision #1). Group codes are kept stable so the later reconciliation only changes menu assignments, not codes. Groups of optional modules (QC_MANAGER, ST_REQUESTER, NC_APPROVER, IQC, INV) are added with those modules |
| Reconciliation hook | when a copy of `LIMS_NK_Security` is available (at the latest in phase 11): map legacy groups → V2 groups, list legacy users with several groups (combined group needed, alignment doc §3), adjust `t_com_user_group_menu` |
| Menus | menu tree skeleton: one parent per core module; screen/step menus are added in the phase of that module (menu code = workflow step code where it is a step screen) |
| Dev users | 1 local user per group for testing (local accounts, passwords set through BS-API-Secure, never in seed files) |
| Combobox groups | `ITEM_CATEGORY`, `PREFIX_LIMIT`, `SAMPLING_TYPE`, `DOC_TYPE`, `EQUIPMENT_TYPE` (values from legacy); `NC_TROUBLE`, `ST_OBJECTIVE` come with their optional modules |
| Resources | resource rule `resource_group = <table/view name>`, `resource_name = <column>`, TH/EN; seed per module phase |

DoD: login through BS-API-Secure against `LIMS2` on LocalDB works (run Authentication + Gateway with `dotnet run`), JWT issued, menu permission SP `sec.usp_get_menu_assign` returns the skeleton menus for each dev group. **Met.**

---

### Phase 2 - Master data (`mst`)

**Status 2026-11-28: done on LocalDB** (values that must come from legacy are provisional - see "Open").

| Item | Result |
|---|---|
| Review / generator | `flow_code` got a CHECK (`RM, PM, JP, JP(FG), BULK, FG`); QC profile flags already in the design. `T(..., temporal=True)` in the generator: hidden `valid_from`/`valid_to`, history `<table>_history` in the same schema, clustered history index renamed to `IX_<history>_period`. Baseline regenerated (40 tables + 3 history) |
| Temporal (D7) | **decided: yes** - `mst.t_mst_item`, `mst.t_mst_item_qc_profile`, `mst.t_mst_location` are system-versioned. Period columns are `HIDDEN`, so `SELECT *` / `OUTPUT INSERTED.*` of DynamicCrudService never return them and grids cannot send them back (verified) |
| Views | `mst.v_mst_item` (item + profile with defaults + base unit + category text, key `item_id`); `mst.v_mst_user_location_scope` (BR-14: mapped locations and their active descendants, one row per user/location, `scope_location_id` = nearest mapping) |
| Running numbers | `mst.usp_mst_running_next @in_vchRunningType, @in_dtAsOf, @out_vchNumber OUTPUT, @out_intRunning OUTPUT`. Definition = `mst.t_com_config` key `RUNNING.<type>` with a mask (`{yyyy} {yy} {MM} {dd}` + one `{0...0}` counter); the reset period follows the mask (day / month / year / never). `UPDATE ... WITH (UPDLOCK, HOLDLOCK) ... OUTPUT` in a transaction; overflow and bad masks raise errors instead of the legacy silent `RIGHT()` truncation |
| Seed | `031_sec_menu_mst.sql` (7 master screens `/master/*`), `050_sec_combobox_mst.sql` (ITEM_TYPE, PARTNER_TYPE, LOCATION_TYPE, FLOW_CODE, RELATION_TYPE, RISK_LEVEL mirror the CHECKs; UOM_CLASS, EQUIPMENT_TYPE), `060_sec_resource.sql` (renamed in phase 3; TH/EN for every visible column of 13 `mst` tables/views - a column without a label stops the seed), `110_mst_uom.sql` (14 units), `120_mst_location.sql` (flow warehouses RM, PM, JP, JP(FG)), `130_mst_config.sql` (`RUNNING.RECEIPT/SAMPLE/SAMPLING_PLAN/CERTIFICATE`). Second run: `@@DBTS` unchanged, no history rows |
| Test data | `testdata/10_mst/010_mst_testdata.sql`: 22 items (RM, PM, BULK, FG, 2 fresh-food RM, 2 FG without bulk link), 10 partners, 14 production locations (SP1/SP2/EX1 -> buildings A/B/D -> lines -> points), 4 packing machines, approved suppliers, bulk -> FG links, profiles + data scope for the dev users |
| DB tests | `tests/mst/010_mst_seed.sql` (screens, combobox = CHECK values, resources complete, every RUNNING mask valid), `020_running_number.sql` (formats, period reset, rollback returns the number, 5 error cases), `021_running_concurrency.ps1` (8 sessions x 50 calls: 400 distinct numbers, no gap), `030_user_location_scope.sql`, `040_temporal_and_crud.sql`; the structure test checks the 3 system-versioned tables. `Test-LimsDb.ps1` also runs `*.ps1` tests; sqlcmd runs with `-f 65001` (Thai labels) |
| Verified end to end | Authentication + ApiCore + Gateway (`dotnet run`): login `dev_admin`; `dynamic/create` on `t_mst_item` (identity, temporal) fills `create_by` and returns no period column; `dynamic/update` writes the old version to `t_mst_item_history`; natural-key `t_mst_item_qc_profile`; sequence key `t_com_attachment`; `dynamic/datagrid` on `v_mst_item`; `dynamic/combobox` FLOW_CODE (6 values); `dynamic/delete` |
| Platform fix (local, not committed) | the sortation `TokenManagement` needs `IDbConnectionFactory`; `BS-API-Core/ApiCore/Program.cs` got the same registration block as the sortation ApiCore (startup failed without it). Other services using `TokenManagement` (Import-Export, Notification, Mobile) need the same check when they are started |

Open (values from legacy, `.117` not reachable): UOM list (legacy `t_lims_uom` 9 rows), warehouse names and the other legacy warehouses, `ITEM_CATEGORY` (legacy `t_wms_item_category` is empty - ask the users), running prefixes (`t_wms_rule PREFIX_*_FOR_RUNNING`, confirm in phases 5/7/8). Group rights on the master screens are provisional (ADMIN full, QC_SUPERVISOR view). The concurrency test hung once (Wait-Process timeout) and did not repeat in 14 runs; it now reports the blocking chain and stops the sessions if it happens again.

Original deliverables:

Tables: `t_mst_uom`, `t_mst_partner`, `t_mst_item`, `t_mst_item_qc_profile`, `t_mst_item_partner`, `t_mst_item_relation`, `t_mst_location`, `t_mst_equipment`, `t_mst_user_profile`, `t_mst_user_location`, `t_com_attachment`, `t_com_config`, `t_com_running`.

| Deliverable | Detail |
|---|---|
| Review | `t_mst_item_qc_profile` flags replace hard-coded legacy rules: `is_fresh_food`, `requires_bulk_link` (F112/F242/F243/F258 → data, decision #5 of the design), `requires_coa`, `requires_analysis`; `t_mst_location.flow_code` replaces `'RM'/'PM'/'JP'/'JP(FG)'` |
| Temporal tables | decide and add `SYSTEM_VERSIONING` on `t_mst_item`, `t_mst_item_qc_profile`, `t_mst_location` (design §10.3; not in the create script today) |
| Views | `mst.v_mst_item` (item + profile + uom for grids/lookups), `mst.v_mst_user_location_scope` (BR-14 scope) |
| Running numbers | `mst.t_com_running` rows + `mst.usp_mst_running_next` (`UPDATE … OUTPUT`, design §6.8) |
| Seed | UOM, location (warehouses/buildings with `flow_code`), config keys |
| Test data | a small realistic set: ~20 items (RM, PM, Bulk, FG, fresh-food, no-bulk-link), ~10 suppliers, locations, user locations for dev users |
| Menus/resources | master screens (one menu per BSDataGrid page) + TH/EN resources for each `mst` table |
| DB tests | running number unique under concurrent calls; scope view returns only mapped locations |

DoD: all master tables editable through `BS-API-Core` `dynamic/*` against LocalDB (insert fills `create_by`, sequence/identity keys work); tests pass.

---

### Phase 3 - Workflow engine (`wf`)

**Status 2026-11-30: done on LocalDB.**

| Item | Result |
|---|---|
| Review / generator | `t_wf_workflow_step.is_system` (moved by the system, no screen); `t_wf_transition.to_step_id` NOT NULL (a final step ends the workflow, `from_step_id` NULL = entry action); `t_wf_action_log.to_step_id` (step after the action as executed, independent of later definition changes). Baseline regenerated (69 FKs) |
| Seed | `210_wf_test_analysis.sql`: `TEST_ANALYSIS` (entity `TEST`) with steps TESTER → REVIEWER → SUPERVISOR → CLOSED and 8 transitions: entry `CREATE` (→ TESTER) and `CREATE_REFER` (→ REVIEWER, refer tests), REVIEWER / SUPERVISOR decisions guarded by `DIFFERENT_USER_PREV_STEP`, every `RECHECK` by `REMARK_REQUIRED`, SUPERVISOR `PASS` / `NOT_PASS` with `requires_esign`. `051_sec_combobox_wf.sql`: registries `WF_ACTION` (10) and `WF_GUARD` (2). `032_sec_menu_wf.sql`: header `Laboratory` + step screens `/lab/test/entry`, `/lab/test/review`, `/lab/test/approve`, System screen `/admin/workflow`. `040` now has screen grants that win over header rights (TESTER / REVIEWER / QC_SUPERVISOR edit only their step screen) |
| Guard name | the plan's `DIFFERENT_USER_FROM_PREVIOUS_STEP` (33 characters) does not fit `sec.t_com_combobox_item.value_member` varchar(30) of the WCS copy → **`DIFFERENT_USER_PREV_STEP`**; registry codes are at most 30 characters |
| Views | `wf.v_wf_definition` (one row per transition with from / to step, screen, guard, e-sign; key `transition_id`), `wf.v_wf_lot_history` (action log by `root_receipt_id` with receipt / lot number, from / to step, user name, e-sign flag; key `action_log_id`) |
| Audit protection | `security/010_app_role.sql` (new reset step after `procedures`): role `lims_app` - schema rights per design section 10.1, no DELETE on `lab` / `coa` / `intg`, `DENY UPDATE, DELETE` on `wf.t_wf_action_log`, no DDL. Servers: DBA adds the app user to the role. On LocalDB the services connect as dbo, so the DENY does not apply there |
| Resources | `060_sec_resource.sql` covers the `wf` tables / views (42 new labels) |
| DB tests | `tests/wf/010_wf_definition.sql` (transitions inside their workflow, entry + final step per workflow, non-final steps can be left / final cannot, every step reachable (breadth-first, not a recursive CTE - that walked every RECHECK path and did not finish), user steps have an active screen a non-admin group may edit, system / final steps have none, codes A-Z 0-9 _, actions / guards registered, exact TEST_ANALYSIS contract); negative probe: a broken workflow gave 11 violations. `020_wf_action_log_security.sql` (user WITHOUT LOGIN in `lims_app`: 11 allowed / denied cases incl. UPDATE / DELETE on the log denied, no DDL). `030_wf_views.sql`. `sec/010` checks the 9 headers by name. Seeds: second run leaves `@@DBTS` unchanged |
| Verified end to end | gateway + ApiCore: `dynamic/datagrid` on `wf.v_wf_definition` returns the 8 TEST_ANALYSIS transitions, `wf.t_wf_workflow_step` and `wf.v_wf_lot_history` readable; menu of `dev_tester` contains `/lab/test/entry` |

Open: the engine itself (permission, scope, guard and e-sign checks, optimistic move + log in one transaction) is LIMS API code (design section 5.3) - not part of the DB phase. Module workflows (`RM_RECEIPT`, `BULK_RECEIPT`, `FG_RECEIPT`, `COA_REVIEW_*`, `SWAB`, `WASTE_WATER`) and their guards come with phases 5-8. Group rights remain provisional until `LIMS_NK_Security` is reconciled.

Original deliverables:

Tables: `t_wf_workflow`, `t_wf_workflow_step`, `t_wf_transition`, `t_wf_action_log`. (`t_wf_step_condition` and `t_wf_approval_task` route work to named approvers, which only NC needs - they come with O2.)

| Deliverable | Detail |
|---|---|
| Seed (engine-wide) | `TEST_ANALYSIS` workflow (TESTER → REVIEWER → SUPERVISOR → closed) with transitions, `requires_esign` and guard codes (`DIFFERENT_USER_PREV_STEP`); the MANAGER step (Special Test only) is added with optional module O1. Module workflows are seeded in their own phase |
| Views | `wf.v_wf_lot_history` (action log by `root_receipt_id`), `wf.v_wf_definition` (admin view of steps + transitions) |
| Audit protection | DB permission design: app login `INSERT/SELECT` only on `wf.t_wf_action_log` (DENY UPDATE/DELETE); script `security/app_logins.sql` (applied on servers, documented for LocalDB) |
| DB tests | every transition points to steps of the same workflow; every non-terminal step has at least one outgoing transition; every step has a `menu_id` that exists in `sec.t_com_menu` |

DoD: workflow definitions are readable through DynamicController; consistency tests pass.

---

### Phase 4 - Lab configuration

**Status 2026-12-07: DB work done on LocalDB; the method catalogue waits for the review with the lab** (DoD item 1).

| Item | Result |
|---|---|
| Spike | The legacy source **is available** at `D:\GitSource\LIMS_AJT_NK` (the risk below did not happen). `tools/lab_method_matrix.py` parses the schema reference (162 core lab tables → 69 legacy methods, 13 framework columns) and reads the lab form control of every method and stage (`WMS_NEW/Lab`, `LabBulk`, `LabFG`, `SwabLab`, `WasteWaterLab` - 143 method-stages): calculated fields in `PreSaveEntityEvent`, the field copied to the test result, formula lines, rounding. Output: `tools/lab_method_matrix.json` + [LIMS_V2_Lab_Method_Catalogue.md](LIMS_V2_Lab_Method_Catalogue.md) (**for review with the lab**). Not found in the source: `chemical_moisture` (uses the LOD control, `IsMoisture`), the sensory checklists (result set on the review screen) and `packing_inspection(_detail)` |
| Methods + parameters | `tools/gen_lab_method_seed.py --stages RM` → `seed/310_lab_test_method.sql` (generated): **41 RM methods, 265 parameters**, `calc_code` = method code where legacy calculates (CHE_MOISTURE shares CHE_LOD), one `is_result` parameter per non-PASSFAIL method, `legacy_method` / `legacy_column` kept for the phase 11 ETL. Not generated: MPN table (reference data) and the 88-column PM packing inspection (own design with the lab). Phase 6 runs the generator with `BULK,FG`, phase 8 with `SWAB_WW` |
| Generator | `t_lab_frequency_rule`: `scope_type` removed (the scope follows the receipt stage), `counter_period` (Y/M/W/D/S) and `applies_to` (ALL / PRODUCTION) added, table CHECKs for `n_every` / `counter_period`; `t_lab_frequency_counter.period_type` = char(1) with CHECK; `t_lab_spec`: **unique** filtered index `UX_t_lab_spec_current` (one current version per item / stage / partner / method; replaces `IX_t_lab_spec_current`), CHECKs `effective_to >= effective_from` and `limit_min <= limit_max`; `legacy_method` / `legacy_column` on method / parameter. The generator now writes the table-level `checks` it already accepted |
| Frequency rules | `seed/320_lab_frequency_rule.sql`: the 11 legacy codes with period, counter period, production-only flag and refer behaviour (BR-01 / BR-02) |
| Function | `lab.fn_lab_period_key(@period, @date)` - inline TVF; W = .NET `GetWeekOfYear(FirstDay, Monday)` (week 1 starts 1 January, weeks start Monday), independent of `DATEFIRST` / language |
| Spec versioning | `lab.usp_lab_spec_crud` (enhanced SP contract: `@in_vchOperation`, paging, `@in_vchSortModel`, `@in_vchFilterModel`, `@Data`, the 3 outputs). UPDATE closes the current version (only `effective_to` / `update_*` change) and inserts version + 1; no business change = no version; key columns cannot change; DELETE = deactivate; 10 refusal codes 50100-50139 returned in `@out_intErrorCode` / `@out_vchMessage`. Filters / sorts accept the MUI shape **and** the PascalCase shape BS-API-Core forwards (quick filter as one string); column names only from `lab.v_lab_spec`, values as parameters. `lims_app` has `DENY INSERT, UPDATE` on `lab.t_lab_spec` - versions are written only by the procedure |
| Views | `lab.v_lab_spec` (all versions + `is_current`), `lab.v_lab_spec_current`, `lab.v_lab_test_form` (method + parameters in form order) |
| Seed / screens | `033_sec_menu_lab.sql` (Test Methods, Specifications, Frequency Rules, MPN Table under Lab Configuration; QC_SUPERVISOR edits specifications), `052_sec_combobox_lab.sql` (ANALYSIS_GROUP, RESULT_TYPE, PARAMETER_DATA_TYPE, SPEC_STAGE, FREQUENCY_PERIOD mirror CHECKs; PREFIX_LIMIT and SAMPLING_TYPE), resources for 7 lab tables / views |
| Test data | `testdata/30_lab/010_lab_specs.sql`: 15 specs for the RM test items created through the procedure (+ one change → version 2). Test data folders are numbered by module order (`10_mst`, `30_lab`) |
| DB tests | `tests/lab/010_lab_seed.sql` (frequency contract, method / parameter rules, MIC_TPC codes used by `v_lab_form_mic_tpc`, combobox = CHECK, screens, resources), `020_period_key.ps1` (**7,670 days 2015-2035 × 5 period types equal to .NET**, invariant and th-TH ThaiBuddhist calendars, under `DATEFIRST 3` + Thai language), `030_spec_versioning.sql` (versions, immutability by hash, refusals, partner key, re-insert after delete = v3, unique current, SELECT paging / sort / filter in both shapes, injection ignored, `lims_app` cannot write directly but can use the procedure), `040_lab_views.sql`. All 14 test files pass; seeds + test data idempotent (`@@DBTS` unchanged) |
| Verified end to end | gateway + ApiCore as `dev_qc_supervisor`: `dynamic/enhanced-procedure` SELECT with grid sort / filter, UPDATE → version 3 (v2 closed), UPDATE of a closed version → `success = false` with the SP message; `dynamic/datagrid` on `lab.v_lab_test_form` |

Open: (1) **review the catalogue with the lab** - method codes and names, result type of micro counts (NUMERIC + qualifier vs legacy text), which field is the result (e.g. legacy pH uses `ph_value_1`), the packing inspection design; (2) the calculations themselves are API code: the catalogue lists the legacy formula of each `calc_code` (e.g. TPC: 25-colony rule, rounding to 2 significant digits); (3) MPN reference values: legacy `t_lims_lab_microbio_mpn_standard` (64 rows) is on `.117` - load it when reachable (ETL or seed); (4) PREFIX_LIMIT values are provisional (legacy data table); (5) units of parameters are only set for % / ppm results.

Original deliverables:

Tables: `t_lab_test_method`, `t_lab_test_parameter`, `t_lab_mpn_reference`, `t_lab_frequency_rule`, `t_lab_frequency_counter` (structure only), `t_lab_spec`, `t_lab_sampling_plan`, `t_lab_sampling_plan_item`.

| Deliverable | Detail |
|---|---|
| **Spike first (3-5 days)** | [LIMS_NK_Schema_Reference.md](LIMS_NK_Schema_Reference.md) holds column lists for 230 legacy lab tables. **Core scope = 162 tables** (`t_lims_lab_*` 44, `t_lims_bulk_lab_*` 42, `t_lims_fg_lab_*` 46, `t_sw_lab_*` 30) → **69 distinct method names** once the stage prefix is removed. The other 68 tables (`t_st_lab_*` 27, `t_st_sw_lab_*` 30 for Special Test; `t_host_lims_lab_*` 11 for LabX) belong to optional modules and add only 4 new method names. The spike: (1) parse the reference into a method × stage × column matrix; (2) list where copies of the same method differ in columns (e.g. `sensory_checklist_cook_do` exists only for FG); (3) find the calculation of each method in the legacy source (`LIMS_AJT_NK/WMS_NEW.Access` - **not in this repository**) to define `calc_code`; (4) prototype the seed for 5 methods (1 micro CFU, 1 micro MPN, 1 chemical, 1 sensory, 1 swab). Output: method catalogue + re-estimate of this phase |
| Test methods + parameters | after the spike: generate seed from the method matrix with a script in `tools/` (method code, parameter code, data type, unit, `calc_code`); start with the methods used by RM, extend per module (Bulk/FG in phase 6, Swab/WW in phase 8) |
| Frequency rules | seed BR-01 codes: `1/L`, `1/1L`, `1/M (Com)`, `1/Y`, `1/M`, `1/W`, `1/L*`, `1/D`, `1/5L`, `1/10L`, `1/30L` with period type and refer behaviour |
| MPN reference | seed from legacy MPN table |
| Spec versioning | `lab.usp_lab_spec_crud` (enhanced SP contract: `@in_vchOperation`, `@in_vchUserId` …) - an UPDATE closes the current version and inserts a new one (BR-11); DELETE = deactivate |
| Functions | `lab.fn_lab_period_key` (Y/M/W/D/S; week = .NET `FirstDay, Monday`, not ISO - design decision #3) |
| Views | `lab.v_lab_spec_current` (active version per item/partner/method), `lab.v_lab_test_form` (method + parameters for the result form) |
| DB tests | `fn_lab_period_key` against a table of legacy dates (year/week boundaries); spec update keeps old version immutable; one active version per key |

DoD: method catalogue from the spike reviewed with the lab; RM methods seeded with `calc_code`; specs for the test items can be created/edited through SP mode; period-key tests match legacy week numbers.

Risk: access to the legacy source code is needed for `calc_code` - if it is not available, calculations must be re-specified with the lab team (adds time). **Resolved 2026-12-07: the source is on the development machine (`D:\GitSource\LIMS_AJT_NK`).**

---

### Phase 5 - RM / PM inbound QC (reference flow)

**Status 2026-12-07: DB work done on LocalDB** - DoD met (lot life-cycle replay, tests, queue plans and timing on 10 k lots).

| Item | Result |
|---|---|
| Workflows | `seed/220_wf_rm_receipt.sql`: `RM_RECEIPT` (WH_RECEIVE → WH_SUPERVISOR → QC_CENTER → IN_LAB (system) → QMR → RELEASED / QUARANTINED, DELETE → DELETED; `SUBMIT_DIRECT` to QMR for items without QC; QMR `RECHECK_ANALYSIS` / `RECHECK_COA` back to IN_LAB), `COA_REVIEW_QC`, `COA_REVIEW_QA`. New guards `REMARK_IF_FLAGGED`, `NO_QC_REQUIRED`, `REFER_LOT_RECEIVED` (BR-03), `RESULTS_COMPLETE`; e-sign on QMR and supervisor COA decisions. 10 screens under RM / PM Inbound QC (`034_sec_menu_rm.sql`), each step group edits only its step screen |
| Frequency counter | `lab.fn_lab_receipt_periods` (scope + Y/M/W/S/D keys of a receipt), `lab.usp_lab_frequency_register` (design section 6.2: `UPDLOCK, HOLDLOCK`, same-day tie-break on lot number, frozen once received, `seq_in_year`, idempotent), `lab.usp_lab_frequency_unregister` (delete: count - 1, next first lot chosen again, empty counter removed), `lab.usp_lab_frequency_mark_received` (QC Center receive), `lab.fn_lab_frequency_state` (is_first / first lot / first_received / lot_count per period - the data BR-01/02/03 read, one seek per period) |
| Roll-up | `lab.usp_lab_rollup_receipt`: **recounts** the receipt's tests (one seek on `IX_t_lab_test_receipt`, tests superseded by a retest do not count) and COA reviews instead of adding deltas (design section 6.4) - the counters cannot drift; OUTPUT = what the C# QMR decider reads + `results_complete` |
| Views | base views `v_lab_receipt_history`, `v_lab_test`, `v_lab_document_review`; queues `v_lab_queue_wh_receive`, `_wh_supervisor`, `_qc_center`, `_qmr`, `_tester`, `_reviewer`, `_supervisor`, `_coa_review`; `v_lab_lot_trace`. The queue views start from the step row (literal workflow / step codes) and **FORCESEEK into the filtered queue index**: with the step known only through a join, the optimizer scanned `t_lab_test` for the page query (1,177 reads, ~40 ms) - found by the plan test, now an index seek |
| Index change | `IX_t_lab_test_queue` key = (`current_step_id`, `due_date`, `create_date`) = the queue's sort order, so a page reads 50 rows instead of looking up every open test |
| Scoped queues (D3) | **decided: enhanced SP mode** - `lab.usp_lab_queue_get @in_vchQueue`: the view, step filter and scope flag come from a table in the procedure. BR-14 as legacy applies it: **only the warehouse queues are scoped** (receiver / supervisor see their mapped warehouses; no mapping = nothing), lab queues are not; ADMIN sees all. The scope is materialized in a temp table - an `@all = 1 OR location_id IN (scope view)` predicate cost ~0.5 s on 10 k lots |
| Shared grid helper | `mst.usp_com_grid_build` (filter / sort → SQL with column names of the object only and values as parameters, both JSON shapes); `lab.usp_lab_spec_crud` now uses it as well |
| Test data | `testdata/40_rm/010_rm_lots.sql`: 8 demo lots, one or more in every RM_RECEIPT step, created like the API would (running number, CREATE log, counters, QC Center sample + tests from the current specs, COA review, roll-up) |
| Volume data | `volume/010_volume_rm.sql` (`Reset-LimsLocalDb.ps1 -WithVolumeData`): 10,000 lots over 2024-2026, 58 k tests, 5 k COA reviews, 5 % open, all registered in the counters. Not part of a normal reset |
| DB tests | `tests/rm/010_rm_workflow.sql` (exact contracts), `020_frequency_counter.sql` (first lot per Y/M/W/S/D incl. tie-break and freeze, scopes, seq_in_year, BR-03 data, unregister incl. a received first lot, idempotency), `021_frequency_concurrency.ps1` (6 sessions × 20 receipts: no lost count, seq 1..120 unique, one first), `030_rollup.sql` (8 steps incl. retest and QC/QA COA), `040_queues.sql` (only open work per step; scope: mapped / ADMIN / unmapped, lab queues unscoped), `050_rm_lifecycle.sql` (**DoD replay**: 17 actions, each a defined transition; final statuses; queues empty; counters; lot trace; outbox), `060_queue_plans.ps1` (actual plans of page **and** count use the filtered index; page + count ≤ 50 ms for views and for the procedure as ADMIN and as a scoped user: max 16.7 ms on 10 k lots; SKIP without volume data). `Test-LimsDb.ps1`: exit code 2 = SKIP |

Open: (1) the C# parts stay with the API phase - test plan (BR-01/02 which specs apply, design section 6.3), QMR auto decision (BR-05), guards, the transition engine; (2) the warehouse scope of production / swab queues comes with phases 6 / 8; (3) `mst/021_running_concurrency.ps1` hung twice in ~10 full runs right after a rebuild (one sqlcmd client process did not finish, the server showed no request) - not reproduced since `-l 30` and the diagnostics (session progress, connected sessions) were added; (4) `seq_in_year` of later lots is not renumbered when a lot is deleted (as legacy).

Original deliverables:

Tables: `lab.t_lab_receipt`, `t_lab_sample`, `t_lab_sample_part`, `t_lab_document_review`, `t_lab_test`, `t_lab_test_run`, `t_lab_test_measurement`, `t_lab_frequency_counter`; `intg.t_intg_inbox`, `t_intg_outbox`; `wf.t_wf_action_log`.

| Deliverable | Detail |
|---|---|
| Workflows | seed `RM_RECEIPT` (WH_RECEIVE → WH_SUPERVISOR → QC_CENTER → IN_LAB → QMR → RELEASED/QUARANTINED), `COA_REVIEW_QC`, `COA_REVIEW_QA` + step menus |
| Frequency counter | `lab.usp_lab_frequency_register` (design §6.2: `UPDLOCK, HOLDLOCK`, first-lot tie-break, `seq_in_year`) called inside receipt create; `lab.usp_lab_frequency_unregister` for delete |
| Roll-up | `lab.usp_lab_rollup_receipt` (design §6.4 `UPDATE … OUTPUT`) - the BR-05 decision itself stays in C# (`QmrDecider`), the SP only maintains counters/statuses |
| Queue views (predicate inside the view, design alignment §2.3) | `lab.v_lab_queue_wh_receive`, `v_lab_queue_wh_supervisor`, `v_lab_queue_qc_center`, `v_lab_queue_tester`, `v_lab_queue_reviewer`, `v_lab_queue_supervisor`, `v_lab_queue_coa_review`, `v_lab_queue_qmr`, `v_lab_receipt_history`, `v_lab_lot_trace` |
| Scoped queue SP | `lab.usp_lab_queue_get` (enhanced SP mode, `@in_vchUserId` → `v_mst_user_location_scope`, step code parameter) - decision D3 |
| Index check | each queue view uses its filtered index (`IX_t_lab_test_queue`, `IX_t_lab_receipt_queue`, `IX_t_lab_document_review_queue`, `IX_t_lab_receipt_qmr_ready`) - verify with actual execution plans on test data |
| Test data | generator script for ~10 k receipts / 60 k tests over 3 years to test plans and frequency behaviour at realistic volume |
| DB tests | counter behaviour that feeds BR-01/02: first lot per period (Y/M/W/D/S) incl. same-day tie-break on lot number, `seq_in_year` for every n-th lot, "first" frozen once that lot is QC-received; BR-03 guard data (an unreceived first lot is detectable with one PK lookup); concurrent register of the same scope (no duplicate "first"); roll-up correctness after submit/recheck; queue views return only open work |
| Not DB tests | which specs apply to a lot (BR-01/02 test plan, design §6.3) and the QMR auto decision (BR-05) are pure C# functions - they are tested later in `Lims.Domain.Tests`, not here |
| Menus/resources | RM screens + TH/EN resources for all `lab` tables and queue views |

DoD: the data side of an RM lot life-cycle can be replayed with SQL scripts (insert receipt → register counters → sample → **tests inserted directly by the script**, standing in for the C# test plan → runs → roll-up → action log); all tests pass; every queue view uses its filtered index (actual execution plan) and meets the provisional DB target in §3 "Estimates and targets" on the generated volume.

Without optional module O5 (LabX), instrument results are entered manually in the lab result form (decision D9).

Follow-on (not DB): `bs_lims_api` commands for receiving, sampling (test plan in C#), lab runs, QMR; Ocelot routes; RM screens.

---

### Phase 6 - Bulk / IP + process control, FG + FG→WMS

**Status 2026-12-07: DB work done on LocalDB** - DoD met (Bulk and FG life-cycle replay, outbox with idempotency keys, tests, queue plans and timing on 14 k lots).

| Item | Result |
|---|---|
| Workflows | `seed/230_wf_production.sql`: `BULK_RECEIPT`, `FG_RECEIPT` (PROD_RECEIVE → PROD_SUPERVISOR → QC_CENTER → IN_LAB (system) → QMR → RELEASED / QUARANTINED, DELETE → DELETED; supervisor `RECHECK` back to PROD_RECEIVE (BR-07); QMR `RECHECK_ANALYSIS` back to IN_LAB), `PROCESS_CONTROL` (CREATE → PC_TEST → SUBMIT → PC_APPROVAL → PASS / NOT_PASS → CLOSED with `DIFFERENT_USER_PREV_STEP`, RECHECK → PC_TEST). New guards `FG_RECEIVE_VALID` (FG submit: QR, duplicate rule, bulk link) and `PROCESS_CONTROL_READY` (supervisor submit: process-control tests created, BR-09). 12 screens under Bulk / FG (`035_sec_menu_bulk_fg.sql`) |
| Method catalogue | `seed/310_lab_test_method.sql` regenerated with `--stages=RM,BULK,FG`: 45 methods, 298 parameters |
| FG duplicate (BR-08) | computed `receive_year` (persisted) + `UX_t_lab_receipt_fg_duplicate` = item + warehouse + lot + machine + shift + year, FG only, deleted lots excluded. **Legacy does not enforce it**: its check compares `item_master_id` with `wh_item_master_id`, so it never finds a duplicate. V2 follows the design - to confirm with the users (open item 1) |
| Bulk link | `lab.fn_lab_fg_bulk_lot` (FG item + warehouse + bulk lot → bulk receipt over `t_mst_item_relation` BULK_FG; not required when the QC profile says so or the warehouse flow is `JP(FG)`) |
| Counters | production scope `L:{item}:{location}:{line}`, period D by mfg date (phase-5 functions); `seq_in_year` drives 1/5L, 1/10L, 1/30L |
| Barcode | `seed/070_sec_barcode_fg.sql`: tag function `LIMS_FG_QR`, the 12 legacy QR tags in legacy order (inbound order, warehouse, line, item, lot, mfg / expiry date `dd/MM/yyyy`, amount, analysis, packing machine, bulk lot, shift) |
| Views | 10 queue views (`views/lab/200`-`290`: bulk / FG prod receive, prod supervisor, QC Center, QMR; PC test, PC approval), generated by `docs/new_version/tools/gen_lab_queue_views.py`; `lab.v_lab_pc_spec_missing` (BR-09 data check: flagged items without a current PC spec); `intg.v_intg_outbox_admin` |
| Queue SP | `lab.usp_lab_queue_get`: 10 new queues; production and process-control queues scoped by location like the warehouse queues, QC Center / QMR queues not |
| Outbox | `idempotency_key` NOT NULL + unique index; `intg.usp_intg_outbox_enqueue` (event type registered in combobox `OUTBOX_EVENT`, payload must be JSON, a second call with the same key returns the existing row, race-safe); `intg.fn_intg_fg_to_wms_payload` (the fields legacy sends to WMS). The RM life-cycle test now enqueues through the SP as well |
| Test data | `testdata/50_prod/010_prod_process_control.sql` (5 demo PC methods of group PROCESS with one text result parameter, PC specs for the flagged items - the shape the phase-11 ETL of legacy `t_lims_process_control` will load), `020_prod_lots.sql` (6 Bulk / FG lots across the steps, FG lots linked to their bulk lot, open PC tests, one outbox row) |
| Volume data | `volume/020_volume_bulk_fg.sql`: 2,000 Bulk + 2,000 FG lots over 2024-2026, lab and PC tests, 5 % open, registered in the counters |
| DB tests | `tests/prod/010_prod_workflow.sql` (contracts, QR format, PC master data), `020_fg_rules.sql` (duplicate per year, bulk link, production counters and 1/5L, PC data check), `030_outbox.sql` (idempotency, refusals, payload), `040_prod_queues.sql` (open work per step, scope), `050_bulk_fg_lifecycle.sql` (**DoD replay**: Bulk 13 actions, FG packed from it, each a defined transition; final states; counters; outbox LOT_RELEASED + FG_TO_WMS, enqueued twice = one row). `rm/060_queue_plans.ps1` now covers 18 queues: every page and count plan uses the filtered index; the new queues ≤ 10.2 ms (target 50 ms) |
| Gateway check | `usp_lab_queue_get` through the gateway: `dev_prod_receiver` sees only its warehouse's lots and PC tests, ADMIN all, QC Center / QMR unscoped; `intg.v_intg_outbox_admin` and `lab.v_lab_pc_spec_missing` through `dynamic/datagrid` (needs `intg` in `AllowedSchemas`) |
| Fixed on the way | (a) the RM and Bulk / FG life-cycle tests collected findings in a temp table that the final ROLLBACK emptied - they could not fail; findings now survive the rollback (and the Bulk test found a wrong expectation); (b) `mst.usp_com_grid_build` ignored the grid operators `doesNotContain` / `doesNotEqual` (unfiltered rows under an active filter): both supported now, an unknown operator is refused (50203) |

Open: (1) FG duplicate rule (above) - confirm with the users; (2) process-control roles are provisional (PROD_RECEIVER enters, PROD_SUPERVISOR approves); (3) the real process controls come from the ETL of legacy `t_lims_process_control` (176 rows, phase 11); (4) C# with the API phase: guards `FG_RECEIVE_VALID` / `PROCESS_CONTROL_READY`, creating the PC tests (BR-09), the outbox dispatcher to WMS; (5) the roll-up counts PC tests in `tests_total`, so results are complete only once process control is closed (intended); (6) platform: the gateway allows 5 logins per second, and Ocelot answers a burst with 500 (`ArgumentOutOfRangeException` in its rate limiter) instead of 429; (7) the concurrency-test hang of phase 5 did not recur in the last 10 full runs.

Original deliverables:

| Deliverable | Detail |
|---|---|
| Workflows | `BULK_RECEIPT`, `FG_RECEIPT` (PROD_RECEIVE → PROD_SUPERVISOR → QC_CENTER → IN_LAB → QMR → RELEASED), `PROCESS_CONTROL` (PC_TEST → PC_APPROVAL) |
| Stage data | `stage_code` BULK / FG in the same `lab` tables; scope key `L:{item}:{location}:{line}`; period `D` by mfg date |
| Constraints | `UX_t_lab_receipt_fg_duplicate` (BR-08: lot + warehouse + item + machine + shift + year, already in the baseline) - add DB tests for it; bulk link validation data (`t_mst_item_relation`) |
| Barcode | `sec.t_com_barcode_format` seed for FG QR (BR-08) |
| Views | queue views per new step (or `stage_code` column in the phase-5 views - prefer one view per screen) |
| Outbox | event types `LOT_RELEASED`, `LOT_QUARANTINED`, `FG_TO_WMS`; view `intg.v_intg_outbox_admin` |
| DB tests | FG duplicate rule, every item flagged as process-control has an active process-control spec (BR-09 data check - creating the tests is C#), `seq_in_year` for `1/5L`/`1/10L`/`1/30L` on Bulk/FG scopes |

DoD: Bulk and FG lot life-cycles simulated by SQL scripts; outbox rows created with idempotency key.

---

### Phase 7 - Customer COA

**Status 2026-12-18: DB work done on LocalDB** - DoD met (a certificate for a released lot is built from its closed tests, moved through the workflow by SQL replay and read by the print view; immutable after approval for every writer). Full reset with test and volume data: all 31 test files pass (109 s).

| Item | Result |
|---|---|
| Tables (generator) | `t_coa_template.report_code` (Jasper report of the template; legacy COA formats 1-8); `t_coa_template_item.line_type` PRODUCT (the item a template serves + printed product name) / EXTRA (fixed or typed lines) with `spec_text`, `unit_text`; `t_coa_certificate`: `product_name`, `mfg_date`, `expiry_date`, `remark`, filtered index `IX_t_coa_certificate_queue`; `t_coa_certificate_line`: `line_source` TEST / REFER / EXTRA, `test_method_id`, `unit_text`. `mst.t_mst_item_qc_profile.coa_format_code` = default template of the item |
| Workflow | `seed/240_wf_customer_coa.sql`: `CUSTOMER_COA` (entity CERTIFICATE): CREATE → COA_CREATE; SUBMIT → COA_REVIEW (guard `COA_LINES_COMPLETE`); APPROVE → COA_APPROVE → APPROVE (e-sign) → APPROVED, both with `DIFFERENT_USER_PREV_STEP`; RECHECK back to COA_CREATE; REJECT → CANCELLED; DELETE (remark) → CANCELLED. New action `REJECT`, guard `COA_LINES_COMPLETE`. Status set by the API: DRAFT → REVIEW → (RECHECK) → APPROVED / CANCELLED |
| Roles / menus | `036_sec_menu_coa.sql`: 5 screens under Customer COA (create, review, approve, history, template). New group `COA_ISSUER` creates; QA_SUPERVISOR reviews and keeps templates; QMR approves - provisional |
| Lines | `coa.usp_coa_certificate_build` (re-runnable, keeps typed EXTRA results): **TEST** = the lot's closed tests whose spec has `coa_display = 1`, one per method (retests replace the test they repeat; a REFER test without its own result shows the referenced result, BR-02); **REFER** = `1/5L`, `1/10L`, `1/30L` specs with no test on this lot take the result of the latest earlier lot of the same item + stage + location + line + receive year with a closed test (none = no result, SUBMIT blocked); **EXTRA** = template lines for every item or this item. Text helpers `lab.fn_lab_number_text`, `fn_lab_spec_limit_text`, `fn_lab_result_text` (inline-able scalar UDFs); a test result `PASS` is printed as `Pass` like legacy |
| Procedures | `coa.usp_coa_certificate_create` (lot released, template active and listing the item, number `RUNNING.CERTIFICATE` `COA{yyyy}{MM}{0000}`, header from the lot and template), `usp_coa_certificate_line_set` (typed EXTRA results, DRAFT / RECHECK only), `usp_coa_certificate_crud` (enhanced SP contract for the screens: SELECT / INSERT / UPDATE of the printed header while DRAFT / RECHECK, template change rebuilds the lines, DELETE refused); `coa.fn_coa_certificate_check` (readiness: released lot, lines, missing results) |
| Immutability | `triggers/coa`: `TR_t_coa_certificate_immutable` (no delete; no change once APPROVED / CANCELLED; printed header frozen in REVIEW), `TR_t_coa_certificate_line_immutable` (lines change only while DRAFT / RECHECK). Triggers, not only permissions, because they also stop `dbo` and the owner-chained SPs. `lims_app`: no INSERT / UPDATE on lines (SPs only), no DELETE on `coa` |
| Views | `coa.v_coa_certificate`, `v_coa_certificate_line`, `v_coa_certificate_print` (lines + header + reviewer and approver from the action log, approver name, e-sign attachment - data source for Jasper, D4), `v_coa_lot_candidate` (released lots with a template, default template, certificates issued), `v_coa_template_item`, queues `v_coa_queue_create` / `_review` / `_approve` (served by `lab.usp_lab_queue_get`, unscoped) |
| Test data | production specs now carry COA display / sequence / limit text and the demo lots in-spec results; `testdata/60_coa/010_coa_demo.sql`: templates FMT1 / FMT2 (customer), 3 certificates on lot B2612011 (APPROVED, REVIEW, DRAFT with one typed line empty) |
| DB tests | `tests/coa/010_coa_workflow.sql` (transition contract, screens and grants, queues, objects, triggers, DENY, running number, text helpers), `020_certificate_build.sql` (exact lines for TEST / retest / REFER / EXTRA, readiness, rebuild keeps typed results, 9 refusals), `030_certificate_immutable.sql` (16 trigger cases, snapshot after approval, `lims_app` permissions), `040_coa_lifecycle.sql` (**DoD replay**: create → submit → recheck → submit → approve → approve with e-sign, queues per step, print view values, action log; reject → CANCELLED), `050_certificate_crud.sql` (enhanced SP: insert, select, partial update, template change, refusals keep the caller's transaction). A wrong expected result (mutation check) makes 020 fail |
| Gateway check | queues COA_CREATE / REVIEW / APPROVE through `usp_lab_queue_get` per role, print view / lot candidates / lines through `dynamic/datagrid`, template through dynamic create / update, `usp_coa_certificate_crud` through `dynamic/enhanced-procedure` (select, insert with lines built, update DRAFT, APPROVED refused with 50741) |
| Structure check | `00_structure`: trigger rule (`TR_<table>_<purpose>`, AFTER only, none on `sec`), FK expectations updated (a stale exception removed) |

Open: (1) **dynamic CRUD cannot write a table with a trigger**: BS-API-Core `DynamicCrudService` uses `OUTPUT INSERTED.*` without `INTO`, which SQL Server refuses on such tables - certificate headers go through `coa.usp_coa_certificate_crud`, lines through `usp_coa_certificate_line_set`, status through the LIMS API (a platform change to `OUTPUT ... INTO @t` would lift it); (2) REFER rule (latest earlier lot with a closed test in the same item + stage + location + line + year) differs from the legacy lot-sequence heuristic - confirm with QA; (3) REJECT cancels the certificate (legacy deleted it); (4) a certificate needs a released lot (legacy did not check); (5) one line per method: with several tests the closed one, then the latest; (6) report mapping of legacy COA formats 1-8 to `report_code`, QMR signature as e-sign attachment - with the report phase; (7) COA roles are provisional (`COA_ISSUER`); (8) no COA volume data / queue-plan check (low volume: a few certificates per day); (9) C# with the API phase: guard `COA_LINES_COMPLETE` (= `coa.fn_coa_certificate_check.is_complete`), status per action, calling the create / build SPs.

Original deliverables:

| Deliverable | Detail |
|---|---|
| Workflow | `CUSTOMER_COA` (create → review → approve, e-sign on approve) |
| Views | `coa.v_coa_queue_review`, `v_coa_queue_approve`, `coa.v_coa_certificate_print` (data source for Jasper / DinkToPdf - decision D4) |
| Platform tables | `rpt.t_com_config_report`, `rpt.t_com_config_report_filter` if Report Manager is used (decision D1) |
| DB tests | certificate lines take results from closed tests of the lot only; certificate is immutable after approve |

DoD: certificate for a released RM/FG lot can be built and read by the print view.

---

### Phase 8 - Swab, Waste water

Tables: `lab` core tables (stage `SWAB`, `WW`) + `lab.t_lab_sampling_plan`, `t_lab_sampling_plan_item`.

| Deliverable | Detail |
|---|---|
| Workflows | `SWAB` (PLAN → RECEIVE → RECEIVE_SUPERVISOR → tests → closed), `WASTE_WATER` (REQUEST → RECEIVE → RECEIVE_SUPERVISOR → RECEIVE_QC → tests → closed) |
| Swab plan | `lab.usp_lab_sampling_plan_generate` (creates receipts/samples from `t_lab_sampling_plan(_item)` for a period) |
| Scope | building scope for SW users (BR-14) through `t_mst_user_location` |
| Views | plan/receive queues per workflow, swab and waste-water result views |
| DB tests | plan generation is idempotent per period; waste-water request follows its workflow (no step skipped) |

DoD: one swab plan run and one waste-water request simulated end-to-end by SQL scripts.

---

### Phase 9 - Reporting & scheduled jobs

| Deliverable | Detail |
|---|---|
| Scheduled jobs | `sec.t_com_schedule_job` seed for core workers: WmsInbound, OutboxDispatcher, EmailDispatcher (approval notifications), DashboardRefresher, Housekeeping. LabxIngest, InstrumentMapping and Ocr are added with optional module O5 |
| Message log | `intg.t_intg_message_log` retention job definition (WMS traffic) |
| Dashboards | `rpt.usp_rpt_daily_lab_summary_refresh` (last 3 days + nightly full) → `rpt.t_rpt_daily_lab_summary`; dashboard views for the core modules |
| Report compatibility | `lab.v_lab_form_*` views only for RDL reports that must survive the transition |

DoD: dashboard refresh SP meets the provisional DB target in §3 "Estimates and targets" on generated volume; job claim (`UPDATE … WHERE status <> 'RUNNING'`) tested for double start.

---

### Phase 10 - Shared DEV server + migration mechanism

When phases 0-5 are stable (earliest point the API team needs a shared DB):

| Deliverable | Detail |
|---|---|
| Baseline freeze | tag the generated create script as baseline `V1.0`; from then on table changes are **migration scripts** (`migrations/V1_0_001__<what>.sql`), the generator is kept in sync. Optional modules later arrive as migrations on top of this baseline |
| Tool | DbUp (console in the LIMS solution, journal table `dbo.SchemaVersions`) or EF Core migration bundle - decision D5 |
| Server | create `LIMS2` on the agreed DEV server; app SQL login with the least-privilege grants of phase 3 |
| Docker | `bs_lims_api` and platform services connect to the DEV server (LocalDB stays for personal work) |

DoD: an empty server database reaches the current version with one migration run; re-run is a no-op.

---

### Phase 11 - Legacy ETL & reconciliation (core modules)

Order (design §14.2, core part): masters → specs (versions from distinct snapshots on tests) → receipts (RM/PM, Bulk, FG, Swab, WW) → samples/parts → tests → runs/measurements → action log (legacy strings → step/action codes) → customer COA → attachments. Source = a **restored copy** of `LIMS_NK` (legacy stays read-only for migrated modules); `legacy_id` keeps traceability; counters and roll-ups recomputed after load. Legacy data of optional modules (Special Test, NC, IQC, Reserve sample) is migrated together with each optional module.

Reconcile: counts per stage/year, PASS/NOT PASS per year, 100 random lots end-to-end, BR-05 recomputed decision = legacy QMR decision.

Security: finish the phase 1 reconciliation hook (legacy `LIMS_NK_Security` group-menu matrix → V2 groups and menus) if it was not done earlier; users are created without password copy (AD or reset).

Prerequisite: decision #1 of the design (is `10.10.60.117` production?) answered and extraction re-run on production.

---

## 4. Optional modules (future)

Not scheduled. **Their tables are not created at start.** The table design stays in the generator (`TABLE_MODULE` in [tools/gen_lims_v2_ddl.py](tools/gen_lims_v2_ddl.py)) so it is not lost, and no core table references them. When the business asks for a module:

1. `python .\tools\gen_lims_v2_ddl.py .\tools\sec_schema_from_WCS.sql <out.sql> <out.md> --with Ox` (add the modules already in production too, e.g. `--with O2,O3`).
2. Diff the output against the current create script → write the migration (`CREATE SCHEMA`, `CREATE SEQUENCE`, `CREATE TABLE`, FKs, indexes, `ALTER TABLE … ADD` for extra core columns, `DROP`/re-`ADD` of the widened CHECK constraints) on top of the frozen baseline (phase 10). Before phase 10 on LocalDB, just rebuild with the new create script.
3. Then the module's seed, views, SPs, menus, resources and tests as listed below.

Until a module is built, **the legacy LIMS screens for it stay in use** (design §14.5: legacy and V2 coexist per module).

| # | Module | Tables / core changes created with the module | DB work when started | Depends on | Size |
|---|---|---|---|---|:-:|
| O1 | Special Test | `lab.t_lab_special_request(_item)`; core changes: column `lab.t_lab_receipt.special_request_item_id`, stage `'ST'` in `CK_t_lab_receipt_stage_code` and `CK_t_lab_spec_stage_code` | `ST_REQUEST` workflow (REQUEST → REQUEST_SUPERVISOR → ST_RECEIVE → ST_RECEIVE_SUPERVISOR → tests with MANAGER → REPORT); MANAGER step on `TEST_ANALYSIS`; groups QC_MANAGER, ST_REQUESTER; combobox `ST_OBJECTIVE`; methods from `t_st_lab_*` / `t_st_sw_lab_*` (57 legacy tables); queues, `lab.v_lab_special_report`; `request_status` CHECK tests (L-17); ETL of `t_st_*` | 5 | M |
| O2 | NC (non-conformance) | schema `nc`: `t_nc_document`, `_document_item`, `_item_disposition`, `_email_template`; workflow routing tables `wf.t_wf_step_condition`, `wf.t_wf_approval_task` | `NC_DOCUMENT` workflow with route levels → steps + `wf.t_wf_step_condition`; approval tasks per assignee (`wf.t_wf_approval_task`); `nc.v_nc_task_mine`; email templates; group NC_APPROVER; combobox `NC_TROUBLE`; `nc` in `AllowedSchemas`; ETL of `t_nc_*` | 5 | L |
| O3 | IQC | schema `iqc`: `t_iqc_check_run`, `_check_measurement`, `_acceptance_standard` | `IQC_CHECK` workflow (ENTRY → SUPERVISOR); acceptance standards (BOD, COD, KF, MSG, NaCl, NT, Oil, pH); queue views; group IQC; `iqc` in `AllowedSchemas`; ETL of `t_iqc_*` | 4 | M |
| O4 | Reserve sample inventory | schema `inv`: `t_inv_reserve_sample`, `_request`, `_request_item`, `_transaction` | `INV_REQUEST` workflow; balance view `inv.v_inv_reserve_balance`; issue/disposal queues; group INV; `inv` in `AllowedSchemas`; ETL of `t_inv_*` | 5 | M |
| O5 | Integrations: LabX + OCR | `intg.t_intg_instrument_reading`, `intg.t_intg_ocr_result(_item)`; core change: run sources `'INSTRUMENT'`, `'OCR'` in `CK_t_lab_test_run_run_source` | reading statuses NEW / M / E, file-hash uniqueness, `intg.v_intg_instrument_error`; OCR admin views; schedule jobs LabxIngest, InstrumentMapping, Ocr; NaCl standard/duplicate readings to `iqc` need O3 | 5 (O3 for NaCl standard/duplicate) | M |

DoD for each optional module: same checklist as §5, plus one document of the module simulated end-to-end by SQL scripts and its legacy data reconciled.

---

## 5. Definition of Done for every DB phase

- [ ] Generator / scripts updated; `Reset-LimsLocalDb.ps1` rebuilds `LIMS2` from zero with exit code 0
- [ ] Naming follows [LIMS_V2_Naming_Convention.md](LIMS_V2_Naming_Convention.md) (structure check passes, no system-named constraints)
- [ ] Seeds idempotent (second run changes 0 rows)
- [ ] Views expose the key column for `bsKeyId`; no `SELECT *`; no scalar UDF per row
- [ ] SPs used by grids follow the enhanced SP contract (`@in_vchOperation`, `@in_intPage`, `@in_intPageSize`, `@in_vchUserId`, `@in_vchSortModel`, `@in_vchFilterModel`)
- [ ] DB tests for the module's business rules pass
- [ ] Menus + TH/EN resources seeded for every new table/view/screen
- [ ] [LIMS_V2_Data_Dictionary.md](LIMS_V2_Data_Dictionary.md) regenerated; design docs updated if a rule changed

## 6. Decisions

| # | Question | Needed by | Proposed / decided |
|---:|---|---|---|
| D1 | Copy platform tables `rpt`, `imp`, `noti` (structure only) into the LIMS database? | phase 1 | yes (alignment doc §5 #1) |
| D2 | Database name | phase 0 | **decided: `LIMS2`** (LocalDB and servers) |
| D3 | Scoped queues: enhanced SP mode or views + client scope | phase 5 | **decided: enhanced SP mode** (`lab.usp_lab_queue_get`, phase 5) |
| D4 | COA print: Jasper or DinkToPdf | phase 7 | Jasper |
| D5 | Migration tool after baseline freeze: DbUp or EF Core migrations | phase 10 | DbUp (SQL-first, matches DB-first approach) |
| D6 | During the LocalDB period, run platform services on the host (`dotnet run`) or use SQL Server in Docker? | phase 1 | host `dotnet run` (LocalDB is not reachable from containers) |
| D7 | Temporal tables on `mst` item/profile/location | phase 2 | **decided: yes** (done in phase 2, hidden period columns) |
| D8 | Optional modules | - | **decided: Special Test, NC, IQC, Reserve sample, LabX/OCR are optional (§4); their tables are not created at start - only what the core uses** |
| D9 | Without O5, instrument results (pH, LOD/moisture, NaCl, fat, MSG, KF …) are typed in by testers in V2 - acceptable for the period between core go-live and O5? | phase 5 | confirm with the lab (affects workload and data-entry errors) |
| D10 | Without O2, NC stays in legacy while lots are judged in V2: how does an NC document refer to a V2 lot that is `QUARANTINE N/C`? | phase 5 | confirm process (e.g. NC raised in legacy by lot number, or bring O2 forward) |
| D11 | Without O4, reserve samples of V2 lots are kept in legacy - same lot-reference question as D10 | phase 5 | confirm process |
| design #2, #3, #5 | first-lot tie-break, week numbering, no-bulk-link items | phase 4-6 | as in design §15 |

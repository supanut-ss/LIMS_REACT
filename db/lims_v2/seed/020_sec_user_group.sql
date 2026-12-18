/* 020_sec_user_group.sql - LIMS user groups (core modules) in sec.t_com_user_group (idempotent).
   PROVISIONAL list taken from the roles of design sections 2.1 / 5.2 - the real group-menu matrix is in
   LIMS_NK_Security (10.10.60.117, not reachable yet). Keep the codes (name) stable: the later reconciliation
   changes menu assignments, not codes. Groups of optional modules (QC_MANAGER, ST_REQUESTER, NC_APPROVER,
   IQC, INV) are added with those modules. */
SET NOCOUNT ON;

DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');
IF @app_id IS NULL BEGIN RAISERROR(N'LIMS application row missing - run 010_sec_application.sql first', 16, 1); RETURN; END

MERGE sec.t_com_user_group AS t
USING (VALUES
    (N'ADMIN',           N'System administrator (users, groups, menus, masters)'),
    (N'WH_RECEIVER',     N'Warehouse receiver - RM/PM inbound receive'),
    (N'WH_SUPERVISOR',   N'Warehouse supervisor - submit lots to QC'),
    (N'PROD_RECEIVER',   N'Production receiver - Bulk/FG receive'),
    (N'PROD_SUPERVISOR', N'Production supervisor - submit Bulk/FG lots to QC'),
    (N'QC_CENTER',       N'QC Center - sample receive and test plan'),
    (N'TESTER',          N'Lab tester - result entry'),
    (N'REVIEWER',        N'Lab reviewer - review results'),
    (N'QC_SUPERVISOR',   N'QC supervisor - approve test results'),
    (N'QC_COA',          N'QC supplier COA check'),
    (N'QA_COA',          N'QA supplier COA check'),
    (N'QA_SUPERVISOR',   N'QA supervisor - supplier COA approval'),
    (N'QMR',             N'QMR - lot release / quarantine decision, customer COA approval'),
    (N'COA_ISSUER',      N'Customer COA issuer - create customer certificates (PROVISIONAL)'),
    (N'SW_RECEIVER',     N'Sanitation - swab / waste-water receive'),
    (N'SW_SUPERVISOR',   N'Sanitation supervisor')
) AS s (name, description)
   ON t.app_id = @app_id AND t.name = s.name
WHEN MATCHED AND ISNULL(t.description, N'') <> s.description THEN
    UPDATE SET description = s.description, update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (app_id, name, description, is_active, is_send_mail, create_by)
    VALUES (@app_id, s.name, s.description, 1, 0, N'seed');

/* 035_sec_menu_bulk_fg.sql - phase 6 screens under 'Bulk / FG' (idempotent, natural key platform + process).
   Step screens of BULK_RECEIPT, FG_RECEIPT and PROCESS_CONTROL (one screen per step and stage) and the read-only lists.
   Runs before 040_sec_user_group_menu.sql (header rights + screen grants). */
SET NOCOUNT ON;

DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');
DECLARE @header_id int = (SELECT menu_id FROM sec.t_com_menu
                          WHERE app_id = @app_id AND platform = 'WEB' AND menu_group = N'Bulk / FG' AND parent_menu_id IS NULL);
IF @header_id IS NULL BEGIN RAISERROR(N'Bulk / FG header missing - run 030_sec_menu.sql first', 16, 1); RETURN; END
DECLARE @group_seq int = (SELECT menu_group_sequence FROM sec.t_com_menu WHERE menu_id = @header_id);

MERGE sec.t_com_menu AS t
USING (VALUES
    (N'Bulk Receive',              N'/bulk/prod-receive',      1),
    (N'Bulk Supervisor',           N'/bulk/prod-supervisor',   2),
    (N'Bulk QC Center',            N'/bulk/qc-center',         3),
    (N'Bulk QMR Decision',         N'/bulk/qmr',               4),
    (N'FG Receive',                N'/fg/prod-receive',        5),
    (N'FG Supervisor',             N'/fg/prod-supervisor',     6),
    (N'FG QC Center',              N'/fg/qc-center',           7),
    (N'FG QMR Decision',           N'/fg/qmr',                 8),
    (N'Process Control Entry',     N'/prod/pc-test',           9),
    (N'Process Control Approval',  N'/prod/pc-approval',       10),
    (N'Bulk / FG History',         N'/prod/history',           11),
    (N'WMS Interface (Outbox)',    N'/prod/outbox',            12)
) AS s (menu_name, process, seq)
   ON t.platform = 'WEB' AND t.process = s.process AND t.app_id = @app_id
WHEN MATCHED AND (ISNULL(t.menu_name, N'') <> s.menu_name OR t.menu_sequence <> s.seq OR ISNULL(t.parent_menu_id, 0) <> @header_id
                  OR t.menu_group <> N'Bulk / FG' OR t.is_active = 0) THEN
    UPDATE SET menu_name = s.menu_name, menu_sequence = s.seq, parent_menu_id = @header_id, menu_group = N'Bulk / FG',
               menu_group_sequence = @group_seq, is_active = 1, update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (app_id, platform, menu_group, menu_group_sequence, parent_menu_id, menu_name, menu_sequence, process, menu_type, is_active, create_by)
    VALUES (@app_id, 'WEB', N'Bulk / FG', @group_seq, @header_id, s.menu_name, s.seq, s.process, 'MENU', 1, N'seed');

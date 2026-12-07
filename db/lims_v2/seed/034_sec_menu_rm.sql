/* 034_sec_menu_rm.sql - phase 5 screens under 'RM / PM Inbound QC' (idempotent, natural key platform + process).
   Step screens of RM_RECEIPT / COA_REVIEW_QC / COA_REVIEW_QA (wf.t_wf_workflow_step.menu_id) and the read-only lists.
   Queues are served by lab.usp_lab_queue_get (enhanced SP mode, location scope); test steps use the Laboratory screens.
   Runs before 040_sec_user_group_menu.sql (header rights + screen grants). */
SET NOCOUNT ON;

DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');
DECLARE @header_id int = (SELECT menu_id FROM sec.t_com_menu
                          WHERE app_id = @app_id AND platform = 'WEB' AND menu_group = N'RM / PM Inbound QC' AND parent_menu_id IS NULL);
IF @header_id IS NULL BEGIN RAISERROR(N'RM / PM Inbound QC header missing - run 030_sec_menu.sql first', 16, 1); RETURN; END
DECLARE @group_seq int = (SELECT menu_group_sequence FROM sec.t_com_menu WHERE menu_id = @header_id);

MERGE sec.t_com_menu AS t
USING (VALUES
    (N'Warehouse Receive',      N'/rm/wh-receive',      1),
    (N'Warehouse Supervisor',   N'/rm/wh-supervisor',   2),
    (N'QC Center',              N'/rm/qc-center',       3),
    (N'COA Review (QC)',        N'/rm/coa-qc',          4),
    (N'COA Approval (QC)',      N'/rm/coa-qc-approve',  5),
    (N'COA Review (QA)',        N'/rm/coa-qa',          6),
    (N'COA Approval (QA)',      N'/rm/coa-qa-approve',  7),
    (N'QMR Decision',           N'/rm/qmr',             8),
    (N'Receipt History',        N'/rm/history',         9),
    (N'Lot Trace',              N'/rm/lot-trace',       10)
) AS s (menu_name, process, seq)
   ON t.platform = 'WEB' AND t.process = s.process AND t.app_id = @app_id
WHEN MATCHED AND (ISNULL(t.menu_name, N'') <> s.menu_name OR t.menu_sequence <> s.seq OR ISNULL(t.parent_menu_id, 0) <> @header_id
                  OR t.menu_group <> N'RM / PM Inbound QC' OR t.is_active = 0) THEN
    UPDATE SET menu_name = s.menu_name, menu_sequence = s.seq, parent_menu_id = @header_id, menu_group = N'RM / PM Inbound QC',
               menu_group_sequence = @group_seq, is_active = 1, update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (app_id, platform, menu_group, menu_group_sequence, parent_menu_id, menu_name, menu_sequence, process, menu_type, is_active, create_by)
    VALUES (@app_id, 'WEB', N'RM / PM Inbound QC', @group_seq, @header_id, s.menu_name, s.seq, s.process, 'MENU', 1, N'seed');

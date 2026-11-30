/* 032_sec_menu_wf.sql - phase 3 menus (idempotent).
   - header 'Laboratory' with the step screens of workflow TEST_ANALYSIS (shared by RM / Bulk / FG / Swab / WW tests);
     a workflow step acts through its screen: wf.t_wf_workflow_step.menu_id = the menu below (natural key platform + process)
   - System screen 'Workflows' (wf.v_wf_definition), admin only
   Runs before 040_sec_user_group_menu.sql (header rights + the screen grants of each step). */
SET NOCOUNT ON;

DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');
IF @app_id IS NULL BEGIN RAISERROR(N'LIMS application row missing - run 010_sec_application.sql first', 16, 1); RETURN; END

/* ---- header */
MERGE sec.t_com_menu AS t
USING (VALUES (N'Laboratory', N'Laboratory', 65)) AS s (menu_group, menu_name, seq)
   ON t.platform = 'WEB' AND t.menu_group = s.menu_group AND t.parent_menu_id IS NULL AND t.app_id = @app_id
WHEN MATCHED AND (ISNULL(t.menu_name, N'') <> s.menu_name OR ISNULL(t.menu_group_sequence, -1) <> s.seq OR t.is_active = 0) THEN
    UPDATE SET menu_name = s.menu_name, menu_group_sequence = s.seq, menu_sequence = s.seq, is_active = 1,
               update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (app_id, platform, menu_group, menu_group_sequence, parent_menu_id, menu_name, menu_sequence, process, menu_type, is_active, create_by)
    VALUES (@app_id, 'WEB', s.menu_group, s.seq, NULL, s.menu_name, s.seq, N'', NULL, 1, N'seed');

/* ---- screens: Laboratory (test analysis steps) + System (workflow admin) */
DECLARE @screen TABLE (menu_group nvarchar(200), menu_name nvarchar(200), process nvarchar(800), seq int);
INSERT @screen VALUES
    (N'Laboratory', N'Test Entry',     N'/lab/test/entry',   1),     -- step TESTER
    (N'Laboratory', N'Test Review',    N'/lab/test/review',  2),     -- step REVIEWER
    (N'Laboratory', N'Test Approval',  N'/lab/test/approve', 3),     -- step SUPERVISOR
    (N'System',     N'Workflows',      N'/admin/workflow',   20);

MERGE sec.t_com_menu AS t
USING (
    SELECT s.menu_group, s.menu_name, s.process, s.seq, h.menu_id AS header_id, h.menu_group_sequence AS group_seq
    FROM @screen s
    JOIN sec.t_com_menu h ON h.app_id = @app_id AND h.platform = 'WEB' AND h.parent_menu_id IS NULL AND h.menu_group = s.menu_group
) AS s
   ON t.platform = 'WEB' AND t.process = s.process AND t.app_id = @app_id
WHEN MATCHED AND (ISNULL(t.menu_name, N'') <> s.menu_name OR t.menu_sequence <> s.seq OR ISNULL(t.parent_menu_id, 0) <> s.header_id
                  OR t.menu_group <> s.menu_group OR t.is_active = 0) THEN
    UPDATE SET menu_name = s.menu_name, menu_sequence = s.seq, parent_menu_id = s.header_id, menu_group = s.menu_group,
               menu_group_sequence = s.group_seq, is_active = 1, update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (app_id, platform, menu_group, menu_group_sequence, parent_menu_id, menu_name, menu_sequence, process, menu_type, is_active, create_by)
    VALUES (@app_id, 'WEB', s.menu_group, s.group_seq, s.header_id, s.menu_name, s.seq, s.process, 'MENU', 1, N'seed');

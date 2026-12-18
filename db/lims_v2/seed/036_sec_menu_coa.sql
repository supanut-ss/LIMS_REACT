/* 036_sec_menu_coa.sql - phase 7 screens under 'Customer COA' (idempotent, natural key platform + process).
   Step screens of workflow CUSTOMER_COA (create / review / approve), the certificate list and the template master.
   Runs before 040_sec_user_group_menu.sql (header rights + screen grants). */
SET NOCOUNT ON;

DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');
DECLARE @header_id int = (SELECT menu_id FROM sec.t_com_menu
                          WHERE app_id = @app_id AND platform = 'WEB' AND menu_group = N'Customer COA' AND parent_menu_id IS NULL);
IF @header_id IS NULL BEGIN RAISERROR(N'Customer COA header missing - run 030_sec_menu.sql first', 16, 1); RETURN; END
DECLARE @group_seq int = (SELECT menu_group_sequence FROM sec.t_com_menu WHERE menu_id = @header_id);

MERGE sec.t_com_menu AS t
USING (VALUES
    (N'COA Create',        N'/coa/create',   1),
    (N'COA Review',        N'/coa/review',   2),
    (N'COA Approve',       N'/coa/approve',  3),
    (N'COA Certificates',  N'/coa/history',  4),
    (N'COA Templates',     N'/coa/template', 5)
) AS s (menu_name, process, seq)
   ON t.platform = 'WEB' AND t.process = s.process AND t.app_id = @app_id
WHEN MATCHED AND (ISNULL(t.menu_name, N'') <> s.menu_name OR t.menu_sequence <> s.seq OR ISNULL(t.parent_menu_id, 0) <> @header_id
                  OR t.menu_group <> N'Customer COA' OR t.is_active = 0) THEN
    UPDATE SET menu_name = s.menu_name, menu_sequence = s.seq, parent_menu_id = @header_id, menu_group = N'Customer COA',
               menu_group_sequence = @group_seq, is_active = 1, update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (app_id, platform, menu_group, menu_group_sequence, parent_menu_id, menu_name, menu_sequence, process, menu_type, is_active, create_by)
    VALUES (@app_id, 'WEB', N'Customer COA', @group_seq, @header_id, s.menu_name, s.seq, s.process, 'MENU', 1, N'seed');

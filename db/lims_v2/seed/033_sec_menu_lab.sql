/* 033_sec_menu_lab.sql - phase 4 screens under the 'Lab Configuration' header (idempotent, natural key platform + process).
     /lab-config/method     lab.t_lab_test_method (+ child lab.t_lab_test_parameter)        - DynamicController
     /lab-config/spec       lab.usp_lab_spec_crud (BSDataGrid SP mode, versions)            - enhanced SP
     /lab-config/frequency  lab.t_lab_frequency_rule                                        - DynamicController
     /lab-config/mpn        lab.t_lab_mpn_reference                                         - DynamicController
   Runs before 040_sec_user_group_menu.sql (header rights + screen grants). */
SET NOCOUNT ON;

DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');
DECLARE @header_id int = (SELECT menu_id FROM sec.t_com_menu
                          WHERE app_id = @app_id AND platform = 'WEB' AND menu_group = N'Lab Configuration' AND parent_menu_id IS NULL);
IF @header_id IS NULL BEGIN RAISERROR(N'Lab Configuration header missing - run 030_sec_menu.sql first', 16, 1); RETURN; END
DECLARE @group_seq int = (SELECT menu_group_sequence FROM sec.t_com_menu WHERE menu_id = @header_id);

MERGE sec.t_com_menu AS t
USING (VALUES
    (N'Test Methods',     N'/lab-config/method',    1),
    (N'Specifications',   N'/lab-config/spec',      2),
    (N'Frequency Rules',  N'/lab-config/frequency', 3),
    (N'MPN Table',        N'/lab-config/mpn',       4)
) AS s (menu_name, process, seq)
   ON t.platform = 'WEB' AND t.process = s.process AND t.app_id = @app_id
WHEN MATCHED AND (ISNULL(t.menu_name, N'') <> s.menu_name OR t.menu_sequence <> s.seq OR ISNULL(t.parent_menu_id, 0) <> @header_id
                  OR t.menu_group <> N'Lab Configuration' OR t.is_active = 0) THEN
    UPDATE SET menu_name = s.menu_name, menu_sequence = s.seq, parent_menu_id = @header_id, menu_group = N'Lab Configuration',
               menu_group_sequence = @group_seq, is_active = 1, update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (app_id, platform, menu_group, menu_group_sequence, parent_menu_id, menu_name, menu_sequence, process, menu_type, is_active, create_by)
    VALUES (@app_id, 'WEB', N'Lab Configuration', @group_seq, @header_id, s.menu_name, s.seq, s.process, 'MENU', 1, N'seed');

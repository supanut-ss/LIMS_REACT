/* 030_sec_menu.sql - LIMS menu skeleton in sec.t_com_menu (idempotent).
   Convention (BS-Platform): a group header has parent_menu_id NULL and process ''; screens are children with
   parent_menu_id = header menu_id, the same menu_group / menu_group_sequence and process = React route.
   Phase 1 creates one header per core module plus the platform System screens; each module phase adds its
   screen menus under its header (natural key of a screen = platform + process). */
SET NOCOUNT ON;

DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');
IF @app_id IS NULL BEGIN RAISERROR(N'LIMS application row missing - run 010_sec_application.sql first', 16, 1); RETURN; END

/* ---- group headers (natural key: platform + menu_group + parent_menu_id IS NULL) */
MERGE sec.t_com_menu AS t
USING (VALUES
    (N'Master Data',           N'Master Data',           10),
    (N'Lab Configuration',     N'Lab Configuration',     20),
    (N'RM / PM Inbound QC',    N'RM / PM Inbound QC',    30),
    (N'Bulk / FG',             N'Bulk / FG',             40),
    (N'Customer COA',          N'Customer COA',          50),
    (N'Swab / Waste Water',    N'Swab / Waste Water',    60),
    (N'Reports',               N'Reports',               70),
    (N'System',                N'System',                90)
) AS s (menu_group, menu_name, seq)
   ON t.platform = 'WEB' AND t.menu_group = s.menu_group AND t.parent_menu_id IS NULL AND t.app_id = @app_id
WHEN MATCHED AND (ISNULL(t.menu_name, N'') <> s.menu_name OR ISNULL(t.menu_group_sequence, -1) <> s.seq OR t.is_active = 0) THEN
    UPDATE SET menu_name = s.menu_name, menu_group_sequence = s.seq, menu_sequence = s.seq, is_active = 1,
               update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (app_id, platform, menu_group, menu_group_sequence, parent_menu_id, menu_name, menu_sequence, process, menu_type, is_active, create_by)
    VALUES (@app_id, 'WEB', s.menu_group, s.seq, NULL, s.menu_name, s.seq, N'', NULL, 1, N'seed');

-- ---- System screens of the platform (routes of BS-Web Frontend-Core under /authentication/)
DECLARE @system_id int = (SELECT menu_id FROM sec.t_com_menu
                          WHERE platform = 'WEB' AND menu_group = N'System' AND parent_menu_id IS NULL AND app_id = @app_id);

MERGE sec.t_com_menu AS t
USING (VALUES
    (N'Users',        N'/authentication/user',        1),
    (N'User Groups',  N'/authentication/user_group',  2),
    (N'Menus',        N'/authentication/menu',        3),
    (N'Assign Menu',  N'/authentication/assign_menu', 4),
    (N'User Logon',   N'/authentication/user_logon',  5),
    (N'Resources',    N'/authentication/resource',    6),
    (N'Combo Box',    N'/authentication/combobox',    7)
) AS s (menu_name, process, seq)
   ON t.platform = 'WEB' AND t.process = s.process AND t.app_id = @app_id
WHEN MATCHED AND (ISNULL(t.menu_name, N'') <> s.menu_name OR t.menu_sequence <> s.seq OR ISNULL(t.parent_menu_id, 0) <> @system_id OR t.is_active = 0) THEN
    UPDATE SET menu_name = s.menu_name, menu_sequence = s.seq, parent_menu_id = @system_id, menu_group = N'System',
               menu_group_sequence = 90, is_active = 1, update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (app_id, platform, menu_group, menu_group_sequence, parent_menu_id, menu_name, menu_sequence, process, menu_type, is_active, create_by)
    VALUES (@app_id, 'WEB', N'System', 90, @system_id, s.menu_name, s.seq, s.process, 'MENU', 1, N'seed');

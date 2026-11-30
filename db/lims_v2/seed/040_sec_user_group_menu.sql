/* 040_sec_user_group_menu.sql - menu permissions per group in sec.t_com_user_group_menu (idempotent).
   PROVISIONAL matrix (see 020_sec_user_group.sql). ADMIN gets every LIMS menu with all rights; the other groups
   get view on the module headers they work in. Each module phase grants its screen menus. */
SET NOCOUNT ON;

DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');
IF @app_id IS NULL BEGIN RAISERROR(N'LIMS application row missing - run 010_sec_application.sql first', 16, 1); RETURN; END

DECLARE @grant TABLE (group_name nvarchar(50), menu_group nvarchar(200), is_view bit, is_add bit, is_edit bit, is_delete bit,
                      PRIMARY KEY (group_name, menu_group));

-- ADMIN: everything
INSERT @grant
SELECT N'ADMIN', m.menu_group, 1, 1, 1, 1
FROM (SELECT DISTINCT menu_group FROM sec.t_com_menu WHERE app_id = @app_id AND platform = 'WEB' AND is_active = 1) m;

-- other groups: view on their module headers
INSERT @grant (group_name, menu_group, is_view, is_add, is_edit, is_delete)
SELECT g, mg, 1, 0, 0, 0
FROM (VALUES
    (N'WH_RECEIVER',     N'RM / PM Inbound QC'),
    (N'WH_SUPERVISOR',   N'RM / PM Inbound QC'),
    (N'PROD_RECEIVER',   N'Bulk / FG'),
    (N'PROD_SUPERVISOR', N'Bulk / FG'),
    (N'QC_CENTER',       N'RM / PM Inbound QC'), (N'QC_CENTER', N'Bulk / FG'),
    (N'TESTER',          N'RM / PM Inbound QC'), (N'TESTER', N'Bulk / FG'), (N'TESTER', N'Swab / Waste Water'),
    (N'REVIEWER',        N'RM / PM Inbound QC'), (N'REVIEWER', N'Bulk / FG'), (N'REVIEWER', N'Swab / Waste Water'),
    (N'QC_SUPERVISOR',   N'RM / PM Inbound QC'), (N'QC_SUPERVISOR', N'Bulk / FG'), (N'QC_SUPERVISOR', N'Swab / Waste Water'),
    (N'QC_SUPERVISOR',   N'Master Data'), (N'QC_SUPERVISOR', N'Lab Configuration'),
    (N'QC_COA',          N'RM / PM Inbound QC'),
    (N'QA_COA',          N'RM / PM Inbound QC'),
    (N'QA_SUPERVISOR',   N'RM / PM Inbound QC'),
    (N'QMR',             N'RM / PM Inbound QC'), (N'QMR', N'Bulk / FG'), (N'QMR', N'Customer COA'),
    (N'SW_RECEIVER',     N'Swab / Waste Water'),
    (N'SW_SUPERVISOR',   N'Swab / Waste Water')
) v (g, mg);

-- every group can see Reports
INSERT @grant (group_name, menu_group, is_view, is_add, is_edit, is_delete)
SELECT name, N'Reports', 1, 0, 0, 0
FROM sec.t_com_user_group
WHERE app_id = @app_id AND name <> N'ADMIN';

/* rights apply to the header and to every screen under it (the screens of later phases inherit the
   header rights until that phase seeds its own, finer grants) */
MERGE sec.t_com_user_group_menu AS t
USING (
    SELECT ug.user_group_id, m.menu_id, gr.is_view, gr.is_add, gr.is_edit, gr.is_delete
    FROM @grant gr
    JOIN sec.t_com_user_group ug ON ug.app_id = @app_id AND ug.name = gr.group_name
    JOIN sec.t_com_menu m ON m.app_id = @app_id AND m.platform = 'WEB' AND m.is_active = 1 AND m.menu_group = gr.menu_group
) AS s
   ON t.user_group_id = s.user_group_id AND t.menu_id = s.menu_id
WHEN MATCHED AND (t.is_view <> s.is_view OR t.is_add_view <> s.is_add OR t.is_edit_view <> s.is_edit OR t.is_delete_view <> s.is_delete) THEN
    UPDATE SET is_view = s.is_view, is_add_view = s.is_add, is_edit_view = s.is_edit, is_delete_view = s.is_delete
WHEN NOT MATCHED THEN
    INSERT (user_group_id, menu_id, is_view, is_add_view, is_edit_view, is_delete_view, create_by)
    VALUES (s.user_group_id, s.menu_id, s.is_view, s.is_add, s.is_edit, s.is_delete, N'seed');

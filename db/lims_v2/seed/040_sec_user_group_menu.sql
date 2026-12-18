/* 040_sec_user_group_menu.sql - menu permissions per group in sec.t_com_user_group_menu (idempotent).
   PROVISIONAL matrix (see 020_sec_user_group.sql). ADMIN gets every LIMS menu with all rights; the other groups
   get view on the module headers they work in (and so on every screen under the header). @screen_grant gives finer
   rights on single screens and wins over the header right - each module phase adds the screens its steps act on
   (a workflow step needs is_edit_view on its menu). One MERGE, so a second run changes nothing. */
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
    (N'QA_SUPERVISOR',   N'RM / PM Inbound QC'), (N'QA_SUPERVISOR', N'Customer COA'),
    (N'COA_ISSUER',      N'Customer COA'),
    (N'QMR',             N'RM / PM Inbound QC'), (N'QMR', N'Bulk / FG'), (N'QMR', N'Customer COA'),
    (N'TESTER',          N'Laboratory'), (N'REVIEWER', N'Laboratory'), (N'QC_SUPERVISOR', N'Laboratory'),
    (N'SW_RECEIVER',     N'Swab / Waste Water'),
    (N'SW_SUPERVISOR',   N'Swab / Waste Water')
) v (g, mg);

-- every group can see Reports
INSERT @grant (group_name, menu_group, is_view, is_add, is_edit, is_delete)
SELECT name, N'Reports', 1, 0, 0, 0
FROM sec.t_com_user_group
WHERE app_id = @app_id AND name <> N'ADMIN';

/* screen grants (natural key: group + route). Phase 3: the step screens of workflow TEST_ANALYSIS */
DECLARE @screen_grant TABLE (group_name nvarchar(50), process nvarchar(800), is_view bit, is_add bit, is_edit bit, is_delete bit,
                             PRIMARY KEY (group_name, process));
INSERT @screen_grant VALUES
    (N'TESTER',        N'/lab/test/entry',   1, 0, 1, 0),
    (N'REVIEWER',      N'/lab/test/review',  1, 0, 1, 0),
    (N'QC_SUPERVISOR', N'/lab/test/approve', 1, 0, 1, 0),
    -- phase 4: specifications are maintained by the QC supervisor (methods / frequencies / MPN: ADMIN, others view)
    (N'QC_SUPERVISOR', N'/lab-config/spec',  1, 1, 1, 1),
    -- phase 5: each group acts on its RM_RECEIPT / COA review step screen (DELETE actions need is_delete_view)
    (N'WH_RECEIVER',   N'/rm/wh-receive',     1, 1, 1, 1),
    (N'WH_SUPERVISOR', N'/rm/wh-supervisor',  1, 0, 1, 1),
    (N'QC_CENTER',     N'/rm/qc-center',      1, 0, 1, 1),
    (N'QC_COA',        N'/rm/coa-qc',         1, 0, 1, 0),
    (N'QC_SUPERVISOR', N'/rm/coa-qc-approve', 1, 0, 1, 0),
    (N'QA_COA',        N'/rm/coa-qa',         1, 0, 1, 0),
    (N'QA_SUPERVISOR', N'/rm/coa-qa-approve', 1, 0, 1, 0),
    (N'QMR',           N'/rm/qmr',            1, 0, 1, 0),
    -- phase 6: Bulk / FG receipt steps and process control (PROVISIONAL: production enters / approves process control)
    (N'PROD_RECEIVER',   N'/bulk/prod-receive',    1, 1, 1, 1),
    (N'PROD_RECEIVER',   N'/fg/prod-receive',      1, 1, 1, 1),
    (N'PROD_RECEIVER',   N'/prod/pc-test',         1, 0, 1, 0),
    (N'PROD_SUPERVISOR', N'/bulk/prod-supervisor', 1, 0, 1, 1),
    (N'PROD_SUPERVISOR', N'/fg/prod-supervisor',   1, 0, 1, 1),
    (N'PROD_SUPERVISOR', N'/prod/pc-approval',     1, 0, 1, 0),
    (N'QC_CENTER',       N'/bulk/qc-center',       1, 0, 1, 1),
    (N'QC_CENTER',       N'/fg/qc-center',         1, 0, 1, 1),
    (N'QMR',             N'/bulk/qmr',             1, 0, 1, 0),
    (N'QMR',             N'/fg/qmr',               1, 0, 1, 0),
    -- phase 7: CUSTOMER_COA (PROVISIONAL: issuer creates, QA supervisor reviews and keeps the templates, QMR approves)
    (N'COA_ISSUER',      N'/coa/create',           1, 1, 1, 1),
    (N'QA_SUPERVISOR',   N'/coa/review',           1, 0, 1, 0),
    (N'QA_SUPERVISOR',   N'/coa/template',         1, 1, 1, 0),
    (N'QMR',             N'/coa/approve',          1, 0, 1, 0);

/* header rights apply to the header and to every screen under it; a screen grant replaces them for that screen */
WITH header_rights AS (
    SELECT ug.user_group_id, m.menu_id, gr.is_view, gr.is_add, gr.is_edit, gr.is_delete
    FROM @grant gr
    JOIN sec.t_com_user_group ug ON ug.app_id = @app_id AND ug.name = gr.group_name
    JOIN sec.t_com_menu m ON m.app_id = @app_id AND m.platform = 'WEB' AND m.is_active = 1 AND m.menu_group = gr.menu_group
), screen_rights AS (
    SELECT ug.user_group_id, m.menu_id, sg.is_view, sg.is_add, sg.is_edit, sg.is_delete
    FROM @screen_grant sg
    JOIN sec.t_com_user_group ug ON ug.app_id = @app_id AND ug.name = sg.group_name
    JOIN sec.t_com_menu m ON m.app_id = @app_id AND m.platform = 'WEB' AND m.is_active = 1 AND m.process = sg.process
)
MERGE sec.t_com_user_group_menu AS t
USING (
    SELECT user_group_id, menu_id, is_view, is_add, is_edit, is_delete FROM screen_rights
    UNION ALL
    SELECT h.user_group_id, h.menu_id, h.is_view, h.is_add, h.is_edit, h.is_delete FROM header_rights h
    WHERE NOT EXISTS (SELECT 1 FROM screen_rights s WHERE s.user_group_id = h.user_group_id AND s.menu_id = h.menu_id)
) AS s
   ON t.user_group_id = s.user_group_id AND t.menu_id = s.menu_id
WHEN MATCHED AND (t.is_view <> s.is_view OR t.is_add_view <> s.is_add OR t.is_edit_view <> s.is_edit OR t.is_delete_view <> s.is_delete) THEN
    UPDATE SET is_view = s.is_view, is_add_view = s.is_add, is_edit_view = s.is_edit, is_delete_view = s.is_delete
WHEN NOT MATCHED THEN
    INSERT (user_group_id, menu_id, is_view, is_add_view, is_edit_view, is_delete_view, create_by)
    VALUES (s.user_group_id, s.menu_id, s.is_view, s.is_add, s.is_edit, s.is_delete, N'seed');

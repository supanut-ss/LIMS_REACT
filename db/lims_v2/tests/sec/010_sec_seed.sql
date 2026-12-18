/* =====================================================================================
   tests/sec/010_sec_seed.sql - Phase 1 security seed (application, groups, menus, permissions)
   Read-only. Fails with the list of violations.
   ===================================================================================== */
SET NOCOUNT ON;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);

DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');
IF @app_id IS NULL
    INSERT @fail (msg) VALUES (N'LIMS application row missing');
IF (SELECT COUNT(*) FROM sec.t_com_application) <> 1
    INSERT @fail (msg) VALUES (N'expected exactly 1 application row');

/* ---- core groups (provisional list) */
DECLARE @groups TABLE (name nvarchar(50) PRIMARY KEY);
INSERT @groups VALUES (N'ADMIN'), (N'WH_RECEIVER'), (N'WH_SUPERVISOR'), (N'PROD_RECEIVER'), (N'PROD_SUPERVISOR'),
    (N'QC_CENTER'), (N'TESTER'), (N'REVIEWER'), (N'QC_SUPERVISOR'), (N'QC_COA'), (N'QA_COA'), (N'QA_SUPERVISOR'),
    (N'QMR'), (N'SW_RECEIVER'), (N'SW_SUPERVISOR'), (N'COA_ISSUER');
INSERT @fail (msg)
SELECT CONCAT(N'group missing: ', g.name) FROM @groups g
WHERE NOT EXISTS (SELECT 1 FROM sec.t_com_user_group ug WHERE ug.app_id = @app_id AND ug.name = g.name);
INSERT @fail (msg)
SELECT CONCAT(N'unexpected group: ', ug.name) FROM sec.t_com_user_group ug
WHERE ug.app_id = @app_id AND ug.name NOT IN (SELECT name FROM @groups);
INSERT @fail (msg)
SELECT CONCAT(N'duplicate group name: ', name) FROM sec.t_com_user_group WHERE app_id = @app_id GROUP BY name HAVING COUNT(*) > 1;

/* ---- menu headers (phase 1 skeleton + 'Laboratory' of phase 3), unique, System has the platform admin screens */
DECLARE @headers TABLE (menu_group nvarchar(200) PRIMARY KEY);
INSERT @headers VALUES (N'Master Data'), (N'Lab Configuration'), (N'RM / PM Inbound QC'), (N'Bulk / FG'), (N'Customer COA'),
                       (N'Swab / Waste Water'), (N'Laboratory'), (N'Reports'), (N'System');
INSERT @fail (msg)
SELECT CONCAT(N'header missing: ', h.menu_group) FROM @headers h
WHERE NOT EXISTS (SELECT 1 FROM sec.t_com_menu m WHERE m.app_id = @app_id AND m.platform = 'WEB' AND m.parent_menu_id IS NULL
                  AND m.is_active = 1 AND m.menu_group = h.menu_group);
INSERT @fail (msg)
SELECT CONCAT(N'unexpected header: ', m.menu_group) FROM sec.t_com_menu m
WHERE m.app_id = @app_id AND m.platform = 'WEB' AND m.parent_menu_id IS NULL AND m.menu_group NOT IN (SELECT menu_group FROM @headers);
INSERT @fail (msg)
SELECT CONCAT(N'duplicate header: ', menu_group) FROM sec.t_com_menu
WHERE app_id = @app_id AND platform = 'WEB' AND parent_menu_id IS NULL GROUP BY menu_group HAVING COUNT(*) > 1;
INSERT @fail (msg)
SELECT CONCAT(N'duplicate screen route: ', process) FROM sec.t_com_menu
WHERE app_id = @app_id AND platform = 'WEB' AND parent_menu_id IS NOT NULL GROUP BY process HAVING COUNT(*) > 1;
INSERT @fail (msg)
SELECT CONCAT(N'screen not under its header: ', c.process)
FROM sec.t_com_menu c
LEFT JOIN sec.t_com_menu p ON p.menu_id = c.parent_menu_id AND p.parent_menu_id IS NULL
WHERE c.app_id = @app_id AND c.parent_menu_id IS NOT NULL
  AND (p.menu_id IS NULL OR p.menu_group <> c.menu_group OR p.menu_group_sequence <> c.menu_group_sequence);
IF (SELECT COUNT(*) FROM sec.t_com_menu WHERE app_id = @app_id AND menu_group = N'System' AND parent_menu_id IS NOT NULL) < 7
    INSERT @fail (msg) VALUES (N'System screens missing (expected 7)');

/* ---- permissions: ADMIN sees every menu with all rights; every group sees at least one header; no orphans */
INSERT @fail (msg)
SELECT CONCAT(N'ADMIN lacks full rights on menu ', m.menu_id, N' ', m.menu_name)
FROM sec.t_com_menu m
JOIN sec.t_com_user_group ug ON ug.app_id = @app_id AND ug.name = N'ADMIN'
LEFT JOIN sec.t_com_user_group_menu gm ON gm.user_group_id = ug.user_group_id AND gm.menu_id = m.menu_id
WHERE m.app_id = @app_id AND m.is_active = 1
  AND (gm.menu_id IS NULL OR gm.is_view = 0 OR gm.is_add_view = 0 OR gm.is_edit_view = 0 OR gm.is_delete_view = 0);
INSERT @fail (msg)
SELECT CONCAT(N'group without any visible menu: ', ug.name)
FROM sec.t_com_user_group ug
WHERE ug.app_id = @app_id
  AND NOT EXISTS (SELECT 1 FROM sec.t_com_user_group_menu gm WHERE gm.user_group_id = ug.user_group_id AND gm.is_view = 1);
INSERT @fail (msg)
SELECT CONCAT(N'permission row for a missing menu/group: ', gm.user_group_id, N'/', gm.menu_id)
FROM sec.t_com_user_group_menu gm
WHERE NOT EXISTS (SELECT 1 FROM sec.t_com_menu m WHERE m.menu_id = gm.menu_id)
   OR NOT EXISTS (SELECT 1 FROM sec.t_com_user_group ug WHERE ug.user_group_id = gm.user_group_id);
INSERT @fail (msg)
SELECT CONCAT(N'non-admin group may change System: ', ug.name)
FROM sec.t_com_user_group_menu gm
JOIN sec.t_com_user_group ug ON ug.user_group_id = gm.user_group_id AND ug.name <> N'ADMIN'
JOIN sec.t_com_menu m ON m.menu_id = gm.menu_id AND m.menu_group = N'System';

/* ---- the platform SP returns the header menus for every group */
DECLARE @menu TABLE (user_group_id int NULL, is_add_view bit NULL, is_edit_view bit NULL, is_delete_view bit NULL, is_view bit NULL,
                     menu_id int, parent_menu_id int, is_active bit, app_id int NULL, menu_name nvarchar(200) NULL,
                     menu_group nvarchar(200) NULL, platform varchar(20) NULL, process nvarchar(800) NULL,
                     menu_sequence int, menu_group_sequence int NULL, manu_favorite_id int NULL);
DECLARE @gid int, @gname nvarchar(50);
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT user_group_id, name FROM sec.t_com_user_group WHERE app_id = @app_id;
OPEN c; FETCH NEXT FROM c INTO @gid, @gname;
WHILE @@FETCH_STATUS = 0
BEGIN
    DELETE @menu;
    INSERT @menu EXEC sec.usp_get_menu_assign @in_int_user_group_id = @gid, @in_vch_platform = N'WEB', @in_vch_user_id = N'';
    IF NOT EXISTS (SELECT 1 FROM @menu WHERE is_view = 1 AND parent_menu_id = 0)
        INSERT @fail (msg) VALUES (CONCAT(N'usp_get_menu_assign returns no visible header for ', @gname));
    FETCH NEXT FROM c INTO @gid, @gname;
END
CLOSE c; DEALLOCATE c;

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @n int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'sec/010_sec_seed: %d violation(s) - see list above', 16, 1, @n);
    RETURN;
END
PRINT 'PASS sec/010_sec_seed';

/* =====================================================================================
   tests/mst/010_mst_seed.sql - phase 2 seed: master screens, combobox lists, TH/EN resources, config
   Read-only except one rolled-back block that draws a number from every RUNNING.* definition.
   ===================================================================================== */
SET NOCOUNT ON;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);
DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');

/* ---- master screens under 'Master Data' */
DECLARE @screens TABLE (process nvarchar(800) PRIMARY KEY);
INSERT @screens VALUES (N'/master/item'), (N'/master/partner'), (N'/master/uom'), (N'/master/location'),
                       (N'/master/equipment'), (N'/master/user_profile'), (N'/master/config');
INSERT @fail (msg)
SELECT CONCAT(N'master screen missing or not under Master Data: ', s.process)
FROM @screens s
WHERE NOT EXISTS (SELECT 1 FROM sec.t_com_menu m
                  JOIN sec.t_com_menu h ON h.menu_id = m.parent_menu_id AND h.parent_menu_id IS NULL AND h.menu_group = N'Master Data'
                  WHERE m.app_id = @app_id AND m.platform = 'WEB' AND m.process = s.process AND m.is_active = 1);

/* ---- combobox groups that mirror a CHECK constraint hold exactly the CHECK values */
DECLARE @mirror TABLE (group_name varchar(50) PRIMARY KEY, constraint_name sysname NOT NULL);
INSERT @mirror VALUES
    ('ITEM_TYPE', N'CK_t_mst_item_item_type'), ('PARTNER_TYPE', N'CK_t_mst_partner_partner_type'),
    ('LOCATION_TYPE', N'CK_t_mst_location_location_type'), ('FLOW_CODE', N'CK_t_mst_location_flow_code'),
    ('RELATION_TYPE', N'CK_t_mst_item_relation_relation_type'), ('RISK_LEVEL', N'CK_t_mst_item_qc_profile_risk_level');

INSERT @fail (msg)
SELECT CONCAT(N'combobox ', m.group_name, N': value ', c.value_member, N' not allowed by ', m.constraint_name)
FROM @mirror m
JOIN sec.t_com_combobox_item c ON c.app_id = @app_id AND c.group_name = m.group_name AND c.is_active = 1
JOIN sys.check_constraints k ON k.name = m.constraint_name
WHERE k.definition NOT LIKE N'%''' + REPLACE(REPLACE(c.value_member, N'[', N'[[]'), N'_', N'[_]') + N'''%';

INSERT @fail (msg)
SELECT CONCAT(N'combobox ', m.group_name, N': ', ISNULL(cnt.n, 0), N' values, ', m.constraint_name, N' has ',
              (LEN(k.definition) - LEN(REPLACE(k.definition, N'''', N''))) / 2)
FROM @mirror m
JOIN sys.check_constraints k ON k.name = m.constraint_name
OUTER APPLY (SELECT COUNT(*) AS n FROM sec.t_com_combobox_item c
             WHERE c.app_id = @app_id AND c.group_name = m.group_name AND c.is_active = 1) cnt
WHERE ISNULL(cnt.n, 0) <> (LEN(k.definition) - LEN(REPLACE(k.definition, N'''', N''))) / 2;

INSERT @fail (msg)
SELECT CONCAT(N'missing constraint for combobox mirror: ', constraint_name)
FROM @mirror m WHERE NOT EXISTS (SELECT 1 FROM sys.check_constraints k WHERE k.name = m.constraint_name);

IF NOT EXISTS (SELECT 1 FROM sec.t_com_combobox_item WHERE app_id = @app_id AND group_name = 'EQUIPMENT_TYPE' AND value_member = 'PACKING_MACHINE')
    INSERT @fail (msg) VALUES (N'EQUIPMENT_TYPE PACKING_MACHINE missing');
INSERT @fail (msg)
SELECT CONCAT(N'duplicate combobox value: ', group_name, N'/', value_member)
FROM sec.t_com_combobox_item WHERE app_id = @app_id GROUP BY group_name, value_member HAVING COUNT(*) > 1;

/* ---- every visible column of every mst table/view has an EN and a TH resource */
INSERT @fail (msg)
SELECT CONCAT(N'resource missing: ', o.name, N'.', c.name)
FROM sys.objects o
JOIN sys.columns c ON c.object_id = o.object_id
WHERE o.schema_id = SCHEMA_ID(N'mst') AND o.type IN ('U', 'V')
  AND o.name NOT LIKE N'%[_]history'
  AND o.name NOT IN (N't_com_attachment', N't_com_running')            -- no screen of their own
  AND c.is_hidden = 0 AND TYPE_NAME(c.system_type_id) <> 'timestamp'
  AND NOT EXISTS (SELECT 1 FROM sec.t_com_resource r
                  WHERE r.app_id = @app_id AND r.platform = 'WEB' AND r.resource_group = o.name AND r.resource_name = c.name
                    AND r.is_active = 1 AND ISNULL(r.resource_en, N'') <> N'' AND ISNULL(r.resource_th, N'') <> N'');
INSERT @fail (msg)
SELECT CONCAT(N'duplicate resource: ', resource_group, N'.', resource_name)
FROM sec.t_com_resource WHERE app_id = @app_id AND platform = 'WEB' GROUP BY resource_group, resource_name HAVING COUNT(*) > 1;

/* ---- seeded masters */
IF (SELECT COUNT(*) FROM mst.t_mst_location WHERE location_type = 'WH' AND location_code IN (N'RM', N'PM', N'JP', N'JP(FG)') AND flow_code = location_code) <> 4
    INSERT @fail (msg) VALUES (N'flow warehouses RM / PM / JP / JP(FG) missing or flow_code wrong');
INSERT @fail (msg)
SELECT CONCAT(N'uom without class: ', uom_code) FROM mst.t_mst_uom WHERE uom_class IS NULL;

/* ---- every running definition produces a number that fits its target column (nvarchar(30)) */
DECLARE @type varchar(25), @n nvarchar(50);
BEGIN TRANSACTION;
DECLARE c CURSOR LOCAL FAST_FORWARD FOR
    SELECT SUBSTRING(config_key, 9, 25) FROM mst.t_com_config WHERE config_key LIKE 'RUNNING.%';
OPEN c; FETCH NEXT FROM c INTO @type;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @n = NULL;
    BEGIN TRY
        EXEC mst.usp_mst_running_next @type, '2026-12-31', @n OUTPUT;
        IF LEN(@n) > 30 INSERT @fail (msg) VALUES (CONCAT(N'RUNNING.', @type, N' longer than 30: ', @n));
    END TRY
    BEGIN CATCH
        INSERT @fail (msg) VALUES (CONCAT(N'RUNNING.', @type, N' invalid: ', ERROR_MESSAGE()));
    END CATCH
    FETCH NEXT FROM c INTO @type;
END
CLOSE c; DEALLOCATE c;
IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
IF NOT EXISTS (SELECT 1 FROM mst.t_com_config WHERE config_key = 'RUNNING.RECEIPT')
    INSERT @fail (msg) VALUES (N'RUNNING.RECEIPT not defined');

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'mst/010_mst_seed: %d violation(s) - see list above', 16, 1, @cnt);
    RETURN;
END
PRINT 'PASS mst/010_mst_seed';

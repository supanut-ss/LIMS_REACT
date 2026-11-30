/* =====================================================================================
   tests/wf/020_wf_action_log_security.sql - role lims_app (security/010_app_role.sql)
   A user WITHOUT LOGIN in lims_app may insert and read the action log but not change or delete it, may write
   business tables, may not delete GxP records and may not run DDL. Everything is rolled back.
   ===================================================================================== */
SET NOCOUNT ON;
SET XACT_ABORT OFF;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);

IF DATABASE_PRINCIPAL_ID(N'lims_app') IS NULL
BEGIN
    RAISERROR(N'wf/020: role lims_app missing - run security/010_app_role.sql', 16, 1);
    RETURN;
END

BEGIN TRANSACTION;
CREATE USER zt_lims_app WITHOUT LOGIN;
ALTER ROLE lims_app ADD MEMBER zt_lims_app;

DECLARE @case TABLE (case_no int PRIMARY KEY, stmt nvarchar(1000), allowed bit);
INSERT @case VALUES
    (1, N'INSERT wf.t_wf_action_log (entity_type, entity_id, action_code, action_by) OUTPUT INSERTED.action_log_id VALUES (''ZT'', -1, ''SUBMIT'', N''zt'')', 1),
    (2, N'SELECT TOP (1) action_log_id FROM wf.t_wf_action_log', 1),
    (3, N'UPDATE wf.t_wf_action_log SET remark = N''changed'' WHERE entity_type = ''ZT''', 0),
    (4, N'DELETE wf.t_wf_action_log WHERE entity_type = ''ZT''', 0),
    (5, N'UPDATE wf.t_wf_workflow SET workflow_name = workflow_name WHERE workflow_code = ''TEST_ANALYSIS''', 1),
    (6, N'SELECT TOP (1) user_id FROM sec.t_com_user', 1),
    (7, N'UPDATE mst.t_com_config SET description = description WHERE config_key = ''RUNNING.RECEIPT''', 1),
    (8, N'DECLARE @n nvarchar(50); EXEC mst.usp_mst_running_next ''RECEIPT'', NULL, @n OUTPUT', 1),
    (9, N'DELETE lab.t_lab_test WHERE 1 = 0', 0),
    (10, N'SELECT TOP (1) action_log_id FROM wf.v_wf_lot_history', 1),
    -- no DDL: asked through HAS_PERMS_BY_NAME, because a denied CREATE TABLE dooms the surrounding transaction
    (11, N'IF HAS_PERMS_BY_NAME(DB_NAME(), ''DATABASE'', ''CREATE TABLE'') = 1 OR HAS_PERMS_BY_NAME(''wf'', ''SCHEMA'', ''ALTER'') = 1
             OR HAS_PERMS_BY_NAME(''wf.t_wf_action_log'', ''OBJECT'', ''ALTER'') = 1 RAISERROR(''DDL allowed'', 16, 1)', 1);

DECLARE @no int, @stmt nvarchar(1000), @allowed bit, @ok bit, @err nvarchar(400);
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT case_no, stmt, allowed FROM @case ORDER BY case_no;
OPEN c; FETCH NEXT FROM c INTO @no, @stmt, @allowed;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @ok = 1; SET @err = NULL;
    EXECUTE AS USER = N'zt_lims_app';
    BEGIN TRY
        EXEC sys.sp_executesql @stmt;
    END TRY
    BEGIN CATCH
        SET @ok = 0; SET @err = ERROR_MESSAGE();
    END CATCH
    REVERT;
    IF @ok <> @allowed
        INSERT @fail (msg) VALUES (CONCAT(N'case ', @no, N': expected ', IIF(@allowed = 1, N'allowed', N'denied'),
                                          N', got ', IIF(@ok = 1, N'allowed', CONCAT(N'denied (', @err, N')')), N' - ', LEFT(@stmt, 120)));
    FETCH NEXT FROM c INTO @no, @stmt, @allowed;
END
CLOSE c; DEALLOCATE c;

IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;

IF DATABASE_PRINCIPAL_ID(N'zt_lims_app') IS NOT NULL
    INSERT @fail (msg) VALUES (N'test user left behind');
IF EXISTS (SELECT 1 FROM wf.t_wf_action_log WHERE entity_type = 'ZT')
    INSERT @fail (msg) VALUES (N'test log rows left behind');

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'wf/020_wf_action_log_security: %d violation(s) - see list above', 16, 1, @cnt);
    RETURN;
END
PRINT 'PASS wf/020_wf_action_log_security';

/* =====================================================================================
   tests/lab/030_spec_versioning.sql - lab.usp_lab_spec_crud (BR-11) and the spec constraints
   INSERT -> v1; UPDATE -> v1 closed (only effective_to / update_* change), v2 current; no-change UPDATE -> no version;
   refusals (key change, duplicate, prefix limits, production-only frequency, not current); DELETE -> deactivated;
   INSERT after DELETE -> v3; SELECT paging / filter / sort / injection; one current version per key (unique index);
   role lims_app may run the procedure but not write lab.t_lab_spec directly. Rolled back.
   ===================================================================================== */
SET NOCOUNT ON;
SET XACT_ABORT OFF;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);
DECLARE @n int, @msg nvarchar(4000), @err int, @data nvarchar(max);

BEGIN TRANSACTION;

DECLARE @item int, @method int, @method2 int, @partner int, @uom smallint;
INSERT mst.t_mst_item (item_number, item_name, item_type, create_by) VALUES (N'ZT-SPEC-1', N'spec test item', 'RM', N'zt');
SET @item = SCOPE_IDENTITY();
SELECT @method = test_method_id FROM lab.t_lab_test_method WHERE method_code = 'CHE_LOD';
SELECT @method2 = test_method_id FROM lab.t_lab_test_method WHERE method_code = 'MIC_TPC';
SELECT @uom = uom_id FROM mst.t_mst_uom WHERE uom_code = '%';
INSERT mst.t_mst_partner (partner_type, partner_code, partner_name, create_by) VALUES ('SUPPLIER', N'ZT-SUP', N'zt supplier', N'zt');
SET @partner = SCOPE_IDENTITY();

/* ---- INSERT v1 */
SET @data = CONCAT(N'{"item_id":', @item, N',"test_method_id":', @method, N',"stage_code":"RM","prefix_limit":"<=","limit_max":12.5,',
                   N'"uom_id":', @uom, N',"frequency_code":"1/L","sampling_type":"CHEMICAL","effective_from":"2026-01-01T00:00:00.000Z"}');
EXEC lab.usp_lab_spec_crud @in_vchOperation = N'INSERT', @in_vchUserId = N'zt_qc', @Data = @data,
     @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
DECLARE @v1 int = (SELECT spec_id FROM lab.t_lab_spec WHERE item_id = @item AND test_method_id = @method AND version_no = 1);
IF @err <> 0 OR @v1 IS NULL
    INSERT @fail (msg) VALUES (CONCAT(N'INSERT v1 failed: ', @err, N' ', @msg));
IF NOT EXISTS (SELECT 1 FROM lab.t_lab_spec WHERE spec_id = @v1 AND effective_from = '2026-01-01' AND effective_to IS NULL
               AND is_active = 1 AND limit_max = 12.5 AND create_by = N'zt_qc')
    INSERT @fail (msg) VALUES (N'INSERT v1: values not stored as sent');

/* snapshot of v1 except the columns a close may change */
DECLARE @before varbinary(8000) = (SELECT HASHBYTES('SHA2_256', CONCAT_WS('|', spec_id, item_id, test_method_id, stage_code, partner_id,
    version_no, prefix_limit, limit_min, limit_max, limit_text, uom_id, frequency_code, sampling_type, auto_result_text, test_days,
    coa_display, coa_sequence, coa_limit_text, test_report_active, sequence_no, effective_from, is_active, remark, create_by, create_date))
    FROM lab.t_lab_spec WHERE spec_id = @v1);

/* ---- UPDATE: new limit -> v2, v1 closed */
SET @data = CONCAT(N'{"spec_id":', @v1, N',"limit_max":10,"effective_from":"2026-06-01"}');
EXEC lab.usp_lab_spec_crud @in_vchOperation = N'UPDATE', @in_vchUserId = N'zt_qc2', @Data = @data,
     @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
DECLARE @v2 int = (SELECT spec_id FROM lab.t_lab_spec WHERE item_id = @item AND test_method_id = @method AND version_no = 2);
IF @err <> 0 OR @v2 IS NULL
    INSERT @fail (msg) VALUES (CONCAT(N'UPDATE -> v2 failed: ', @err, N' ', @msg));
IF NOT EXISTS (SELECT 1 FROM lab.t_lab_spec WHERE spec_id = @v2 AND limit_max = 10 AND prefix_limit = '<=' AND uom_id = @uom
               AND frequency_code = '1/L' AND effective_from = '2026-06-01' AND effective_to IS NULL AND create_by = N'zt_qc2')
    INSERT @fail (msg) VALUES (N'v2: changed value or kept values wrong');
IF NOT EXISTS (SELECT 1 FROM lab.t_lab_spec WHERE spec_id = @v1 AND effective_to = '2026-06-01' AND update_by = N'zt_qc2')
    INSERT @fail (msg) VALUES (N'v1 not closed at the new effective_from');
IF @before <> (SELECT HASHBYTES('SHA2_256', CONCAT_WS('|', spec_id, item_id, test_method_id, stage_code, partner_id,
    version_no, prefix_limit, limit_min, limit_max, limit_text, uom_id, frequency_code, sampling_type, auto_result_text, test_days,
    coa_display, coa_sequence, coa_limit_text, test_report_active, sequence_no, effective_from, is_active, remark, create_by, create_date))
    FROM lab.t_lab_spec WHERE spec_id = @v1)
    INSERT @fail (msg) VALUES (N'v1 changed beyond effective_to / update_by / update_date (must be immutable)');

/* ---- UPDATE without a business change: no new version */
SET @data = CONCAT(N'{"spec_id":', @v2, N',"limit_max":10,"remark":null,"item_id":', @item, N'}');
EXEC lab.usp_lab_spec_crud @in_vchOperation = N'UPDATE', @in_vchUserId = N'zt_qc', @Data = @data,
     @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
IF @err <> 0 OR (SELECT COUNT(*) FROM lab.t_lab_spec WHERE item_id = @item AND test_method_id = @method) <> 2
    INSERT @fail (msg) VALUES (CONCAT(N'no-change UPDATE created a version or failed: ', @err, N' ', @msg));

/* ---- refusals (error code expected, nothing written) */
DECLARE @case TABLE (no int PRIMARY KEY, op nvarchar(10), data nvarchar(max), expected int);
INSERT @case VALUES
    (1, N'UPDATE', CONCAT(N'{"spec_id":', @v2, N',"test_method_id":', @method2, N'}'), 50121),                       -- key change
    (2, N'UPDATE', CONCAT(N'{"spec_id":', @v1, N',"limit_max":9}'), 50120),                                           -- not current
    (3, N'INSERT', CONCAT(N'{"item_id":', @item, N',"test_method_id":', @method, N',"stage_code":"RM"}'), 50139),     -- duplicate key
    (4, N'INSERT', CONCAT(N'{"item_id":', @item, N',"test_method_id":', @method2, N',"stage_code":"RM","prefix_limit":"<="}'), 50137),
    (5, N'INSERT', CONCAT(N'{"item_id":', @item, N',"test_method_id":', @method2, N',"stage_code":"RM","frequency_code":"1/D"}'), 50135),
    (6, N'INSERT', CONCAT(N'{"item_id":', @item, N',"test_method_id":', @method2, N',"stage_code":"RM","limit_min":5,"limit_max":1}'), 50136),
    (7, N'INSERT', CONCAT(N'{"item_id":-1,"test_method_id":', @method2, N',"stage_code":"RM"}'), 50131),
    (8, N'INSERT', N'not json', 50101),
    (9, N'MERGE',  N'{}', 50100),
    (10, N'DELETE', CONCAT(N'{"spec_id":', @v1, N'}'), 50110);                                                         -- not current
DECLARE @no int, @op nvarchar(10), @expected int, @count_before int = (SELECT COUNT(*) FROM lab.t_lab_spec);
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT no, op, data, expected FROM @case ORDER BY no;
OPEN c; FETCH NEXT FROM c INTO @no, @op, @data, @expected;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @err = NULL;
    EXEC lab.usp_lab_spec_crud @in_vchOperation = @op, @in_vchUserId = N'zt', @Data = @data,
         @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
    IF ISNULL(@err, 0) <> @expected
        INSERT @fail (msg) VALUES (CONCAT(N'refusal case ', @no, N': expected ', @expected, N', got ', @err, N' ', @msg));
    FETCH NEXT FROM c INTO @no, @op, @data, @expected;
END
CLOSE c; DEALLOCATE c;
IF @@TRANCOUNT <> 1 INSERT @fail (msg) VALUES (N'a refusal ended the caller''s transaction');
IF (SELECT COUNT(*) FROM lab.t_lab_spec) <> @count_before INSERT @fail (msg) VALUES (N'a refused call wrote rows');

/* ---- partner-specific spec is a different key */
SET @data = CONCAT(N'{"item_id":', @item, N',"test_method_id":', @method, N',"stage_code":"RM","partner_id":', @partner,
                   N',"prefix_limit":"<=","limit_max":8}');
EXEC lab.usp_lab_spec_crud @in_vchOperation = N'INSERT', @Data = @data,
     @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
IF @err <> 0 INSERT @fail (msg) VALUES (CONCAT(N'partner-specific INSERT failed: ', @err, N' ', @msg));

/* ---- DELETE current, then INSERT again -> version 3 */
SET @data = CONCAT(N'{"spec_id":', @v2, N'}');
EXEC lab.usp_lab_spec_crud @in_vchOperation = N'DELETE', @Data = @data,
     @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
IF @err <> 0 OR NOT EXISTS (SELECT 1 FROM lab.t_lab_spec WHERE spec_id = @v2 AND is_active = 0 AND effective_to IS NOT NULL)
    INSERT @fail (msg) VALUES (CONCAT(N'DELETE did not deactivate: ', @err, N' ', @msg));
SET @data = CONCAT(N'{"item_id":', @item, N',"test_method_id":', @method, N',"stage_code":"RM","prefix_limit":"BETWEEN","limit_min":1,"limit_max":3}');
EXEC lab.usp_lab_spec_crud @in_vchOperation = N'INSERT', @Data = @data,
     @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
IF @err <> 0 OR NOT EXISTS (SELECT 1 FROM lab.t_lab_spec WHERE item_id = @item AND test_method_id = @method AND partner_id IS NULL
                            AND version_no = 3 AND is_active = 1 AND effective_to IS NULL)
    INSERT @fail (msg) VALUES (CONCAT(N'INSERT after DELETE is not version 3: ', @err, N' ', @msg));

/* ---- one current version per key: the unique index refuses a second one */
BEGIN TRY
    SAVE TRANSACTION before_dup;
    INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, version_no, effective_from, create_by)
    VALUES (@item, @method, 'RM', 99, '2026-01-01', N'zt');
    INSERT @fail (msg) VALUES (N'second current version of a key was accepted');
END TRY
BEGIN CATCH
    IF XACT_STATE() = 1 ROLLBACK TRANSACTION before_dup;
END CATCH

/* ---- SELECT: paging, total, filter, sort; an unknown filter field is ignored, not executed */
DECLARE @sel TABLE (spec_id int, item_id int, item_number nvarchar(50), item_name nvarchar(500), item_type varchar(10), test_method_id int,
    method_code varchar(50), test_item_name nvarchar(200), analysis_group varchar(20), result_type varchar(10), stage_code varchar(10),
    partner_id int, partner_code nvarchar(50), partner_name nvarchar(200), version_no smallint, prefix_limit varchar(20), limit_min decimal(18,6),
    limit_max decimal(18,6), limit_text nvarchar(100), uom_id smallint, uom_code varchar(20), frequency_code varchar(20), sampling_type varchar(30),
    auto_result_text nvarchar(100), test_days smallint, coa_display bit, coa_sequence smallint, coa_limit_text nvarchar(100),
    test_report_active bit, sequence_no smallint, effective_from date, effective_to date, is_active bit, is_current bit, remark nvarchar(500),
    create_by nvarchar(40), create_date datetime, update_by nvarchar(40), update_date datetime);
DECLARE @filter nvarchar(max) = N'{"items":[{"field":"item_number","operator":"startsWith","value":"ZT-SPEC"},'
    + N'{"field":"item_id; DROP TABLE lab.t_lab_spec --","operator":"equals","value":"1"}],"quickFilterValues":["loss"]}';
INSERT @sel EXEC lab.usp_lab_spec_crud @in_vchOperation = N'SELECT', @in_intPage = 1, @in_intPageSize = 1, @in_bitCurrentOnly = 0,
     @in_vchFilterModel = @filter, @in_vchSortModel = N'[{"field":"version_no","sort":"desc"}]',
     @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
-- LOD of the test item: general v1, v2, v3 + partner-specific v1 = 4 rows; page size 1 sorted by version desc -> v3
IF @err <> 0 OR @n <> 4 OR (SELECT COUNT(*) FROM @sel) <> 1 OR (SELECT version_no FROM @sel) <> 3
    INSERT @fail (msg) VALUES (CONCAT(N'SELECT all versions: err ', @err, N', total ', @n, N' (expected 4), page rows ',
                                      (SELECT COUNT(*) FROM @sel), N', first version ', (SELECT version_no FROM @sel), N' (expected 3)'));
-- the same request in the shape BS-API-Core forwards (PascalCase, quick filter as one string, empty item while typing)
DELETE @sel;
SET @filter = N'{"Items":[{"Field":"item_number","Operator":"startsWith","Value":"ZT-SPEC","Id":"1"},'
            + N'{"Field":"limit_max","Operator":">","Value":null,"Id":"2"}],"LogicOperator":"and","QuickFilterValues":"loss","QuickFilter":null}';
INSERT @sel EXEC lab.usp_lab_spec_crud @in_vchOperation = N'SELECT', @in_intPage = 1, @in_intPageSize = 1, @in_bitCurrentOnly = 0,
     @in_vchFilterModel = @filter, @in_vchSortModel = N'[{"Field":"version_no","Sort":"desc"}]',
     @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
IF @err <> 0 OR @n <> 4 OR (SELECT version_no FROM @sel) <> 3
    INSERT @fail (msg) VALUES (CONCAT(N'SELECT with the BS-API-Core filter / sort shape: err ', @err, N' ', @msg, N', total ', @n,
                                      N', first version ', (SELECT version_no FROM @sel)));
DELETE @sel;
INSERT @sel EXEC lab.usp_lab_spec_crud @in_vchOperation = N'SELECT', @in_intItemId = @item, @in_vchStageCode = 'RM',
     @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
IF @err <> 0 OR @n <> 2 OR EXISTS (SELECT 1 FROM @sel WHERE is_current = 0)
    INSERT @fail (msg) VALUES (CONCAT(N'SELECT current of the item: expected 2 current specs (general + partner), got ', @n));
IF OBJECT_ID(N'lab.t_lab_spec') IS NULL INSERT @fail (msg) VALUES (N'filter injection executed');

/* ---- role lims_app: procedure yes, direct writes no */
CREATE USER zt_lims_app WITHOUT LOGIN;
ALTER ROLE lims_app ADD MEMBER zt_lims_app;
DECLARE @denied bit = 0, @app_err int;
EXECUTE AS USER = N'zt_lims_app';
BEGIN TRY
    UPDATE lab.t_lab_spec SET remark = N'direct' WHERE spec_id = @v1;
END TRY
BEGIN CATCH
    SET @denied = 1;
END CATCH
SET @data = CONCAT(N'{"item_id":', @item, N',"test_method_id":', @method2, N',"stage_code":"RM","prefix_limit":"<=","limit_max":10000}');
EXEC lab.usp_lab_spec_crud @in_vchOperation = N'INSERT', @in_vchUserId = N'zt_app', @Data = @data,
     @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @app_err OUTPUT;
REVERT;
IF @denied = 0 INSERT @fail (msg) VALUES (N'lims_app could update lab.t_lab_spec directly');
IF @app_err <> 0 INSERT @fail (msg) VALUES (CONCAT(N'lims_app could not use lab.usp_lab_spec_crud: ', @app_err, N' ', @msg));

IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;

IF EXISTS (SELECT 1 FROM mst.t_mst_item WHERE item_number = N'ZT-SPEC-1') OR DATABASE_PRINCIPAL_ID(N'zt_lims_app') IS NOT NULL
    INSERT @fail (msg) VALUES (N'test data left behind');

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'lab/030_spec_versioning: %d violation(s) - see list above', 16, 1, @cnt);
    RETURN;
END
PRINT 'PASS lab/030_spec_versioning';

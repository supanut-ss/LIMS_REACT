/* =====================================================================================
   tests/coa/030_certificate_immutable.sql - phase 7: a customer COA is immutable after approve
     triggers   : REVIEW freezes the printed header and the lines (workflow columns stay writable), APPROVED / CANCELLED
                  freeze everything, rows are never deleted - for every writer (the test runs as dbo)
     snapshot   : changing the source test after approval changes neither the stored line nor the print view
     lims_app   : no INSERT / UPDATE / DELETE on the lines and no DELETE on the header; the procedures still work
                  (ownership chaining)
   Each refused case runs in its own transaction (trigger errors roll the caller's transaction back). Rolled back.
   ===================================================================================== */
SET NOCOUNT ON;
GO
CREATE PROCEDURE #zt_coa_imm_setup
    @in_vchStatus varchar(10), @out_bigId bigint OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @item int, @m int, @s int, @wh int, @tpl int, @r bigint, @t bigint;
    INSERT mst.t_mst_item (item_number, item_name, item_type, create_by) VALUES (N'ZT-IMM-FG', N'zt imm', 'FG', N'zt'); SET @item = SCOPE_IDENTITY();
    INSERT mst.t_mst_location (location_type, location_code, location_name, flow_code, create_by) VALUES ('WH', N'ZT-IMM-W', N'zt', 'FG', N'zt'); SET @wh = SCOPE_IDENTITY();
    INSERT lab.t_lab_test_method (method_code, test_item_name, analysis_group, result_type, create_by) VALUES ('ZT_IMM_M', N'zt imm method', 'CHEMICAL', 'NUMERIC', N'zt'); SET @m = SCOPE_IDENTITY();
    INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, prefix_limit, limit_max, frequency_code, coa_display, coa_sequence, effective_from, create_by)
    VALUES (@item, @m, 'FG', '<=', 10, '1/L', 1, 10, '2026-01-01', N'zt'); SET @s = SCOPE_IDENTITY();
    SET @r = NEXT VALUE FOR lab.seq_receipt_id;
    INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, location_id, lot_number, receive_date, receipt_status, qmr_status, create_by)
    VALUES (@r, N'ZT-IMM-1', 'FG', @item, @wh, N'ZTIMM1', '2026-12-10', 'RELEASED', 'APPROVE', N'zt');
    SET @t = NEXT VALUE FOR lab.seq_test_id;
    INSERT lab.t_lab_test (test_id, receipt_id, spec_id, result_value, judgement, create_by) VALUES (@t, @r, @s, 4, 'PASS', N'zt');
    INSERT coa.t_coa_template (template_code, template_name, create_by) VALUES ('ZTIMM', N'zt imm', N'zt'); SET @tpl = SCOPE_IDENTITY();
    INSERT coa.t_coa_template_item (template_id, line_type, item_id, line_label, line_value, sort_order, create_by)
    VALUES (@tpl, 'PRODUCT', @item, N'ZT IMM', NULL, 0, N'zt'), (@tpl, 'EXTRA', NULL, N'ZT Extra', N'ok', 90, N'zt');
    EXEC coa.usp_coa_certificate_create @in_bigReceiptId = @r, @in_intTemplateId = @tpl, @in_vchUserId = N'zt', @out_bigCertificateId = @out_bigId OUTPUT;
    -- walk the statuses like the workflow does (each step is an allowed change)
    -- compiled in tempdb (other collation): compare the parameter with COLLATE
    IF @in_vchStatus COLLATE Thai_CI_AS IN ('REVIEW', 'APPROVED')
        UPDATE coa.t_coa_certificate SET certificate_status = 'REVIEW' WHERE certificate_id = @out_bigId;
    IF @in_vchStatus COLLATE Thai_CI_AS = 'APPROVED'
        UPDATE coa.t_coa_certificate SET certificate_status = 'APPROVED' WHERE certificate_id = @out_bigId;
    IF @in_vchStatus COLLATE Thai_CI_AS = 'CANCELLED'
        UPDATE coa.t_coa_certificate SET certificate_status = 'CANCELLED' WHERE certificate_id = @out_bigId;
END
GO
SET NOCOUNT ON;
SET XACT_ABORT OFF;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);

/* ---- trigger cases: status before, statement (@id = certificate), expected error (0 = allowed) */
DECLARE @case TABLE (case_no int PRIMARY KEY, status varchar(10), stmt nvarchar(1000), expected int);
INSERT @case VALUES
    (1,  'DRAFT',     N'UPDATE coa.t_coa_certificate SET invoice_no = N''ZT-X'', qty = 5 WHERE certificate_id = @id', 0),
    (2,  'DRAFT',     N'DELETE coa.t_coa_certificate_line WHERE certificate_id = @id; DELETE coa.t_coa_certificate WHERE certificate_id = @id', 50730),
    (3,  'REVIEW',    N'UPDATE coa.t_coa_certificate SET invoice_no = N''ZT-X'' WHERE certificate_id = @id', 50732),
    (4,  'REVIEW',    N'UPDATE coa.t_coa_certificate SET product_name = N''changed'' WHERE certificate_id = @id', 50732),
    (5,  'REVIEW',    N'UPDATE coa.t_coa_certificate SET current_step_id = NULL, remark = N''zt'', update_by = N''zt'', update_date = GETDATE() WHERE certificate_id = @id', 0),
    (6,  'REVIEW',    N'UPDATE coa.t_coa_certificate_line SET result_text = N''9'' WHERE certificate_id = @id', 50733),
    (7,  'REVIEW',    N'DELETE coa.t_coa_certificate_line WHERE certificate_id = @id', 50733),
    (8,  'REVIEW',    N'INSERT coa.t_coa_certificate_line (certificate_id, line_no, line_source, line_label) VALUES (@id, 99, ''EXTRA'', N''zt'')', 50733),
    (9,  'REVIEW',    N'EXEC coa.usp_coa_certificate_line_set @id, 2, N''x'', N''zt''', 50701),
    (10, 'REVIEW',    N'EXEC coa.usp_coa_certificate_build @id, N''zt''', 50701),
    (11, 'APPROVED',  N'UPDATE coa.t_coa_certificate SET remark = N''zt'' WHERE certificate_id = @id', 50731),
    (12, 'APPROVED',  N'UPDATE coa.t_coa_certificate SET certificate_status = ''DRAFT'' WHERE certificate_id = @id', 50731),
    (13, 'APPROVED',  N'UPDATE coa.t_coa_certificate_line SET result_text = N''9'' WHERE certificate_id = @id', 50733),
    (14, 'APPROVED',  N'DELETE coa.t_coa_certificate_line WHERE certificate_id = @id', 50733),
    (15, 'CANCELLED', N'UPDATE coa.t_coa_certificate SET remark = N''zt'' WHERE certificate_id = @id', 50731),
    (16, 'CANCELLED', N'UPDATE coa.t_coa_certificate_line SET result_text = N''9'' WHERE certificate_id = @id', 50733);

DECLARE @no int, @status varchar(10), @stmt nvarchar(1000), @expected int, @err int, @id bigint, @msg nvarchar(400);
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT case_no, status, stmt, expected FROM @case ORDER BY case_no;
OPEN c; FETCH NEXT FROM c INTO @no, @status, @stmt, @expected;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @err = 0; SET @msg = NULL;
    BEGIN TRANSACTION;
    BEGIN TRY
        EXEC #zt_coa_imm_setup @status, @id OUTPUT;
        EXEC sys.sp_executesql @stmt, N'@id bigint', @id = @id;
    END TRY
    BEGIN CATCH
        SET @err = ERROR_NUMBER(); SET @msg = ERROR_MESSAGE();
    END CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    IF @err <> @expected
        INSERT @fail (msg) VALUES (CONCAT(N'case ', @no, N' (', @status, N'): expected ', @expected, N', got ', @err, N' ', @msg));
    FETCH NEXT FROM c INTO @no, @status, @stmt, @expected;
END
CLOSE c; DEALLOCATE c;

/* ---- snapshot: the approved certificate does not follow later changes of the lab data */
BEGIN TRANSACTION;
EXEC #zt_coa_imm_setup 'APPROVED', @id OUTPUT;
UPDATE t SET result_value = 9.5
FROM lab.t_lab_test t JOIN lab.t_lab_receipt r ON r.receipt_id = t.receipt_id WHERE r.receipt_number = N'ZT-IMM-1';
IF NOT EXISTS (SELECT 1 FROM coa.t_coa_certificate_line WHERE certificate_id = @id AND line_no = 1 AND result_text = N'4')
   OR NOT EXISTS (SELECT 1 FROM coa.v_coa_certificate_print WHERE certificate_id = @id AND line_no = 1 AND result_text = N'4' AND spec_text = N'<= 10')
    INSERT @fail (msg) VALUES (N'snapshot: the approved line / print view changed with the source test');
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

/* ---- lims_app: lines only through the procedures, no deletes */
IF DATABASE_PRINCIPAL_ID(N'lims_app') IS NULL
    INSERT @fail (msg) VALUES (N'role lims_app missing');
ELSE
BEGIN
    BEGIN TRANSACTION;
    EXEC #zt_coa_imm_setup 'DRAFT', @id OUTPUT;
    CREATE USER zt_coa_app WITHOUT LOGIN;
    ALTER ROLE lims_app ADD MEMBER zt_coa_app;
    DECLARE @perm TABLE (case_no int PRIMARY KEY, stmt nvarchar(1000), allowed bit);
    INSERT @perm VALUES
        (1, N'INSERT coa.t_coa_certificate_line (certificate_id, line_no, line_source, line_label) VALUES (@id, 99, ''EXTRA'', N''zt'')', 0),
        (2, N'UPDATE coa.t_coa_certificate_line SET result_text = N''9'' WHERE certificate_id = @id', 0),
        (3, N'DELETE coa.t_coa_certificate_line WHERE certificate_id = @id', 0),
        (4, N'DELETE coa.t_coa_certificate WHERE certificate_id = -1', 0),
        (5, N'UPDATE coa.t_coa_certificate SET invoice_no = N''ZT-APP'' WHERE certificate_id = @id', 1),
        (6, N'EXEC coa.usp_coa_certificate_line_set @id, 2, N''by app'', N''zt''', 1),
        (7, N'EXEC coa.usp_coa_certificate_build @id, N''zt''', 1),
        (8, N'DECLARE @x nvarchar(200); SELECT TOP (1) @x = result_text FROM coa.v_coa_certificate_print WHERE certificate_id = @id', 1),
        (9, N'DECLARE @x bit; SELECT TOP (1) @x = is_complete FROM coa.fn_coa_certificate_check(@id)', 1);
    DECLARE @allowed bit, @ok bit;
    DECLARE p CURSOR LOCAL FAST_FORWARD FOR SELECT case_no, stmt, allowed FROM @perm ORDER BY case_no;
    OPEN p; FETCH NEXT FROM p INTO @no, @stmt, @allowed;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        SET @ok = 1; SET @msg = NULL;
        EXECUTE AS USER = N'zt_coa_app';
        BEGIN TRY
            EXEC sys.sp_executesql @stmt, N'@id bigint', @id = @id;
        END TRY
        BEGIN CATCH
            SET @ok = 0; SET @msg = ERROR_MESSAGE();
        END CATCH
        REVERT;
        IF @ok <> @allowed
            INSERT @fail (msg) VALUES (CONCAT(N'lims_app case ', @no, N': expected ', IIF(@allowed = 1, N'allowed', N'denied'),
                                              N', got ', IIF(@ok = 1, N'allowed', CONCAT(N'denied (', @msg, N')'))));
        FETCH NEXT FROM p INTO @no, @stmt, @allowed;
    END
    CLOSE p; DEALLOCATE p;
    IF NOT EXISTS (SELECT 1 FROM coa.t_coa_certificate_line WHERE certificate_id = @id AND line_label = N'ZT Extra' AND result_text = N'by app')
        INSERT @fail (msg) VALUES (N'lims_app: result entered through the procedure was lost by the rebuild');
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
END

IF DATABASE_PRINCIPAL_ID(N'zt_coa_app') IS NOT NULL INSERT @fail (msg) VALUES (N'test user left behind');
IF EXISTS (SELECT 1 FROM coa.t_coa_template WHERE template_code LIKE 'ZT%') INSERT @fail (msg) VALUES (N'test data left behind');

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'coa/030_certificate_immutable: %d violation(s) - see list above', 16, 1, @cnt);
END
ELSE
    PRINT N'PASS coa/030_certificate_immutable';

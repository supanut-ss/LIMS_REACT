/* =====================================================================================
   tests/coa/050_certificate_crud.sql - coa.usp_coa_certificate_crud (enhanced SP contract for the certificate screens;
   dynamic CRUD cannot write the trigger-protected tables). SELECT with filters, INSERT through the create procedure,
   UPDATE of the printed header only while DRAFT / RECHECK (absent key = keep, template change rebuilds the lines),
   DELETE refused; refusals come back as error codes and leave the caller's transaction usable. Rolled back.
   ===================================================================================== */
SET NOCOUNT ON;
GO
CREATE PROCEDURE #zt_coa_crud_setup
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @item int, @other int, @m int, @s int, @wh int, @t1 int, @t2 int, @t3 int, @r bigint, @t bigint;
    INSERT mst.t_mst_item (item_number, item_name, item_type, create_by) VALUES (N'ZT-CRUD-FG', N'zt crud', 'FG', N'zt'); SET @item = SCOPE_IDENTITY();
    INSERT mst.t_mst_item (item_number, item_name, item_type, create_by) VALUES (N'ZT-CRUD-X', N'zt other', 'FG', N'zt'); SET @other = SCOPE_IDENTITY();
    INSERT mst.t_mst_location (location_type, location_code, location_name, flow_code, create_by) VALUES ('WH', N'ZT-CRUD-W', N'zt', 'FG', N'zt'); SET @wh = SCOPE_IDENTITY();
    INSERT lab.t_lab_test_method (method_code, test_item_name, analysis_group, result_type, create_by) VALUES ('ZT_CRUD_M', N'zt crud method', 'CHEMICAL', 'NUMERIC', N'zt'); SET @m = SCOPE_IDENTITY();
    INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, prefix_limit, limit_max, frequency_code, coa_display, coa_sequence, effective_from, create_by)
    VALUES (@item, @m, 'FG', '<=', 10, '1/L', 1, 10, '2026-01-01', N'zt'); SET @s = SCOPE_IDENTITY();
    SET @r = NEXT VALUE FOR lab.seq_receipt_id;
    INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, location_id, lot_number, receive_date, receipt_status, qmr_status, create_by)
    VALUES (@r, N'ZT-CRUD-1', 'FG', @item, @wh, N'ZTCRUD1', '2026-12-10', 'RELEASED', 'APPROVE', N'zt');
    SET @t = NEXT VALUE FOR lab.seq_test_id;
    INSERT lab.t_lab_test (test_id, receipt_id, spec_id, result_value, judgement, create_by) VALUES (@t, @r, @s, 2, 'PASS', N'zt');
    INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, location_id, lot_number, receive_date, create_by)
    VALUES (NEXT VALUE FOR lab.seq_receipt_id, N'ZT-CRUD-2', 'FG', @item, @wh, N'ZTCRUD2', '2026-12-11', N'zt');
    INSERT coa.t_coa_template (template_code, template_name, create_by) VALUES ('ZTCRUD1', N'zt crud 1', N'zt'); SET @t1 = SCOPE_IDENTITY();
    INSERT coa.t_coa_template (template_code, template_name, create_by) VALUES ('ZTCRUD2', N'zt crud 2', N'zt'); SET @t2 = SCOPE_IDENTITY();
    INSERT coa.t_coa_template (template_code, template_name, create_by) VALUES ('ZTCRUD3', N'zt crud 3', N'zt'); SET @t3 = SCOPE_IDENTITY();
    INSERT coa.t_coa_template_item (template_id, line_type, item_id, line_label, line_value, sort_order, create_by)
    VALUES (@t1, 'PRODUCT', @item, N'ZT ONE', NULL, 0, N'zt'),
           (@t2, 'PRODUCT', @item, N'ZT TWO', NULL, 0, N'zt'), (@t2, 'EXTRA', NULL, N'ZT Two extra', N'yes', 90, N'zt'),
           (@t3, 'PRODUCT', @other, N'ZT THREE', NULL, 0, N'zt');
END
GO
SET NOCOUNT ON;
SET XACT_ABORT OFF;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);
DECLARE @n int, @msg nvarchar(4000), @err int, @data nvarchar(max);

BEGIN TRANSACTION;
EXEC #zt_coa_crud_setup;
DECLARE @r1 bigint = (SELECT receipt_id FROM lab.t_lab_receipt WHERE receipt_number = N'ZT-CRUD-1');
DECLARE @t1 int = (SELECT template_id FROM coa.t_coa_template WHERE template_code = 'ZTCRUD1'),
        @t2 int = (SELECT template_id FROM coa.t_coa_template WHERE template_code = 'ZTCRUD2'),
        @t3 int = (SELECT template_id FROM coa.t_coa_template WHERE template_code = 'ZTCRUD3');

/* ---- INSERT */
SET @data = CONCAT(N'{"receipt_id":', @r1, N',"template_id":', @t1, N',"issue_date":"2026-12-15T00:00:00","invoice_no":"ZT-I1","packing_size":"10 kg","qty":3}');
EXEC coa.usp_coa_certificate_crud @in_vchOperation = N'INSERT', @in_vchUserId = N'zt_issuer', @Data = @data,
     @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
DECLARE @c bigint = (SELECT certificate_id FROM coa.t_coa_certificate WHERE receipt_id = @r1);
IF @err <> 0 OR @n <> 1 OR @msg NOT LIKE N'OK COA%'
   OR NOT EXISTS (SELECT 1 FROM coa.t_coa_certificate WHERE certificate_id = @c AND issue_date = '2026-12-15' AND invoice_no = N'ZT-I1'
                  AND packing_size = N'10 kg' AND qty = 3 AND product_name = N'ZT ONE' AND create_by = N'zt_issuer')
    INSERT @fail (msg) VALUES (CONCAT(N'INSERT: ', @err, N' ', @msg));

/* ---- SELECT with the receipt filter and a grid filter */
DECLARE @rows TABLE (certificate_id bigint, certificate_number nvarchar(30), certificate_status varchar(10), current_step_id int, step_code varchar(30),
    step_name nvarchar(100), receipt_id bigint, receipt_number nvarchar(30), stage_code varchar(10), item_id int, item_number nvarchar(50),
    item_name nvarchar(200), lot_number nvarchar(50), location_id int, location_code nvarchar(50), line_code nvarchar(20), template_id int,
    template_code varchar(50), template_name nvarchar(200), report_code varchar(50), customer_id int, customer_code nvarchar(50),
    customer_name nvarchar(200), issue_date date, invoice_no nvarchar(50), packing_size nvarchar(50), qty decimal(18,4), uom_id smallint,
    uom_code varchar(20), product_name nvarchar(200), mfg_date date, expiry_date date, remark nvarchar(500), create_by nvarchar(40),
    create_date datetime, update_by nvarchar(40), update_date datetime);
INSERT @rows
EXEC coa.usp_coa_certificate_crud @in_intReceiptId = @r1, @in_vchFilterModel = N'{"items":[{"field":"invoice_no","operator":"contains","value":"I1"}]}',
     @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
IF @err <> 0 OR @n <> 1 OR (SELECT COUNT(*) FROM @rows WHERE certificate_id = @c AND template_code = 'ZTCRUD1') <> 1
    INSERT @fail (msg) VALUES (CONCAT(N'SELECT: ', @err, N' ', @msg, N' rows ', @n));

/* ---- UPDATE: sent keys only, absent keys keep their value */
SET @data = CONCAT(N'{"certificate_id":', @c, N',"invoice_no":"ZT-I2","qty":4.5}');
EXEC coa.usp_coa_certificate_crud @in_vchOperation = N'UPDATE', @in_vchUserId = N'zt_issuer2', @Data = @data,
     @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
IF @err <> 0 OR NOT EXISTS (SELECT 1 FROM coa.t_coa_certificate WHERE certificate_id = @c AND invoice_no = N'ZT-I2' AND qty = 4.5
                            AND packing_size = N'10 kg' AND issue_date = '2026-12-15' AND update_by = N'zt_issuer2')
    INSERT @fail (msg) VALUES (CONCAT(N'UPDATE sent keys: ', @err, N' ', @msg));

/* ---- UPDATE template -> lines rebuilt with the new template's extra line */
SET @data = CONCAT(N'{"certificate_id":', @c, N',"template_id":', @t2, N'}');
EXEC coa.usp_coa_certificate_crud @in_vchOperation = N'UPDATE', @in_vchUserId = N'zt_issuer', @Data = @data,
     @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
IF @err <> 0 OR NOT EXISTS (SELECT 1 FROM coa.t_coa_certificate_line WHERE certificate_id = @c AND line_label = N'ZT Two extra' AND result_text = N'yes')
    INSERT @fail (msg) VALUES (CONCAT(N'UPDATE template must rebuild the lines: ', @err, N' ', @msg));

/* ---- refusals that leave the caller's transaction usable */
SET @data = CONCAT(N'{"certificate_id":', @c, N',"template_id":', @t3, N'}');
EXEC coa.usp_coa_certificate_crud @in_vchOperation = N'UPDATE', @in_vchUserId = N'zt', @Data = @data,
     @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
IF @err <> 50712 OR XACT_STATE() <> 1 OR NOT EXISTS (SELECT 1 FROM coa.t_coa_certificate WHERE certificate_id = @c AND template_id = @t2)
    INSERT @fail (msg) VALUES (CONCAT(N'UPDATE to a template without the item: expected 50712 and no change, got ', @err));
UPDATE coa.t_coa_certificate SET certificate_status = 'REVIEW' WHERE certificate_id = @c;
SET @data = CONCAT(N'{"certificate_id":', @c, N',"invoice_no":"ZT-X"}');
EXEC coa.usp_coa_certificate_crud @in_vchOperation = N'UPDATE', @in_vchUserId = N'zt', @Data = @data,
     @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
IF @err <> 50741 OR XACT_STATE() <> 1 OR NOT EXISTS (SELECT 1 FROM coa.t_coa_certificate WHERE certificate_id = @c AND invoice_no = N'ZT-I2')
    INSERT @fail (msg) VALUES (CONCAT(N'UPDATE of a REVIEW certificate: expected 50741, got ', @err));
EXEC coa.usp_coa_certificate_crud @in_vchOperation = N'DELETE', @Data = @data, @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
IF @err <> 50740 INSERT @fail (msg) VALUES (CONCAT(N'DELETE: expected 50740, got ', @err));
EXEC coa.usp_coa_certificate_crud @in_vchOperation = N'MERGE', @Data = @data, @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
IF @err <> 50100 INSERT @fail (msg) VALUES (CONCAT(N'unknown operation: expected 50100, got ', @err));
EXEC coa.usp_coa_certificate_crud @in_vchOperation = N'UPDATE', @Data = N'not json', @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
IF @err <> 50101 INSERT @fail (msg) VALUES (CONCAT(N'bad JSON: expected 50101, got ', @err));
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

/* ---- INSERT for a lot that is not released: error code, in its own transaction (the create refusal dooms it) */
BEGIN TRANSACTION;
EXEC #zt_coa_crud_setup;
SET @data = CONCAT(N'{"receipt_id":', (SELECT receipt_id FROM lab.t_lab_receipt WHERE receipt_number = N'ZT-CRUD-2'),
                   N',"template_id":', (SELECT template_id FROM coa.t_coa_template WHERE template_code = 'ZTCRUD1'), N'}');
SET @err = NULL;
BEGIN TRY
    -- the doomed transaction is rolled back inside the call; the caller then gets error 266 (count mismatch) - expected here
    EXEC coa.usp_coa_certificate_crud @in_vchOperation = N'INSERT', @in_vchUserId = N'zt', @Data = @data,
         @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() <> 266 INSERT @fail (msg) VALUES (CONCAT(N'INSERT for a lot not released raised ', ERROR_NUMBER(), N' ', ERROR_MESSAGE()));
END CATCH
IF ISNULL(@err, 0) <> 50702 INSERT @fail (msg) VALUES (CONCAT(N'INSERT for a lot not released: expected 50702, got ', @err, N' ', @msg));
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

IF EXISTS (SELECT 1 FROM coa.t_coa_template WHERE template_code LIKE 'ZTCRUD%') INSERT @fail (msg) VALUES (N'test data left behind');

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'coa/050_certificate_crud: %d violation(s) - see list above', 16, 1, @cnt);
END
ELSE
    PRINT N'PASS coa/050_certificate_crud';

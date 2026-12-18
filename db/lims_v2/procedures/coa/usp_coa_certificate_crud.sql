/* =====================================================================================
   coa.usp_coa_certificate_crud - customer COA headers through the BS-Platform enhanced SP contract (BSDataGrid SP mode,
   decision D3), like lab.usp_lab_spec_crud. Contract: @in_vchOperation SELECT / INSERT / UPDATE / DELETE, paging,
   @in_vchUserId, @in_vchSortModel, @in_vchFilterModel, @Data (row JSON); @out_intRowCount, @out_vchMessage,
   @out_intErrorCode (0 = success). Custom parameters: @in_intReceiptId (bigint; the platform maps only int/vch/dec/bit/dt... name prefixes), @in_vchStatus.

   Why an SP and not dynamic CRUD: the immutability triggers on coa.t_coa_certificate(_line) make SQL Server refuse
   the DynamicController statements (INSERT / UPDATE ... OUTPUT INSERTED.* without INTO is not allowed on a table with
   triggers), so the screens write certificates only here and lines only through coa.usp_coa_certificate_line_set.
     SELECT  rows of coa.v_coa_certificate (grid filter / sort through mst.usp_com_grid_build)
     INSERT  coa.usp_coa_certificate_create (receipt_id, template_id, issue_date, invoice_no, packing_size, qty, uom_id,
             remark); returns the new row. The API then runs the CUSTOMER_COA transition CREATE.
     UPDATE  printed header while DRAFT / RECHECK only (issue_date, invoice_no, packing_size, qty, uom_id, product_name,
             mfg_date, expiry_date, remark, template_id); an absent key keeps the value; a new template must list the
             item and rebuilds the lines
     DELETE  refused - a certificate is cancelled through the workflow (DELETE / REJECT action)
   Errors: 50100 unknown operation, 50101 @Data not JSON, 50740 delete refused, 50741 not DRAFT / RECHECK or not found,
           50712 template not active / not for the item, and the errors of coa.usp_coa_certificate_create.
   ===================================================================================== */
CREATE OR ALTER PROCEDURE coa.usp_coa_certificate_crud
    @in_vchOperation    nvarchar(10)   = N'SELECT',
    @in_intPage         int            = 1,
    @in_intPageSize     int            = 25,
    @in_vchUserId       nvarchar(40)   = NULL,
    @in_vchSortModel    nvarchar(max)  = NULL,
    @in_vchFilterModel  nvarchar(max)  = NULL,
    @in_intReceiptId    bigint         = NULL,
    @in_vchStatus       varchar(10)    = NULL,
    @Data               nvarchar(max)  = NULL,
    @out_intRowCount    int            = 0  OUTPUT,
    @out_vchMessage     nvarchar(4000) = N'' OUTPUT,
    @out_intErrorCode   int            = 0  OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @out_intRowCount = 0; SET @out_vchMessage = N''; SET @out_intErrorCode = 0;

    DECLARE @tc int = @@TRANCOUNT;
    DECLARE @op nvarchar(10) = UPPER(LTRIM(RTRIM(ISNULL(@in_vchOperation, N'SELECT'))));
    DECLARE @user nvarchar(40) = ISNULL(NULLIF(@in_vchUserId, N''), N'system');
    DECLARE @cols nvarchar(max) = N'certificate_id, certificate_number, certificate_status, current_step_id, step_code, step_name, receipt_id,
       receipt_number, stage_code, item_id, item_number, item_name, lot_number, location_id, location_code, line_code, template_id,
       template_code, template_name, report_code, customer_id, customer_code, customer_name, issue_date, invoice_no, packing_size, qty,
       uom_id, uom_code, product_name, mfg_date, expiry_date, remark, create_by, create_date, update_by, update_date';

    BEGIN TRY
        /* =============================== SELECT =============================== */
        IF @op = N'SELECT'
        BEGIN
            DECLARE @page int = CASE WHEN ISNULL(@in_intPage, 1) < 1 THEN 1 ELSE @in_intPage END;
            DECLARE @size int = CASE WHEN ISNULL(@in_intPageSize, 25) < 1 THEN 25 WHEN @in_intPageSize > 1000 THEN 1000 ELSE @in_intPageSize END;
            DECLARE @where nvarchar(max) = N' WHERE 1 = 1', @grid_where nvarchar(max), @order nvarchar(max), @filter nvarchar(max);
            IF @in_intReceiptId IS NOT NULL SET @where += N' AND receipt_id = @receipt';
            IF @in_vchStatus IS NOT NULL    SET @where += N' AND certificate_status = @status';
            EXEC mst.usp_com_grid_build @in_vchObject = N'coa.v_coa_certificate',
                 @in_vchFilterModel = @in_vchFilterModel, @in_vchSortModel = @in_vchSortModel,
                 @in_vchDefaultOrder = N'issue_date DESC, certificate_id DESC',
                 @in_vchQuickColumns = N'certificate_number, receipt_number, item_number, item_name, lot_number, customer_name, invoice_no',
                 @out_vchWhere = @grid_where OUTPUT, @out_vchOrder = @order OUTPUT, @out_vchFilter = @filter OUTPUT;
            SET @where += @grid_where;
            DECLARE @sql nvarchar(max) = N'SELECT @n = COUNT(*) FROM coa.v_coa_certificate' + @where;
            EXEC sys.sp_executesql @sql, N'@receipt bigint, @status varchar(10), @filter nvarchar(max), @n int OUTPUT',
                                   @receipt = @in_intReceiptId, @status = @in_vchStatus, @filter = @filter, @n = @out_intRowCount OUTPUT;
            DECLARE @skip int = (@page - 1) * @size;
            SET @sql = N'SELECT ' + @cols + N' FROM coa.v_coa_certificate' + @where + N' ORDER BY ' + @order
                     + N' OFFSET @skip ROWS FETCH NEXT @take ROWS ONLY;';
            EXEC sys.sp_executesql @sql, N'@receipt bigint, @status varchar(10), @filter nvarchar(max), @skip int, @take int',
                                   @receipt = @in_intReceiptId, @status = @in_vchStatus, @filter = @filter, @skip = @skip, @take = @size;
            SET @out_vchMessage = N'OK';
            RETURN;
        END

        IF @op NOT IN (N'INSERT', N'UPDATE', N'DELETE')
        BEGIN
            SET @out_intErrorCode = 50100; SET @out_vchMessage = CONCAT(N'Unknown operation ', @op); RETURN;
        END
        IF @op = N'DELETE'
        BEGIN
            SET @out_intErrorCode = 50740;
            SET @out_vchMessage = N'A customer COA is never deleted - cancel it through the workflow'; RETURN;
        END
        IF ISJSON(@Data) <> 1
        BEGIN
            SET @out_intErrorCode = 50101; SET @out_vchMessage = N'@Data must be the row as JSON'; RETURN;
        END

        DECLARE @sent TABLE (k sysname PRIMARY KEY);
        INSERT @sent SELECT DISTINCT [key] FROM OPENJSON(@Data);
        DECLARE @r TABLE (certificate_id bigint, receipt_id bigint, template_id int, issue_date date, invoice_no nvarchar(50),
                          packing_size nvarchar(50), qty decimal(18,4), uom_id smallint, product_name nvarchar(200), mfg_date date,
                          expiry_date date, remark nvarchar(500));
        INSERT @r
        SELECT certificate_id, receipt_id, template_id, TRY_CONVERT(date, LEFT(issue_date, 10)), NULLIF(invoice_no, N''),
               NULLIF(packing_size, N''), qty, uom_id, NULLIF(product_name, N''), TRY_CONVERT(date, LEFT(mfg_date, 10)),
               TRY_CONVERT(date, LEFT(expiry_date, 10)), NULLIF(remark, N'')
        FROM OPENJSON(@Data) WITH (certificate_id bigint, receipt_id bigint, template_id int, issue_date nvarchar(40),
             invoice_no nvarchar(50), packing_size nvarchar(50), qty decimal(18,4), uom_id smallint, product_name nvarchar(200),
             mfg_date nvarchar(40), expiry_date nvarchar(40), remark nvarchar(500));

        DECLARE @id bigint;

        /* =============================== INSERT =============================== */
        IF @op = N'INSERT'
        BEGIN
            DECLARE @receipt bigint, @template int, @issue date, @inv nvarchar(50), @pack nvarchar(50), @qty decimal(18,4),
                    @uom smallint, @remark nvarchar(500), @number nvarchar(30);
            SELECT @receipt = receipt_id, @template = template_id, @issue = issue_date, @inv = invoice_no, @pack = packing_size,
                   @qty = qty, @uom = uom_id, @remark = remark
            FROM @r;
            EXEC coa.usp_coa_certificate_create @in_bigReceiptId = @receipt, @in_intTemplateId = @template, @in_dtIssueDate = @issue,
                 @in_vchInvoiceNo = @inv, @in_vchPackingSize = @pack, @in_decQty = @qty, @in_intUomId = @uom, @in_vchRemark = @remark,
                 @in_vchUserId = @user, @out_bigCertificateId = @id OUTPUT, @out_vchCertificateNumber = @number OUTPUT;
            SET @sql = N'SELECT ' + @cols + N' FROM coa.v_coa_certificate WHERE certificate_id = @id;';
            EXEC sys.sp_executesql @sql, N'@id bigint', @id = @id;
            SET @out_intRowCount = 1; SET @out_vchMessage = CONCAT(N'OK ', @number);
            RETURN;
        END

        /* =============================== UPDATE =============================== */
        SET @id = (SELECT certificate_id FROM @r);
        BEGIN TRANSACTION;
        SAVE TRANSACTION coa_crud;          -- a refusal undoes only this call, not the caller's transaction
        DECLARE @status varchar(10), @old_template int, @item int;
        SELECT @status = c.certificate_status, @old_template = c.template_id, @item = rc.item_id
        FROM coa.t_coa_certificate c WITH (UPDLOCK, HOLDLOCK)
        JOIN lab.t_lab_receipt rc ON rc.receipt_id = c.receipt_id
        WHERE c.certificate_id = @id;
        IF @status IS NULL OR @status NOT IN ('DRAFT', 'RECHECK')
        BEGIN
            ROLLBACK TRANSACTION coa_crud; COMMIT TRANSACTION;
            SET @out_intErrorCode = 50741; SET @out_vchMessage = N'Only a DRAFT or RECHECK certificate can be changed'; RETURN;
        END
        DECLARE @new_template int = CASE WHEN EXISTS (SELECT 1 FROM @sent WHERE k = N'template_id') THEN (SELECT template_id FROM @r) ELSE @old_template END;
        IF ISNULL(@new_template, -1) <> ISNULL(@old_template, -1)
           AND NOT EXISTS (SELECT 1 FROM coa.t_coa_template t
                           JOIN coa.t_coa_template_item ti ON ti.template_id = t.template_id AND ti.line_type = 'PRODUCT' AND ti.item_id = @item
                           WHERE t.template_id = @new_template AND t.is_active = 1)
        BEGIN
            ROLLBACK TRANSACTION coa_crud; COMMIT TRANSACTION;
            SET @out_intErrorCode = 50712; SET @out_vchMessage = N'The template is not active or does not list the item'; RETURN;
        END

        UPDATE c
           SET issue_date   = CASE WHEN EXISTS (SELECT 1 FROM @sent WHERE k = N'issue_date')   THEN ISNULL(r.issue_date, c.issue_date) ELSE c.issue_date END,
               invoice_no   = CASE WHEN EXISTS (SELECT 1 FROM @sent WHERE k = N'invoice_no')   THEN r.invoice_no   ELSE c.invoice_no END,
               packing_size = CASE WHEN EXISTS (SELECT 1 FROM @sent WHERE k = N'packing_size') THEN r.packing_size ELSE c.packing_size END,
               qty          = CASE WHEN EXISTS (SELECT 1 FROM @sent WHERE k = N'qty')          THEN r.qty          ELSE c.qty END,
               uom_id       = CASE WHEN EXISTS (SELECT 1 FROM @sent WHERE k = N'uom_id')       THEN r.uom_id       ELSE c.uom_id END,
               product_name = CASE WHEN EXISTS (SELECT 1 FROM @sent WHERE k = N'product_name') THEN r.product_name ELSE c.product_name END,
               mfg_date     = CASE WHEN EXISTS (SELECT 1 FROM @sent WHERE k = N'mfg_date')     THEN r.mfg_date     ELSE c.mfg_date END,
               expiry_date  = CASE WHEN EXISTS (SELECT 1 FROM @sent WHERE k = N'expiry_date')  THEN r.expiry_date  ELSE c.expiry_date END,
               remark       = CASE WHEN EXISTS (SELECT 1 FROM @sent WHERE k = N'remark')       THEN r.remark       ELSE c.remark END,
               template_id  = @new_template,
               update_by    = @user,
               update_date  = GETDATE()
        FROM coa.t_coa_certificate c CROSS JOIN @r r
        WHERE c.certificate_id = @id;

        IF ISNULL(@new_template, -1) <> ISNULL(@old_template, -1)
            EXEC coa.usp_coa_certificate_build @in_bigCertificateId = @id, @in_vchUserId = @user;
        COMMIT TRANSACTION;

        SET @sql = N'SELECT ' + @cols + N' FROM coa.v_coa_certificate WHERE certificate_id = @id;';
        EXEC sys.sp_executesql @sql, N'@id bigint', @id = @id;
        SET @out_intRowCount = 1; SET @out_vchMessage = N'OK';
    END TRY
    BEGIN CATCH
        IF XACT_STATE() = -1 OR @@TRANCOUNT > @tc ROLLBACK TRANSACTION;   -- doomed, or opened by this call
        SET @out_intErrorCode = ERROR_NUMBER();
        SET @out_vchMessage = ERROR_MESSAGE();
    END CATCH
END
GO

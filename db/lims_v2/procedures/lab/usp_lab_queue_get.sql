/* =====================================================================================
   lab.usp_lab_queue_get - work queues of the RM / lab / production / customer COA screens in BSDataGrid SP mode (decision D3), scoped by location
   (BR-14: mst.v_mst_user_location_scope of @in_vchUserId, which the platform fills from the token).

   @in_vchQueue  view                               rows
   WH_RECEIVE    lab.v_lab_queue_wh_receive         RM / PM / JP lots at RM_RECEIPT.WH_RECEIVE
   WH_SUPERVISOR lab.v_lab_queue_wh_supervisor      ... WH_SUPERVISOR
   QC_CENTER     lab.v_lab_queue_qc_center          ... QC_CENTER
   QMR           lab.v_lab_queue_qmr                ... QMR without decision
   TESTER / REVIEWER / SUPERVISOR  lab.v_lab_queue_tester / _reviewer / _supervisor   open tests (all stages)
   QC_COA / QC_SUPERVISOR / QA_COA / QA_SUPERVISOR lab.v_lab_queue_coa_review (+ step_code)  open supplier COA reviews
   Scope (BR-14 as legacy applies it): only the warehouse queues are scoped - receivers / supervisors see the lots of the
   warehouses they are mapped to (a user without a mapped location sees nothing there); the lab queues (QC Center, tests,
   COA review, QMR) are not scoped by location. ADMIN sees every row. Phase 7 adds the customer COA queues COA_CREATE /
   COA_REVIEW / COA_APPROVE (coa.v_coa_queue_create / _review / _approve, not scoped). Phase 6 scopes the production receive /
   supervisor and process-control queues the same way; the swab / waste-water queues of phase 8 add
   their own scoped entries. The view, the step filter and the scope flag come from the table below - never from the
   request; grid filter / sort through mst.usp_com_grid_build (columns of the view, values as parameters).
   Only SELECT: actions on queue rows are workflow transitions in the LIMS API.
   ===================================================================================== */
CREATE OR ALTER PROCEDURE lab.usp_lab_queue_get
    @in_vchOperation    nvarchar(10)   = N'SELECT',
    @in_intPage         int            = 1,
    @in_intPageSize     int            = 25,
    @in_vchUserId       nvarchar(40)   = NULL,
    @in_vchSortModel    nvarchar(max)  = NULL,
    @in_vchFilterModel  nvarchar(max)  = NULL,
    @in_vchQueue        varchar(30)    = NULL,
    @out_intRowCount    int            = 0  OUTPUT,
    @out_vchMessage     nvarchar(4000) = N'' OUTPUT,
    @out_intErrorCode   int            = 0  OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @out_intRowCount = 0; SET @out_vchMessage = N''; SET @out_intErrorCode = 0;

    BEGIN TRY
        IF UPPER(ISNULL(@in_vchOperation, N'SELECT')) <> N'SELECT'
        BEGIN
            SET @out_intErrorCode = 50400; SET @out_vchMessage = N'Queues are read-only - act through the workflow'; RETURN;
        END

        DECLARE @q TABLE (queue varchar(30) PRIMARY KEY, view_name nvarchar(300), step_filter nvarchar(100) NULL,
                          default_order nvarchar(300), quick_columns nvarchar(500), is_scoped bit DEFAULT 0);
        INSERT @q (queue, view_name, step_filter, default_order, quick_columns) VALUES
            ('WH_RECEIVE',    N'lab.v_lab_queue_wh_receive',    NULL, N'receive_date, receipt_number',
             N'receipt_number, item_number, item_name, lot_number, partner_name, inbound_order_number'),
            ('WH_SUPERVISOR', N'lab.v_lab_queue_wh_supervisor', NULL, N'receive_date, receipt_number',
             N'receipt_number, item_number, item_name, lot_number, partner_name, inbound_order_number'),
            ('QC_CENTER',     N'lab.v_lab_queue_qc_center',     NULL, N'receive_date, receipt_number',
             N'receipt_number, item_number, item_name, lot_number, partner_name'),
            ('QMR',           N'lab.v_lab_queue_qmr',           NULL, N'receive_date, receipt_number',
             N'receipt_number, item_number, item_name, lot_number, partner_name'),
            ('TESTER',        N'lab.v_lab_queue_tester',        NULL, N'due_date, create_date, test_id',
             N'receipt_number, item_number, item_name, lot_number, method_code, test_item_name, sample_number'),
            ('REVIEWER',      N'lab.v_lab_queue_reviewer',      NULL, N'due_date, create_date, test_id',
             N'receipt_number, item_number, item_name, lot_number, method_code, test_item_name, sample_number'),
            ('SUPERVISOR',    N'lab.v_lab_queue_supervisor',    NULL, N'due_date, create_date, test_id',
             N'receipt_number, item_number, item_name, lot_number, method_code, test_item_name, sample_number'),
            ('QC_COA',        N'lab.v_lab_queue_coa_review',    N' AND step_code = ''QC_COA''',        N'receive_date, receipt_number',
             N'receipt_number, item_number, item_name, lot_number, partner_name'),
            ('QC_SUPERVISOR', N'lab.v_lab_queue_coa_review',    N' AND step_code = ''QC_SUPERVISOR''', N'receive_date, receipt_number',
             N'receipt_number, item_number, item_name, lot_number, partner_name'),
            ('QA_COA',        N'lab.v_lab_queue_coa_review',    N' AND step_code = ''QA_COA''',        N'receive_date, receipt_number',
             N'receipt_number, item_number, item_name, lot_number, partner_name'),
            ('QA_SUPERVISOR', N'lab.v_lab_queue_coa_review',    N' AND step_code = ''QA_SUPERVISOR''', N'receive_date, receipt_number',
             N'receipt_number, item_number, item_name, lot_number, partner_name'),
            -- phase 6: Bulk / FG receipt screens and process control
            ('BULK_PROD_RECEIVE',    N'lab.v_lab_queue_bulk_prod_receive',    NULL, N'receive_date, receipt_number',
             N'receipt_number, item_number, item_name, lot_number, location_code, line_code'),
            ('BULK_PROD_SUPERVISOR', N'lab.v_lab_queue_bulk_prod_supervisor', NULL, N'receive_date, receipt_number',
             N'receipt_number, item_number, item_name, lot_number, location_code, line_code'),
            ('BULK_QC_CENTER',       N'lab.v_lab_queue_bulk_qc_center',       NULL, N'receive_date, receipt_number',
             N'receipt_number, item_number, item_name, lot_number, location_code, line_code'),
            ('BULK_QMR',             N'lab.v_lab_queue_bulk_qmr',             NULL, N'receive_date, receipt_number',
             N'receipt_number, item_number, item_name, lot_number, location_code, line_code'),
            ('FG_PROD_RECEIVE',      N'lab.v_lab_queue_fg_prod_receive',      NULL, N'receive_date, receipt_number',
             N'receipt_number, item_number, item_name, lot_number, location_code, line_code'),
            ('FG_PROD_SUPERVISOR',   N'lab.v_lab_queue_fg_prod_supervisor',   NULL, N'receive_date, receipt_number',
             N'receipt_number, item_number, item_name, lot_number, location_code, line_code'),
            ('FG_QC_CENTER',         N'lab.v_lab_queue_fg_qc_center',         NULL, N'receive_date, receipt_number',
             N'receipt_number, item_number, item_name, lot_number, location_code, line_code'),
            ('FG_QMR',               N'lab.v_lab_queue_fg_qmr',               NULL, N'receive_date, receipt_number',
             N'receipt_number, item_number, item_name, lot_number, location_code, line_code'),
            ('PC_TEST',              N'lab.v_lab_queue_pc_test',              NULL, N'due_date, create_date, test_id',
             N'receipt_number, item_number, item_name, lot_number, method_code, test_item_name'),
            ('PC_APPROVAL',          N'lab.v_lab_queue_pc_approval',          NULL, N'due_date, create_date, test_id',
             N'receipt_number, item_number, item_name, lot_number, method_code, test_item_name'),
            -- phase 7: customer COA (not scoped)
            ('COA_CREATE',           N'coa.v_coa_queue_create',               NULL, N'issue_date, certificate_id',
             N'certificate_number, receipt_number, item_number, item_name, lot_number, customer_name, invoice_no'),
            ('COA_REVIEW',           N'coa.v_coa_queue_review',               NULL, N'issue_date, certificate_id',
             N'certificate_number, receipt_number, item_number, item_name, lot_number, customer_name, invoice_no'),
            ('COA_APPROVE',          N'coa.v_coa_queue_approve',              NULL, N'issue_date, certificate_id',
             N'certificate_number, receipt_number, item_number, item_name, lot_number, customer_name, invoice_no');

        -- warehouse / production floor queues are scoped by location (BR-14); production staff also enter and approve
        -- the process-control tests of their lines
        UPDATE @q SET is_scoped = 1 WHERE queue IN ('WH_RECEIVE', 'WH_SUPERVISOR', 'BULK_PROD_RECEIVE', 'BULK_PROD_SUPERVISOR',
                                                    'FG_PROD_RECEIVE', 'FG_PROD_SUPERVISOR', 'PC_TEST', 'PC_APPROVAL');

        DECLARE @view nvarchar(300), @step nvarchar(100), @default nvarchar(300), @quick nvarchar(500), @scoped bit;
        SELECT @view = view_name, @step = step_filter, @default = default_order, @quick = quick_columns, @scoped = is_scoped
        FROM @q WHERE queue = UPPER(@in_vchQueue);
        IF @view IS NULL
        BEGIN
            SET @out_intErrorCode = 50401; SET @out_vchMessage = CONCAT(N'Unknown queue ', @in_vchQueue); RETURN;
        END

        DECLARE @user nvarchar(40) = NULLIF(@in_vchUserId, N'');
        DECLARE @all bit = CASE WHEN @scoped = 0 THEN 1
                                WHEN EXISTS (SELECT 1 FROM sec.t_com_user u
                                            JOIN sec.t_com_user_group g ON g.user_group_id = u.user_group_id
                                            WHERE u.user_id = @user AND g.name = N'ADMIN') THEN 1 ELSE 0 END;

        DECLARE @grid_where nvarchar(max), @order nvarchar(max), @filter nvarchar(max);
        EXEC mst.usp_com_grid_build @in_vchObject = @view, @in_vchFilterModel = @in_vchFilterModel, @in_vchSortModel = @in_vchSortModel,
             @in_vchDefaultOrder = @default, @in_vchQuickColumns = @quick,
             @out_vchWhere = @grid_where OUTPUT, @out_vchOrder = @order OUTPUT, @out_vchFilter = @filter OUTPUT;

        DECLARE @cols nvarchar(max) = (SELECT STRING_AGG(QUOTENAME(name), N', ') WITHIN GROUP (ORDER BY column_id)
                                       FROM sys.columns WHERE object_id = OBJECT_ID(@view));
        /* scope: materialized once (the scope view is a recursive CTE), and no "@all = 1 OR ..." in the query - an OR on
           a parameter gave plans that evaluated the scope per row (~0.5 s on 10k lots instead of a few ms) */
        CREATE TABLE #scope (location_id int PRIMARY KEY);
        IF @all = 0
            INSERT #scope SELECT DISTINCT location_id FROM mst.v_mst_user_location_scope WHERE user_id = @user;
        DECLARE @where nvarchar(max) = CASE WHEN @all = 1 THEN N' WHERE 1 = 1'
                                            ELSE N' WHERE location_id IN (SELECT location_id FROM #scope)' END
                                     + ISNULL(@step, N'') + @grid_where;
        DECLARE @page int = CASE WHEN ISNULL(@in_intPage, 1) < 1 THEN 1 ELSE @in_intPage END;
        DECLARE @size int = CASE WHEN ISNULL(@in_intPageSize, 25) < 1 THEN 25 WHEN @in_intPageSize > 1000 THEN 1000 ELSE @in_intPageSize END;
        DECLARE @skip int = (@page - 1) * @size;

        DECLARE @sql nvarchar(max) = N'SELECT @n = COUNT(*) FROM ' + @view + @where;
        EXEC sys.sp_executesql @sql, N'@all bit, @user nvarchar(40), @filter nvarchar(max), @n int OUTPUT',
                               @all = @all, @user = @user, @filter = @filter, @n = @out_intRowCount OUTPUT;
        SET @sql = N'SELECT ' + @cols + N' FROM ' + @view + @where + N' ORDER BY ' + @order + N' OFFSET @skip ROWS FETCH NEXT @take ROWS ONLY;';
        EXEC sys.sp_executesql @sql, N'@all bit, @user nvarchar(40), @filter nvarchar(max), @skip int, @take int',
                               @all = @all, @user = @user, @filter = @filter, @skip = @skip, @take = @size;
        SET @out_vchMessage = N'OK';
    END TRY
    BEGIN CATCH
        SET @out_intErrorCode = ERROR_NUMBER();
        SET @out_vchMessage = ERROR_MESSAGE();
    END CATCH
END
GO

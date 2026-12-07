/* =====================================================================================
   tests/prod/040_prod_queues.sql - Bulk / FG / process-control queue views return only open work of their stage and
   step; lab.usp_lab_queue_get scopes the production and process-control queues by location (mapped / unmapped /
   ADMIN) and leaves the QC Center / QMR queues unscoped. Rolled back.
   ===================================================================================== */
SET NOCOUNT ON;
SET XACT_ABORT OFF;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);
DECLARE @n int, @msg nvarchar(4000), @err int;

BEGIN TRANSACTION;
DECLARE @st TABLE (code varchar(60) PRIMARY KEY, step_id int);
INSERT @st SELECT CONCAT(w.workflow_code, '.', s.step_code), s.step_id FROM wf.t_wf_workflow_step s JOIN wf.t_wf_workflow w ON w.workflow_id = s.workflow_id;

DECLARE @bk int, @fg int, @locA int, @locB int, @pcspec int;
INSERT mst.t_mst_item (item_number, item_name, item_type, create_by) VALUES (N'ZT-PQ-BK', N'zt', 'BULK', N'zt'); SET @bk = SCOPE_IDENTITY();
INSERT mst.t_mst_item (item_number, item_name, item_type, create_by) VALUES (N'ZT-PQ-FG', N'zt', 'FG', N'zt'); SET @fg = SCOPE_IDENTITY();
INSERT mst.t_mst_location (location_type, location_code, location_name, flow_code, create_by) VALUES ('WH', N'ZT-PQ-A', N'zt', 'BULK', N'zt'); SET @locA = SCOPE_IDENTITY();
INSERT mst.t_mst_location (location_type, location_code, location_name, flow_code, create_by) VALUES ('WH', N'ZT-PQ-B', N'zt', 'FG', N'zt'); SET @locB = SCOPE_IDENTITY();
INSERT lab.t_lab_test_method (method_code, test_item_name, analysis_group, result_type, create_by) VALUES ('ZT_PQ_PC', N'zt pc', 'PROCESS', 'TEXT', N'zt');
INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, effective_from, create_by) VALUES (@bk, SCOPE_IDENTITY(), 'PC_BULK', '2026-01-01', N'zt');
SET @pcspec = SCOPE_IDENTITY();

DECLARE @rc TABLE (lot nvarchar(50), item int, stage varchar(10), step varchar(60), status varchar(12), loc int);
INSERT @rc VALUES
    (N'ZPQ-BR-A',  @bk, 'BULK', 'BULK_RECEIPT.PROD_RECEIVE',    'OPEN', @locA),
    (N'ZPQ-BR-B',  @bk, 'BULK', 'BULK_RECEIPT.PROD_RECEIVE',    'OPEN', @locB),
    (N'ZPQ-BS-A',  @bk, 'BULK', 'BULK_RECEIPT.PROD_SUPERVISOR', 'OPEN', @locA),
    (N'ZPQ-BQ-A',  @bk, 'BULK', 'BULK_RECEIPT.QC_CENTER',       'OPEN', @locA),
    (N'ZPQ-BM-B',  @bk, 'BULK', 'BULK_RECEIPT.QMR',             'OPEN', @locB),
    (N'ZPQ-BREL',  @bk, 'BULK', 'BULK_RECEIPT.RELEASED',        'RELEASED', @locA),
    (N'ZPQ-FR-B',  @fg, 'FG',   'FG_RECEIPT.PROD_RECEIVE',      'OPEN', @locB),
    (N'ZPQ-FS-B',  @fg, 'FG',   'FG_RECEIPT.PROD_SUPERVISOR',   'OPEN', @locB),
    (N'ZPQ-FQ-B',  @fg, 'FG',   'FG_RECEIPT.QC_CENTER',         'OPEN', @locB),
    (N'ZPQ-FM-B',  @fg, 'FG',   'FG_RECEIPT.QMR',               'OPEN', @locB),
    (N'ZPQ-RMX',   @bk, 'RM',   'BULK_RECEIPT.PROD_RECEIVE',    'OPEN', @locA);   -- wrong stage for the step: in no queue
INSERT lab.t_lab_receipt (receipt_number, stage_code, item_id, location_id, lot_number, receive_date, receipt_status, current_step_id, create_by)
SELECT CONCAT(N'ZT-', x.lot), x.stage, x.item, x.loc, x.lot, '2026-04-01', x.status, s.step_id, N'zt' FROM @rc x JOIN @st s ON s.code = x.step;

DECLARE @bs bigint = (SELECT receipt_id FROM lab.t_lab_receipt WHERE lot_number = N'ZPQ-BS-A');
INSERT lab.t_lab_test (receipt_id, spec_id, test_origin, current_step_id, judgement, remark, create_by)
SELECT @bs, @pcspec, 'PROCESS', s.step_id, x.j, x.tag, N'zt'
FROM (VALUES ('PROCESS_CONTROL.PC_TEST', NULL, N'PC-OPEN'), ('PROCESS_CONTROL.PC_APPROVAL', NULL, N'PA-OPEN'),
             ('PROCESS_CONTROL.CLOSED', 'PASS', N'PC-DONE')) x (step, j, tag)
JOIN @st s ON s.code = x.step;

DECLARE @exp TABLE (q sysname, v nvarchar(50));
INSERT @exp VALUES ('bulk_prod_receive', N'ZPQ-BR-A'), ('bulk_prod_receive', N'ZPQ-BR-B'), ('bulk_prod_supervisor', N'ZPQ-BS-A'),
                   ('bulk_qc_center', N'ZPQ-BQ-A'), ('bulk_qmr', N'ZPQ-BM-B'), ('fg_prod_receive', N'ZPQ-FR-B'), ('fg_prod_supervisor', N'ZPQ-FS-B'),
                   ('fg_qc_center', N'ZPQ-FQ-B'), ('fg_qmr', N'ZPQ-FM-B'), ('pc_test', N'PC-OPEN'), ('pc_approval', N'PA-OPEN');
DECLARE @act TABLE (q sysname, v nvarchar(50));
INSERT @act SELECT 'bulk_prod_receive', lot_number FROM lab.v_lab_queue_bulk_prod_receive WHERE item_id IN (@bk, @fg);
INSERT @act SELECT 'bulk_prod_supervisor', lot_number FROM lab.v_lab_queue_bulk_prod_supervisor WHERE item_id IN (@bk, @fg);
INSERT @act SELECT 'bulk_qc_center', lot_number FROM lab.v_lab_queue_bulk_qc_center WHERE item_id IN (@bk, @fg);
INSERT @act SELECT 'bulk_qmr', lot_number FROM lab.v_lab_queue_bulk_qmr WHERE item_id IN (@bk, @fg);
INSERT @act SELECT 'fg_prod_receive', lot_number FROM lab.v_lab_queue_fg_prod_receive WHERE item_id IN (@bk, @fg);
INSERT @act SELECT 'fg_prod_supervisor', lot_number FROM lab.v_lab_queue_fg_prod_supervisor WHERE item_id IN (@bk, @fg);
INSERT @act SELECT 'fg_qc_center', lot_number FROM lab.v_lab_queue_fg_qc_center WHERE item_id IN (@bk, @fg);
INSERT @act SELECT 'fg_qmr', lot_number FROM lab.v_lab_queue_fg_qmr WHERE item_id IN (@bk, @fg);
INSERT @act SELECT 'pc_test', remark FROM lab.v_lab_queue_pc_test WHERE item_id IN (@bk, @fg);
INSERT @act SELECT 'pc_approval', remark FROM lab.v_lab_queue_pc_approval WHERE item_id IN (@bk, @fg);
-- process-control tests must not show up in the lab test queues (other workflow)
INSERT @act SELECT 'tester', remark FROM lab.v_lab_queue_tester WHERE item_id IN (@bk, @fg);
INSERT @fail (msg) SELECT CONCAT(N'missing in ', q, N': ', v) FROM (SELECT * FROM @exp EXCEPT SELECT * FROM @act) x;
INSERT @fail (msg) SELECT CONCAT(N'not open work in ', q, N': ', v) FROM (SELECT * FROM @act EXCEPT SELECT * FROM @exp) x;

/* scope: zt_prod mapped to A */
INSERT sec.t_com_user (user_id, user_group_id, first_name, create_by)
SELECT N'zt_padmin', user_group_id, N'zt', N'zt' FROM sec.t_com_user_group WHERE name = N'ADMIN';
INSERT mst.t_mst_user_location (user_id, location_id, create_by) VALUES (N'zt_prod', @locA, N'zt');
DECLARE @f nvarchar(max) = N'{"items":[{"field":"item_number","operator":"startsWith","value":"ZT-PQ-"}]}';
DECLARE @case TABLE (no int PRIMARY KEY, queue varchar(30), usr nvarchar(40), expected int);
INSERT @case VALUES (1, 'BULK_PROD_RECEIVE', N'zt_prod', 1), (2, 'BULK_PROD_RECEIVE', N'zt_padmin', 2), (3, 'BULK_PROD_RECEIVE', N'zt_none', 0),
                    (4, 'FG_PROD_RECEIVE', N'zt_prod', 0),   -- FG lot is in location B
                    (5, 'PC_TEST', N'zt_prod', 1), (6, 'PC_APPROVAL', N'zt_none', 0),
                    (7, 'BULK_QMR', N'zt_none', 1), (8, 'FG_QC_CENTER', N'zt_prod', 1);   -- lab queues: not scoped
DECLARE @no int, @queue varchar(30), @usr nvarchar(40), @expected int;
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT no, queue, usr, expected FROM @case ORDER BY no;
OPEN c; FETCH NEXT FROM c INTO @no, @queue, @usr, @expected;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @n = NULL; SET @err = NULL;
    EXEC lab.usp_lab_queue_get @in_vchQueue = @queue, @in_vchUserId = @usr, @in_vchFilterModel = @f, @in_intPageSize = 50,
         @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
    IF @err <> 0 OR @n <> @expected
        INSERT @fail (msg) VALUES (CONCAT(N'queue case ', @no, N' (', @queue, N', ', @usr, N'): expected ', @expected, N', got ', @n, N' err ', @err, N' ', @msg));
    FETCH NEXT FROM c INTO @no, @queue, @usr, @expected;
END
CLOSE c; DEALLOCATE c;

ROLLBACK TRANSACTION;

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'prod/040_prod_queues: %d violation(s) - see list above', 16, 1, @cnt);
    RETURN;
END
PRINT 'PASS prod/040_prod_queues';

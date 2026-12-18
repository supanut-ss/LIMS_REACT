/* testdata/50_prod/020_prod_lots.sql - DEV demo Bulk / FG lots in the BULK_RECEIPT / FG_RECEIPT steps and the
   process-control steps (production warehouses SP1 / EX1 are in the scope of dev_prod_receiver / dev_prod_supervisor).
   Created like the API would: running number, CREATE log, counters; at PROD_SUPERVISOR SUBMIT the process-control tests
   of the current PC specs (BR-09 stand-in); FG lots refer to their bulk lot (parent_receipt_id, BR-08).
   Idempotent: skipped when the demo lots exist. Needs testdata 10_mst and 50_prod/010. */
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF EXISTS (SELECT 1 FROM lab.t_lab_receipt WHERE inbound_order_number LIKE N'PO-DEMO-%') RETURN;

DECLARE @st TABLE (code varchar(60) PRIMARY KEY, step_id int);
INSERT @st SELECT CONCAT(w.workflow_code, '.', s.step_code), s.step_id FROM wf.t_wf_workflow_step s JOIN wf.t_wf_workflow w ON w.workflow_id = s.workflow_id;

DECLARE @lots TABLE (seq int PRIMARY KEY, item_number nvarchar(50), wh nvarchar(50), line nvarchar(20), machine nvarchar(50) NULL,
                     shift varchar(10) NULL, lot nvarchar(50), mfg date, receive date, bulk_lot nvarchar(50) NULL, target varchar(20));
INSERT @lots VALUES
    (1, N'BK-0001', N'SP1', N'A-L01', NULL,     NULL, N'B2612011', '2026-12-01', '2026-12-01', NULL,        'RELEASED'),
    (2, N'BK-0001', N'SP1', N'A-L01', NULL,     NULL, N'B2612051', '2026-12-05', '2026-12-05', NULL,        'PROD_RECEIVE'),
    (3, N'BK-0002', N'SP1', N'A-L02', NULL,     NULL, N'B2612052', '2026-12-05', '2026-12-05', NULL,        'PROD_SUPERVISOR'),
    (4, N'FG-0001', N'EX1', N'D-L01', N'PK-D01', '1', N'F26120201', '2026-12-02', '2026-12-02', N'B2612011', 'QMR'),
    (5, N'FG-0002', N'EX1', N'D-L01', N'PK-D01', '2', N'F26120601', '2026-12-06', '2026-12-06', N'B2612011', 'PROD_SUPERVISOR'),
    (6, N'FG-0006', N'EX1', N'D-L01', N'PK-D01', '1', N'F26120602', '2026-12-06', '2026-12-06', NULL,        'PROD_RECEIVE');   -- no bulk link

DECLARE @seq int = 1, @max int = (SELECT MAX(seq) FROM @lots), @r bigint, @no nvarchar(50), @target varchar(20), @recv date,
        @wf varchar(20), @stage varchar(10), @step int;
BEGIN TRANSACTION;
WHILE @seq <= @max
BEGIN
    SELECT @target = l.target, @recv = l.receive, @stage = i.item_type, @wf = CONCAT(i.item_type, '_RECEIPT')
    FROM @lots l JOIN mst.t_mst_item i ON i.item_number = l.item_number WHERE l.seq = @seq;
    SET @r = NEXT VALUE FOR lab.seq_receipt_id;
    EXEC mst.usp_mst_running_next 'RECEIPT', @recv, @no OUTPUT;
    INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, location_id, line_code, equipment_id, shift_code,
                              parent_receipt_id, inbound_order_number, lot_number, qty_received, uom_id, mfg_date, receive_date,
                              requires_coa, requires_analysis, current_step_id, create_by)
    SELECT @r, @no, @stage, i.item_id, w.location_id, x.line, e.equipment_id, x.shift,
           b.bulk_receipt_id, CONCAT(N'PO-DEMO-', @seq), x.lot, 1000, i.base_uom_id, x.mfg, x.receive,
           0, ISNULL(q.requires_analysis, 1), s.step_id, N'dev_prod_receiver'
    FROM @lots x
    JOIN mst.t_mst_item i ON i.item_number = x.item_number
    LEFT JOIN mst.t_mst_item_qc_profile q ON q.item_id = i.item_id
    JOIN mst.t_mst_location w ON w.location_type = 'WH' AND w.location_code = x.wh
    LEFT JOIN mst.t_mst_equipment e ON e.equipment_code = x.machine
    OUTER APPLY lab.fn_lab_fg_bulk_lot(i.item_id, w.location_id, x.bulk_lot) b
    JOIN @st s ON s.code = CONCAT(@wf, '.PROD_RECEIVE')
    WHERE x.seq = @seq;
    INSERT wf.t_wf_action_log (entity_type, entity_id, root_receipt_id, step_id, to_step_id, action_code, action_by)
    SELECT 'RECEIPT', @r, @r, NULL, step_id, 'CREATE', N'dev_prod_receiver' FROM @st WHERE code = CONCAT(@wf, '.PROD_RECEIVE');
    EXEC lab.usp_lab_frequency_register @r;

    -- process-control tests (created at PROD_SUPERVISOR SUBMIT in the real flow; here for lots past PROD_RECEIVE)
    IF @target <> 'PROD_RECEIVE'
        INSERT lab.t_lab_test (receipt_id, spec_id, test_origin, result_text, judgement, current_step_id, due_date, create_by)
        SELECT @r, sc.spec_id, 'PROCESS', sc.auto_result_text,
               CASE WHEN @target = 'PROD_SUPERVISOR' THEN NULL ELSE 'PASS' END, s.step_id, @recv, N'dev_prod_supervisor'
        FROM lab.t_lab_receipt rc
        JOIN lab.v_lab_spec_current sc ON sc.item_id = rc.item_id AND sc.stage_code = CONCAT('PC_', rc.stage_code)
        JOIN @st s ON s.code = CASE WHEN @target = 'PROD_SUPERVISOR' THEN 'PROCESS_CONTROL.PC_TEST' ELSE 'PROCESS_CONTROL.CLOSED' END
        WHERE rc.receipt_id = @r;
    -- lab tests for lots that reached the lab (closed, with an in-spec demo result)
    IF @target IN ('QMR', 'RELEASED')
        INSERT lab.t_lab_test (receipt_id, spec_id, test_origin, result_value, result_text, judgement, current_step_id, due_date, create_by)
        SELECT @r, sc.spec_id, 'AUTO',
               CASE WHEN sc.prefix_limit IN ('<', '<=') THEN sc.limit_max / 2
                    WHEN sc.prefix_limit IN ('>', '>=') THEN sc.limit_min + 1
                    WHEN sc.prefix_limit = 'BETWEEN' THEN (sc.limit_min + sc.limit_max) / 2 END,
               CASE WHEN ISNULL(sc.prefix_limit, 'NONE') IN ('NONE', 'TEXT', 'ND') THEN COALESCE(sc.auto_result_text, sc.limit_text, N'PASS') END,
               'PASS', s.step_id, DATEADD(day, 2, @recv), N'dev_qc_center'
        FROM lab.t_lab_receipt rc
        JOIN lab.v_lab_spec_current sc ON sc.item_id = rc.item_id AND sc.stage_code = rc.stage_code
        JOIN @st s ON s.code = 'TEST_ANALYSIS.CLOSED'
        WHERE rc.receipt_id = @r;
    EXEC lab.usp_lab_rollup_receipt @r;

    SET @step = (SELECT step_id FROM @st WHERE code = CONCAT(@wf, '.', @target));
    UPDATE lab.t_lab_receipt
       SET current_step_id = @step,
           receipt_status = CASE WHEN @target = 'RELEASED' THEN 'RELEASED' ELSE 'OPEN' END,
           qmr_status = CASE WHEN @target = 'RELEASED' THEN 'APPROVE' ELSE 'PENDING' END,
           qmr_by = CASE WHEN @target = 'RELEASED' THEN N'dev_qmr' END,
           qmr_date = CASE WHEN @target = 'RELEASED' THEN DATEADD(day, 2, CAST(@recv AS datetime)) END
     WHERE receipt_id = @r;
    IF @target = 'RELEASED'
    BEGIN
        DECLARE @key varchar(100) = CONCAT('LOT_RELEASED:', @r, ':demo'), @payload nvarchar(max) = CONCAT(N'{"receipt_id":', @r, N'}');
        EXEC intg.usp_intg_outbox_enqueue 'LOT_RELEASED', @r, @key, @payload, N'dev_qmr';
    END
    SET @seq += 1;
END
COMMIT TRANSACTION;

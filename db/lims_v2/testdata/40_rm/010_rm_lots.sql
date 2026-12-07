/* testdata/40_rm/010_rm_lots.sql - DEV demo RM / PM lots in every RM_RECEIPT step, so each queue screen has rows for the
   dev users (warehouses RM / PM are in the scope of dev_wh_receiver / dev_wh_supervisor). Invented values.
   Lots are created like the API would: running number, RM_RECEIPT CREATE (+ action log), counters; QC Center receive
   creates the sample and the tests of the current specs (stand-in for the C# test plan) and the COA review.
   Idempotent: skipped when the demo lots exist. Needs testdata 10_mst (items, partners) and 30_lab (specs). */
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF EXISTS (SELECT 1 FROM lab.t_lab_receipt WHERE inbound_order_number LIKE N'IO-DEMO-%') RETURN;

DECLARE @st TABLE (code varchar(60) PRIMARY KEY, step_id int);
INSERT @st SELECT CONCAT(w.workflow_code, '.', s.step_code), s.step_id FROM wf.t_wf_workflow_step s JOIN wf.t_wf_workflow w ON w.workflow_id = s.workflow_id;

DECLARE @lots TABLE (seq int PRIMARY KEY, item_number nvarchar(50), partner_code nvarchar(50), wh nvarchar(50), lot nvarchar(50),
                     receive date, target varchar(20), chk_appearance bit);
INSERT @lots VALUES
    (1, N'RM-0001', N'SUP001', N'RM', N'BP2612010', '2026-12-01', 'WH_RECEIVE',    0),
    (2, N'RM-0002', N'SUP002', N'RM', N'WF2612011', '2026-12-01', 'WH_RECEIVE',    1),
    (3, N'PM-0001', N'SUP004', N'PM', N'LF2612012', '2026-12-01', 'WH_SUPERVISOR', 0),
    (4, N'RM-0003', N'SUP003', N'RM', N'SG2612013', '2026-12-02', 'QC_CENTER',     0),
    (5, N'RM-0001', N'SUP001', N'RM', N'BP2612021', '2026-12-02', 'IN_LAB',        0),
    (6, N'RM-0007', N'SUP005', N'RM', N'SS2612022', '2026-12-02', 'IN_LAB',        0),
    (7, N'RM-0002', N'SUP002', N'RM', N'WF2612031', '2026-12-03', 'QMR',           0),
    (8, N'RM-0005', N'SUP006', N'RM', N'FG2612041', '2026-12-04', 'RELEASED',      0);

DECLARE @seq int = 1, @max int = (SELECT MAX(seq) FROM @lots), @r bigint, @no nvarchar(50), @target varchar(20), @recv date,
        @sample bigint, @sno nvarchar(50), @step int, @flagged bit;
BEGIN TRANSACTION;
WHILE @seq <= @max
BEGIN
    SELECT @target = target, @recv = receive, @flagged = chk_appearance FROM @lots WHERE seq = @seq;
    SET @r = NEXT VALUE FOR lab.seq_receipt_id;
    EXEC mst.usp_mst_running_next 'RECEIPT', @recv, @no OUTPUT;
    INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, partner_id, location_id, inbound_order_number, lot_number,
                              qty_received, uom_id, receive_date, chk_appearance, requires_coa, requires_analysis, current_step_id, create_by, remark)
    SELECT @r, @no, i.item_type, i.item_id, p.partner_id, l.location_id, CONCAT(N'IO-DEMO-', @seq), x.lot, 250, i.base_uom_id, @recv, x.chk_appearance,
           ISNULL(q.requires_coa, 0), ISNULL(q.requires_analysis, 1), s.step_id, N'dev_wh_receiver',
           CASE WHEN x.chk_appearance = 1 THEN N'Torn bag on 2 of 40 bags' END
    FROM @lots x
    JOIN mst.t_mst_item i ON i.item_number = x.item_number
    LEFT JOIN mst.t_mst_item_qc_profile q ON q.item_id = i.item_id
    JOIN mst.t_mst_partner p ON p.partner_type = 'SUPPLIER' AND p.partner_code = x.partner_code
    JOIN mst.t_mst_location l ON l.location_type = 'WH' AND l.location_code = x.wh
    JOIN @st s ON s.code = 'RM_RECEIPT.WH_RECEIVE'
    WHERE x.seq = @seq;
    INSERT wf.t_wf_action_log (entity_type, entity_id, root_receipt_id, step_id, to_step_id, action_code, action_by)
    SELECT 'RECEIPT', @r, @r, NULL, step_id, 'CREATE', N'dev_wh_receiver' FROM @st WHERE code = 'RM_RECEIPT.WH_RECEIVE';
    EXEC lab.usp_lab_frequency_register @r;

    -- QC Center receive for lots that reached the lab: sample, tests of the current specs, COA review track
    IF @target IN ('IN_LAB', 'QMR', 'RELEASED')
    BEGIN
        SET @sample = NEXT VALUE FOR lab.seq_sample_id;
        EXEC mst.usp_mst_running_next 'SAMPLE', @recv, @sno OUTPUT;
        INSERT lab.t_lab_sample (sample_id, receipt_id, sample_number, qc_center_status, scan_by, scan_date, create_by)
        VALUES (@sample, @r, @sno, 'COMPLETED', N'dev_qc_center', DATEADD(hour, 10, CAST(@recv AS datetime)), N'dev_qc_center');
        INSERT lab.t_lab_sample_part (sample_id, sampling_type, create_by)
        SELECT DISTINCT @sample, sc.sampling_type, N'dev_qc_center'
        FROM lab.t_lab_receipt rc JOIN lab.v_lab_spec_current sc ON sc.item_id = rc.item_id AND sc.stage_code = rc.stage_code
        WHERE rc.receipt_id = @r AND sc.sampling_type IS NOT NULL;
        EXEC lab.usp_lab_frequency_mark_received @r;
        INSERT lab.t_lab_test (sample_id, receipt_id, spec_id, test_origin, due_date, judgement, current_step_id, create_by)
        SELECT @sample, @r, sc.spec_id, 'AUTO', DATEADD(day, 2, @recv),
               CASE WHEN @target = 'IN_LAB' AND ROW_NUMBER() OVER (ORDER BY sc.spec_id) > 1 THEN NULL ELSE 'PASS' END,
               s.step_id, N'dev_qc_center'
        FROM lab.t_lab_receipt rc
        JOIN lab.v_lab_spec_current sc ON sc.item_id = rc.item_id AND sc.stage_code = rc.stage_code
                                      AND (sc.partner_id IS NULL OR sc.partner_id = rc.partner_id)
        CROSS APPLY (SELECT step_id FROM @st WHERE code = CASE WHEN @target = 'IN_LAB' THEN 'TEST_ANALYSIS.TESTER' ELSE 'TEST_ANALYSIS.CLOSED' END) s
        WHERE rc.receipt_id = @r;
        -- lab lots: spread the open tests over tester / reviewer / supervisor
        UPDATE t SET current_step_id = s.step_id
        FROM (SELECT test_id, current_step_id, ROW_NUMBER() OVER (ORDER BY test_id) AS rn FROM lab.t_lab_test WHERE receipt_id = @r AND judgement IS NULL) t
        JOIN @st s ON s.code = CHOOSE(t.rn % 3 + 1, 'TEST_ANALYSIS.SUPERVISOR', 'TEST_ANALYSIS.TESTER', 'TEST_ANALYSIS.REVIEWER');
        UPDATE lab.t_lab_test SET current_step_id = (SELECT step_id FROM @st WHERE code = 'TEST_ANALYSIS.CLOSED')
        WHERE receipt_id = @r AND judgement IS NOT NULL;
        INSERT lab.t_lab_document_review (receipt_id, review_type, review_result, current_step_id, create_by)
        SELECT @r, 'QC', CASE WHEN @target = 'IN_LAB' THEN NULL ELSE 'PASS' END, s.step_id, N'dev_qc_center'
        FROM lab.t_lab_receipt rc JOIN @st s ON s.code = CASE WHEN @target = 'IN_LAB' THEN 'COA_REVIEW_QC.QC_COA' ELSE 'COA_REVIEW_QC.CLOSED' END
        WHERE rc.receipt_id = @r AND rc.requires_coa = 1;
    END
    EXEC lab.usp_lab_rollup_receipt @r;   -- every lot: PENDING / N/A statuses from the item profile

    SET @step = (SELECT step_id FROM @st WHERE code = CONCAT('RM_RECEIPT.', @target));
    UPDATE lab.t_lab_receipt
       SET current_step_id = @step,
           receipt_status = CASE WHEN @target = 'RELEASED' THEN 'RELEASED' ELSE 'OPEN' END,
           qmr_status = CASE WHEN @target = 'RELEASED' THEN 'APPROVE' ELSE 'PENDING' END,
           qmr_by = CASE WHEN @target = 'RELEASED' THEN N'dev_qmr' END,
           qmr_date = CASE WHEN @target = 'RELEASED' THEN DATEADD(day, 3, CAST(@recv AS datetime)) END
     WHERE receipt_id = @r;
    SET @seq += 1;
END
COMMIT TRANSACTION;

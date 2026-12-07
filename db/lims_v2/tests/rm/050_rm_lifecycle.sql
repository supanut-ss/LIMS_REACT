/* =====================================================================================
   tests/rm/050_rm_lifecycle.sql - phase 5 DoD: the data side of an RM lot life-cycle replayed in SQL
     receipt (running number) -> counters -> WH receive / supervisor -> QC Center receive (sample, parts, tests inserted
     directly = stand-in for the C# test plan, COA review track) -> runs + measurements -> tester / reviewer / supervisor
     -> roll-ups -> COA review -> system COMPLETE -> QMR APPROVE -> outbox event; every move written to wf.t_wf_action_log.
   Checks: every action log row is a defined transition, final statuses, lot history, queues empty for the lot,
   counters, lot trace. Moves use #zt_move (looks up the transition, moves the entity, logs the action). Rolled back.
   ===================================================================================== */
SET NOCOUNT ON;
IF OBJECT_ID('tempdb..#fail') IS NOT NULL DROP TABLE #fail;
CREATE TABLE #fail (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);
GO
CREATE PROCEDURE #zt_move
    @entity varchar(30), @id bigint, @root bigint, @workflow varchar(50), @action varchar(20), @user nvarchar(40),
    @result varchar(20) = NULL, @remark nvarchar(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    -- a temporary procedure is compiled in tempdb (other collation): compare strings as flags or with COLLATE
    DECLARE @from int, @to int,
            @is_r bit = CASE WHEN @entity COLLATE Thai_CI_AS = 'RECEIPT' THEN 1 ELSE 0 END,
            @is_t bit = CASE WHEN @entity COLLATE Thai_CI_AS = 'TEST' THEN 1 ELSE 0 END,
            @is_d bit = CASE WHEN @entity COLLATE Thai_CI_AS = 'DOCUMENT_REVIEW' THEN 1 ELSE 0 END;
    SELECT @from = current_step_id FROM lab.t_lab_receipt         WHERE @is_r = 1 AND receipt_id = @id;
    SELECT @from = current_step_id FROM lab.t_lab_test            WHERE @is_t = 1 AND test_id = @id;
    SELECT @from = current_step_id FROM lab.t_lab_document_review WHERE @is_d = 1 AND document_review_id = @id;
    SELECT @to = t.to_step_id
    FROM wf.t_wf_transition t JOIN wf.t_wf_workflow w ON w.workflow_id = t.workflow_id
    WHERE w.workflow_code = @workflow COLLATE Thai_CI_AS AND t.action_code = @action COLLATE Thai_CI_AS
      AND (t.from_step_id = @from OR (t.from_step_id IS NULL AND @from IS NULL));
    IF @to IS NULL
    BEGIN
        INSERT #fail (msg) VALUES (CONCAT(N'transition not allowed: ', @workflow, N' ', @action, N' on ', @entity, N' ', @id, N' at step ', @from));
        RETURN;
    END
    UPDATE lab.t_lab_receipt         SET current_step_id = @to, update_by = @user, update_date = GETDATE() WHERE @is_r = 1 AND receipt_id = @id;
    UPDATE lab.t_lab_test            SET current_step_id = @to, update_by = @user, update_date = GETDATE() WHERE @is_t = 1 AND test_id = @id;
    UPDATE lab.t_lab_document_review SET current_step_id = @to, update_by = @user, update_date = GETDATE() WHERE @is_d = 1 AND document_review_id = @id;
    INSERT wf.t_wf_action_log (entity_type, entity_id, root_receipt_id, step_id, to_step_id, action_code, action_result, remark, action_by)
    VALUES (@entity, @id, @root, @from, @to, @action, @result, @remark, @user);
END
GO
SET NOCOUNT ON;
SET XACT_ABORT OFF;
BEGIN TRANSACTION;

/* ---- master data of the test lot */
DECLARE @item int, @sup int, @wh int = (SELECT location_id FROM mst.t_mst_location WHERE location_type = 'WH' AND location_code = N'RM');
INSERT mst.t_mst_item (item_number, item_name, item_type, create_by) VALUES (N'ZT-LC-1', N'lifecycle', 'RM', N'zt'); SET @item = SCOPE_IDENTITY();
INSERT mst.t_mst_item_qc_profile (item_id, requires_coa, requires_analysis, create_by) VALUES (@item, 1, 1, N'zt');
INSERT mst.t_mst_partner (partner_type, partner_code, partner_name, create_by) VALUES ('SUPPLIER', N'ZT-LC', N'zt', N'zt'); SET @sup = SCOPE_IDENTITY();
DECLARE @spec_lod int, @spec_tpc int;
INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, prefix_limit, limit_max, frequency_code, effective_from, create_by)
SELECT @item, test_method_id, 'RM', '<=', 12, '1/L', '2026-01-01', N'zt' FROM lab.t_lab_test_method WHERE method_code = 'CHE_LOD';
SET @spec_lod = SCOPE_IDENTITY();
INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, prefix_limit, limit_max, frequency_code, effective_from, create_by)
SELECT @item, test_method_id, 'RM', '<=', 100000, '1/M', '2026-01-01', N'zt' FROM lab.t_lab_test_method WHERE method_code = 'MIC_TPC';
SET @spec_tpc = SCOPE_IDENTITY();

/* ---- 1. receipt created (from the WMS inbound line) + counters */
DECLARE @no nvarchar(50), @r bigint = NEXT VALUE FOR lab.seq_receipt_id;
EXEC mst.usp_mst_running_next 'RECEIPT', '2026-04-20', @no OUTPUT;
INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, partner_id, location_id, inbound_order_number, lot_number,
                          qty_received, receive_date, requires_coa, requires_analysis, create_by)
VALUES (@r, @no, 'RM', @item, @sup, @wh, N'IO-ZT-1', N'LC2604201', 500, '2026-04-20', 1, 1, N'zt_wh');
EXEC #zt_move 'RECEIPT', @r, @r, 'RM_RECEIPT', 'CREATE', N'zt_wh';
EXEC lab.usp_lab_frequency_register @r;

/* ---- 2. warehouse */
EXEC #zt_move 'RECEIPT', @r, @r, 'RM_RECEIPT', 'SUBMIT', N'zt_wh';
EXEC #zt_move 'RECEIPT', @r, @r, 'RM_RECEIPT', 'SUBMIT', N'zt_whsup';

/* ---- 3. QC Center receive: BR-03 data says the lot is first (not blocked), sample + parts, test plan, COA track */
IF EXISTS (SELECT 1 FROM lab.fn_lab_frequency_state(@r) WHERE is_first = 0 AND first_received = 0)
    INSERT #fail (msg) VALUES (N'first lot of its periods should not be blocked by BR-03');
DECLARE @sno nvarchar(50), @sample bigint = NEXT VALUE FOR lab.seq_sample_id;
EXEC mst.usp_mst_running_next 'SAMPLE', '2026-04-20', @sno OUTPUT;
INSERT lab.t_lab_sample (sample_id, receipt_id, sample_number, qc_center_status, scan_by, scan_date, create_by)
VALUES (@sample, @r, @sno, 'COMPLETED', N'zt_qcc', '2026-04-20T10:00:00', N'zt_qcc');
INSERT lab.t_lab_sample_part (sample_id, sampling_type, create_by) VALUES (@sample, 'CHEMICAL', N'zt_qcc'), (@sample, 'MICRO', N'zt_qcc');
EXEC lab.usp_lab_frequency_mark_received @r;
DECLARE @t_lod bigint = NEXT VALUE FOR lab.seq_test_id;
DECLARE @t_tpc bigint = NEXT VALUE FOR lab.seq_test_id;
INSERT lab.t_lab_test (test_id, sample_id, receipt_id, spec_id, test_origin, due_date, create_by)
VALUES (@t_lod, @sample, @r, @spec_lod, 'AUTO', '2026-04-21', N'zt_qcc'), (@t_tpc, @sample, @r, @spec_tpc, 'AUTO', '2026-04-23', N'zt_qcc');
EXEC #zt_move 'TEST', @t_lod, @r, 'TEST_ANALYSIS', 'CREATE', N'zt_qcc';
EXEC #zt_move 'TEST', @t_tpc, @r, 'TEST_ANALYSIS', 'CREATE', N'zt_qcc';
DECLARE @dr bigint = NEXT VALUE FOR lab.seq_document_review_id;
INSERT lab.t_lab_document_review (document_review_id, receipt_id, review_type, create_by) VALUES (@dr, @r, 'QC', N'zt_qcc');
EXEC #zt_move 'DOCUMENT_REVIEW', @dr, @r, 'COA_REVIEW_QC', 'CREATE', N'zt_qcc';
DECLARE @o TABLE (receipt_id bigint, analysis_status varchar(10), coa_status varchar(10), is_hold bit, chk_contaminant bit,
                  tests_total smallint, tests_closed smallint, tests_failed smallint, results_complete bit);
INSERT @o EXEC lab.usp_lab_rollup_receipt @r;
EXEC #zt_move 'RECEIPT', @r, @r, 'RM_RECEIPT', 'RECEIVE', N'zt_qcc';
IF NOT EXISTS (SELECT 1 FROM lab.v_lab_queue_tester WHERE receipt_id = @r HAVING COUNT(*) = 2)
    INSERT #fail (msg) VALUES (N'both tests should be in the tester queue after QC Center receive');

/* ---- 4. lab: run + measurements, then tester -> reviewer -> supervisor */
DECLARE @run_lod bigint = NEXT VALUE FOR lab.seq_test_run_id;
DECLARE @run_tpc bigint = NEXT VALUE FOR lab.seq_test_run_id;
INSERT lab.t_lab_test_run (test_run_id, test_id, run_no, test_by, test_date, run_status, create_by)
VALUES (@run_lod, @t_lod, 1, N'zt_tester', '2026-04-21T09:00:00', 'SUBMIT', N'zt_tester'),
       (@run_tpc, @t_tpc, 1, N'zt_tester', '2026-04-23T09:00:00', 'SUBMIT', N'zt_tester');
INSERT lab.t_lab_test_measurement (test_run_id, test_parameter_id, value_number, value_text)
SELECT @run_lod, p.test_parameter_id, v.num, v.txt
FROM (VALUES ('receiver_weight', 30.1000, NULL), ('receiver_weight_before', 35.1000, NULL), ('receiver_weight_after', 34.6500, NULL),
             ('percent_value', 9.0000, NULL)) v (code, num, txt)
JOIN lab.t_lab_test_parameter p ON p.parameter_code = v.code
JOIN lab.t_lab_test_method m ON m.test_method_id = p.test_method_id AND m.method_code = 'CHE_LOD';
INSERT lab.t_lab_test_measurement (test_run_id, test_parameter_id, value_number, value_text)
SELECT @run_tpc, p.test_parameter_id, v.num, v.txt
FROM (VALUES ('colony_count_1', 42, NULL), ('colony_count_2', 38, NULL), ('dilution', 10, NULL), ('calculate_value', 400, NULL),
             ('interprete_value', NULL, N'400')) v (code, num, txt)
JOIN lab.t_lab_test_parameter p ON p.parameter_code = v.code
JOIN lab.t_lab_test_method m ON m.test_method_id = p.test_method_id AND m.method_code = 'MIC_TPC';
UPDATE lab.t_lab_test SET result_value = 9, result_text = N'9.00' WHERE test_id = @t_lod;
UPDATE lab.t_lab_test SET result_value = 400, result_text = N'400' WHERE test_id = @t_tpc;

DECLARE @t bigint;
DECLARE tc CURSOR LOCAL FAST_FORWARD FOR SELECT test_id FROM lab.t_lab_test WHERE receipt_id = @r ORDER BY test_id;
OPEN tc; FETCH NEXT FROM tc INTO @t;
WHILE @@FETCH_STATUS = 0
BEGIN
    EXEC #zt_move 'TEST', @t, @r, 'TEST_ANALYSIS', 'SUBMIT', N'zt_tester';
    EXEC #zt_move 'TEST', @t, @r, 'TEST_ANALYSIS', 'PASS', N'zt_reviewer';
    EXEC #zt_move 'TEST', @t, @r, 'TEST_ANALYSIS', 'PASS', N'zt_qcsup', 'PASS';
    UPDATE lab.t_lab_test SET judgement = 'PASS' WHERE test_id = @t;
    UPDATE lab.t_lab_test_run SET run_status = 'COMPLETED' WHERE test_id = @t;
    DELETE @o; INSERT @o EXEC lab.usp_lab_rollup_receipt @r;
    FETCH NEXT FROM tc INTO @t;
END
CLOSE tc; DEALLOCATE tc;
IF NOT EXISTS (SELECT 1 FROM @o WHERE analysis_status = 'PASS' AND coa_status = 'PENDING' AND results_complete = 0)
    INSERT #fail (msg) VALUES (N'after the tests: analysis PASS, COA still pending');

/* ---- 5. supplier COA review (QC) */
EXEC #zt_move 'DOCUMENT_REVIEW', @dr, @r, 'COA_REVIEW_QC', 'SUBMIT', N'zt_qccoa';
EXEC #zt_move 'DOCUMENT_REVIEW', @dr, @r, 'COA_REVIEW_QC', 'PASS', N'zt_qcsup', 'PASS';
UPDATE lab.t_lab_document_review SET review_result = 'PASS' WHERE document_review_id = @dr;
DELETE @o; INSERT @o EXEC lab.usp_lab_rollup_receipt @r;
IF NOT EXISTS (SELECT 1 FROM @o WHERE results_complete = 1 AND coa_status = 'PASS')
    INSERT #fail (msg) VALUES (N'after the COA review the results should be complete');

/* ---- 6. system COMPLETE (guard RESULTS_COMPLETE) -> QMR -> APPROVE + outbox event */
EXEC #zt_move 'RECEIPT', @r, @r, 'RM_RECEIPT', 'COMPLETE', N'system';
IF NOT EXISTS (SELECT 1 FROM lab.v_lab_queue_qmr WHERE receipt_id = @r)
    INSERT #fail (msg) VALUES (N'lot should be in the QMR queue');
EXEC #zt_move 'RECEIPT', @r, @r, 'RM_RECEIPT', 'APPROVE', N'zt_qmr', 'APPROVE';
UPDATE lab.t_lab_receipt SET qmr_status = 'APPROVE', qmr_by = N'zt_qmr', qmr_date = GETDATE(), receipt_status = 'RELEASED' WHERE receipt_id = @r;
DECLARE @payload nvarchar(max) = (SELECT receipt_number, lot_number, 'APPROVE' AS decision FROM lab.t_lab_receipt WHERE receipt_id = @r FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);
DECLARE @key varchar(100) = CONCAT('LOT_RELEASED:', @r, ':', (SELECT MAX(action_log_id) FROM wf.t_wf_action_log WHERE root_receipt_id = @r AND action_code = 'APPROVE'));
EXEC intg.usp_intg_outbox_enqueue 'LOT_RELEASED', @r, @key, @payload, N'zt_qmr';

/* ---- checks */
INSERT #fail (msg)
SELECT CONCAT(N'action log row without a defined transition: ', al.action_log_id, N' ', al.entity_type, N' ', al.action_code)
FROM wf.t_wf_action_log al
WHERE al.root_receipt_id = @r
  AND NOT EXISTS (SELECT 1 FROM wf.t_wf_transition t
                  JOIN wf.t_wf_workflow_step ts ON ts.step_id = t.to_step_id
                  WHERE t.action_code = al.action_code AND t.to_step_id = al.to_step_id
                    AND (t.from_step_id = al.step_id OR (t.from_step_id IS NULL AND al.step_id IS NULL)));
IF (SELECT COUNT(*) FROM wf.v_wf_lot_history WHERE root_receipt_id = @r) <> 17
    INSERT #fail (msg) VALUES (CONCAT(N'lot history: expected 17 actions (receipt 6, tests 8, COA 3), got ',
                                      (SELECT COUNT(*) FROM wf.v_wf_lot_history WHERE root_receipt_id = @r)));
IF NOT EXISTS (SELECT 1 FROM lab.v_lab_receipt_history WHERE receipt_id = @r AND step_code = 'RELEASED' AND receipt_status = 'RELEASED'
               AND qmr_status = 'APPROVE' AND analysis_status = 'PASS' AND coa_status = 'PASS' AND tests_total = 2 AND tests_closed = 2
               AND tests_failed = 0 AND seq_in_year = 1 AND receipt_number LIKE N'RC20260420%')
    INSERT #fail (msg) VALUES (N'final receipt state wrong');
IF EXISTS (SELECT 1 FROM lab.v_lab_queue_wh_receive WHERE receipt_id = @r UNION ALL SELECT 1 FROM lab.v_lab_queue_wh_supervisor WHERE receipt_id = @r
           UNION ALL SELECT 1 FROM lab.v_lab_queue_qc_center WHERE receipt_id = @r UNION ALL SELECT 1 FROM lab.v_lab_queue_qmr WHERE receipt_id = @r
           UNION ALL SELECT 1 FROM lab.v_lab_queue_tester WHERE receipt_id = @r UNION ALL SELECT 1 FROM lab.v_lab_queue_reviewer WHERE receipt_id = @r
           UNION ALL SELECT 1 FROM lab.v_lab_queue_supervisor WHERE receipt_id = @r UNION ALL SELECT 1 FROM lab.v_lab_queue_coa_review WHERE receipt_id = @r)
    INSERT #fail (msg) VALUES (N'a released lot is still in a queue');
IF NOT EXISTS (SELECT 1 FROM lab.fn_lab_frequency_state(@r) WHERE period_type = 'Y' AND is_first = 1 AND first_received = 1)
    INSERT #fail (msg) VALUES (N'counters: lot should be the received first lot of its year');
IF (SELECT COUNT(*) FROM lab.v_lab_lot_trace WHERE receipt_id = @r AND judgement = 'PASS' AND sample_number = @sno) <> 2
    INSERT #fail (msg) VALUES (N'lot trace: expected 2 passed tests with the sample number');
IF (SELECT COUNT(*) FROM lab.t_lab_test_measurement m JOIN lab.t_lab_test_run tr ON tr.test_run_id = m.test_run_id WHERE tr.test_id IN (@t_lod, @t_tpc)) <> 9
    INSERT #fail (msg) VALUES (N'measurements: expected 4 LOD + 5 TPC values');
IF NOT EXISTS (SELECT 1 FROM intg.t_intg_outbox WHERE aggregate_id = @r AND event_type = 'LOT_RELEASED' AND outbox_status = 'NEW')
    INSERT #fail (msg) VALUES (N'outbox event missing');

-- #fail is a temp table and takes part in the transaction: keep the findings in a table variable across the ROLLBACK
DECLARE @found TABLE (id int, msg nvarchar(400));
INSERT @found SELECT id, msg FROM #fail;
ROLLBACK TRANSACTION;
SET IDENTITY_INSERT #fail ON;
INSERT #fail (id, msg) SELECT id, msg FROM @found;
SET IDENTITY_INSERT #fail OFF;

IF EXISTS (SELECT 1 FROM lab.t_lab_receipt WHERE lot_number = N'LC2604201')
    INSERT #fail (msg) VALUES (N'test data left behind');

IF EXISTS (SELECT 1 FROM #fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM #fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM #fail);
    PRINT @list;
    RAISERROR(N'rm/050_rm_lifecycle: %d violation(s) - see list above', 16, 1, @cnt);
    RETURN;
END
PRINT 'PASS rm/050_rm_lifecycle';

/* =====================================================================================
   tests/prod/050_bulk_fg_lifecycle.sql - phase 6 DoD: a Bulk lot and an FG lot packed from it, simulated in SQL
     Bulk: receive -> counters (D by mfg date) -> supervisor (process-control tests = BR-09 stand-in) -> PC entry /
           approval -> QC Center (sample, lab test) -> lab -> roll-up -> COMPLETE -> QMR APPROVE -> outbox LOT_RELEASED
     FG  : receive with machine / shift / bulk lot (lab.fn_lab_fg_bulk_lot, BR-08) -> ... -> QMR APPROVE ->
           outbox LOT_RELEASED + FG_TO_WMS (payload from intg.fn_intg_fg_to_wms_payload), enqueued twice = one row each
   Checks: every action is a defined transition, final states, parent link, counters, outbox rows with idempotency keys.
   Rolled back.
   ===================================================================================== */
SET NOCOUNT ON;
IF OBJECT_ID('tempdb..#fail') IS NOT NULL DROP TABLE #fail;
CREATE TABLE #fail (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);
GO
CREATE PROCEDURE #zt_move
    @entity varchar(30), @id bigint, @root bigint, @workflow varchar(50), @action varchar(20), @user nvarchar(40), @result varchar(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    -- compiled in tempdb (other collation): compare strings as flags or with COLLATE
    DECLARE @from int, @to int,
            @is_r bit = CASE WHEN @entity COLLATE Thai_CI_AS = 'RECEIPT' THEN 1 ELSE 0 END,
            @is_t bit = CASE WHEN @entity COLLATE Thai_CI_AS = 'TEST' THEN 1 ELSE 0 END;
    SELECT @from = current_step_id FROM lab.t_lab_receipt WHERE @is_r = 1 AND receipt_id = @id;
    SELECT @from = current_step_id FROM lab.t_lab_test    WHERE @is_t = 1 AND test_id = @id;
    SELECT @to = t.to_step_id FROM wf.t_wf_transition t JOIN wf.t_wf_workflow w ON w.workflow_id = t.workflow_id
    WHERE w.workflow_code = @workflow COLLATE Thai_CI_AS AND t.action_code = @action COLLATE Thai_CI_AS
      AND (t.from_step_id = @from OR (t.from_step_id IS NULL AND @from IS NULL));
    IF @to IS NULL
    BEGIN
        INSERT #fail (msg) VALUES (CONCAT(N'transition not allowed: ', @workflow, N' ', @action, N' on ', @entity, N' ', @id));
        RETURN;
    END
    UPDATE lab.t_lab_receipt SET current_step_id = @to WHERE @is_r = 1 AND receipt_id = @id;
    UPDATE lab.t_lab_test    SET current_step_id = @to WHERE @is_t = 1 AND test_id = @id;
    INSERT wf.t_wf_action_log (entity_type, entity_id, root_receipt_id, step_id, to_step_id, action_code, action_result, action_by)
    VALUES (@entity, @id, @root, @from, @to, @action, @result, @user);
END
GO
CREATE PROCEDURE #zt_lot
    @receipt bigint, @workflow varchar(50), @pc_user nvarchar(40)
AS
BEGIN
    -- from PROD_RECEIVE to RELEASED: supervisor with PC tests, PC entry / approval, QC Center, lab, QMR
    SET NOCOUNT ON;
    EXEC #zt_move 'RECEIPT', @receipt, @receipt, @workflow, 'SUBMIT', N'zt_prod';
    DECLARE @pc TABLE (test_id bigint);
    INSERT lab.t_lab_test (receipt_id, spec_id, test_origin, result_text, create_by)
    OUTPUT inserted.test_id INTO @pc
    SELECT r.receipt_id, sc.spec_id, 'PROCESS', sc.auto_result_text, N'zt_prodsup'
    FROM lab.t_lab_receipt r JOIN lab.v_lab_spec_current sc ON sc.item_id = r.item_id AND sc.stage_code = CONCAT('PC_', r.stage_code)
    WHERE r.receipt_id = @receipt;
    IF NOT EXISTS (SELECT 1 FROM @pc) INSERT #fail (msg) VALUES (CONCAT(N'no process-control test created for receipt ', @receipt));
    DECLARE @t bigint;
    DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT test_id FROM @pc;
    OPEN c; FETCH NEXT FROM c INTO @t;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        EXEC #zt_move 'TEST', @t, @receipt, 'PROCESS_CONTROL', 'CREATE', N'zt_prodsup';
        EXEC #zt_move 'TEST', @t, @receipt, 'PROCESS_CONTROL', 'SUBMIT', @pc_user;
        EXEC #zt_move 'TEST', @t, @receipt, 'PROCESS_CONTROL', 'PASS', N'zt_prodsup', 'PASS';
        UPDATE lab.t_lab_test SET judgement = 'PASS' WHERE test_id = @t;
        FETCH NEXT FROM c INTO @t;
    END
    CLOSE c; DEALLOCATE c;
    EXEC #zt_move 'RECEIPT', @receipt, @receipt, @workflow, 'SUBMIT', N'zt_prodsup';
    -- QC Center: sample + one lab test per current spec of the stage
    DECLARE @sample bigint = NEXT VALUE FOR lab.seq_sample_id;
    INSERT lab.t_lab_sample (sample_id, receipt_id, sample_number, create_by) VALUES (@sample, @receipt, CONCAT(N'ZT-S-', @receipt), N'zt_qcc');
    EXEC lab.usp_lab_frequency_mark_received @receipt;
    DECLARE @lab TABLE (test_id bigint);
    INSERT lab.t_lab_test (sample_id, receipt_id, spec_id, create_by)
    OUTPUT inserted.test_id INTO @lab
    SELECT @sample, r.receipt_id, sc.spec_id, N'zt_qcc'
    FROM lab.t_lab_receipt r JOIN lab.v_lab_spec_current sc ON sc.item_id = r.item_id AND sc.stage_code = r.stage_code
    WHERE r.receipt_id = @receipt;
    EXEC #zt_move 'RECEIPT', @receipt, @receipt, @workflow, 'RECEIVE', N'zt_qcc';
    DECLARE l CURSOR LOCAL FAST_FORWARD FOR SELECT test_id FROM @lab;
    OPEN l; FETCH NEXT FROM l INTO @t;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        EXEC #zt_move 'TEST', @t, @receipt, 'TEST_ANALYSIS', 'CREATE', N'zt_qcc';
        EXEC #zt_move 'TEST', @t, @receipt, 'TEST_ANALYSIS', 'SUBMIT', N'zt_tester';
        EXEC #zt_move 'TEST', @t, @receipt, 'TEST_ANALYSIS', 'PASS', N'zt_reviewer';
        EXEC #zt_move 'TEST', @t, @receipt, 'TEST_ANALYSIS', 'PASS', N'zt_qcsup', 'PASS';
        UPDATE lab.t_lab_test SET judgement = 'PASS', result_text = N'ok' WHERE test_id = @t;
        FETCH NEXT FROM l INTO @t;
    END
    CLOSE l; DEALLOCATE l;
    DECLARE @o TABLE (receipt_id bigint, analysis_status varchar(10), coa_status varchar(10), is_hold bit, chk_contaminant bit,
                      tests_total smallint, tests_closed smallint, tests_failed smallint, results_complete bit);
    INSERT @o EXEC lab.usp_lab_rollup_receipt @receipt;
    IF NOT EXISTS (SELECT 1 FROM @o WHERE results_complete = 1 AND analysis_status = 'PASS')
        INSERT #fail (msg) VALUES (CONCAT(N'results not complete for receipt ', @receipt));
    EXEC #zt_move 'RECEIPT', @receipt, @receipt, @workflow, 'COMPLETE', N'system';
    EXEC #zt_move 'RECEIPT', @receipt, @receipt, @workflow, 'APPROVE', N'zt_qmr', 'APPROVE';
    UPDATE lab.t_lab_receipt SET qmr_status = 'APPROVE', qmr_by = N'zt_qmr', qmr_date = GETDATE(), receipt_status = 'RELEASED' WHERE receipt_id = @receipt;
END
GO
SET NOCOUNT ON;
SET XACT_ABORT OFF;
BEGIN TRANSACTION;

/* ---- masters: bulk item -> FG item, PC + production specs, production warehouses / line / machine */
DECLARE @bk int, @fg int, @whB int, @whF int, @mc int, @uom smallint = (SELECT uom_id FROM mst.t_mst_uom WHERE uom_code = 'KG');
INSERT mst.t_mst_item (item_number, item_name, item_type, base_uom_id, create_by) VALUES (N'ZT-LC-BK', N'zt bulk', 'BULK', @uom, N'zt'); SET @bk = SCOPE_IDENTITY();
INSERT mst.t_mst_item (item_number, item_name, item_type, base_uom_id, create_by) VALUES (N'ZT-LC-FG', N'zt fg', 'FG', @uom, N'zt'); SET @fg = SCOPE_IDENTITY();
INSERT mst.t_mst_item_qc_profile (item_id, has_process_control, requires_bulk_link, create_by) VALUES (@bk, 1, 0, N'zt'), (@fg, 1, 1, N'zt');
INSERT mst.t_mst_item_relation (parent_item_id, child_item_id, relation_type, qty_per, create_by) VALUES (@bk, @fg, 'BULK_FG', 0.5, N'zt');
INSERT mst.t_mst_location (location_type, location_code, location_name, flow_code, create_by) VALUES ('WH', N'ZT-LC-B', N'zt', 'BULK', N'zt'); SET @whB = SCOPE_IDENTITY();
INSERT mst.t_mst_location (location_type, location_code, location_name, flow_code, create_by) VALUES ('WH', N'ZT-LC-F', N'zt', 'FG', N'zt'); SET @whF = SCOPE_IDENTITY();
INSERT mst.t_mst_equipment (equipment_code, equipment_name, equipment_type, location_id, create_by) VALUES (N'ZT-LC-PK', N'zt', 'PACKING_MACHINE', @whF, N'zt'); SET @mc = SCOPE_IDENTITY();
INSERT lab.t_lab_test_method (method_code, test_item_name, analysis_group, result_type, create_by) VALUES ('ZT_LC_PC', N'zt pc', 'PROCESS', 'TEXT', N'zt');
DECLARE @pcm int = SCOPE_IDENTITY();
INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, prefix_limit, limit_text, auto_result_text, effective_from, create_by)
VALUES (@bk, @pcm, 'PC_BULK', 'NONE', N'15 min', N'15 min', '2026-01-01', N'zt'), (@fg, @pcm, 'PC_FG', 'TEXT', N'No leak', N'No leak', '2026-01-01', N'zt');
INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, prefix_limit, limit_max, frequency_code, effective_from, create_by)
SELECT x.item, m.test_method_id, x.stage, '<=', 5, '1/D', '2026-01-01', N'zt'
FROM (VALUES (@bk, 'BULK'), (@fg, 'FG')) x (item, stage) CROSS JOIN lab.t_lab_test_method m WHERE m.method_code = 'CHE_LOD';

/* ---- Bulk lot */
DECLARE @no nvarchar(50), @bulk bigint = NEXT VALUE FOR lab.seq_receipt_id;
EXEC mst.usp_mst_running_next 'RECEIPT', '2026-05-04', @no OUTPUT;
INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, location_id, line_code, lot_number, qty_received, uom_id,
                          mfg_date, receive_date, create_by)
VALUES (@bulk, @no, 'BULK', @bk, @whB, N'L1', N'BLC260504', 2000, @uom, '2026-05-04', '2026-05-04', N'zt_prod');
EXEC #zt_move 'RECEIPT', @bulk, @bulk, 'BULK_RECEIPT', 'CREATE', N'zt_prod';
EXEC lab.usp_lab_frequency_register @bulk;
EXEC #zt_lot @bulk, 'BULK_RECEIPT', N'zt_prod';
DECLARE @key varchar(100) = CONCAT('LOT_RELEASED:', @bulk), @payload nvarchar(max) = CONCAT(N'{"receipt_id":', @bulk, N'}');
EXEC intg.usp_intg_outbox_enqueue 'LOT_RELEASED', @bulk, @key, @payload, N'zt_qmr';

/* ---- FG lot packed from the bulk lot: BR-08 data first */
DECLARE @parent bigint, @required bit;
SELECT @parent = bulk_receipt_id, @required = bulk_required FROM lab.fn_lab_fg_bulk_lot(@fg, @whF, N'BLC260504');
IF @required <> 1 OR @parent <> @bulk INSERT #fail (msg) VALUES (N'BR-08: the bulk lot should be required and found');
DECLARE @fgr bigint = NEXT VALUE FOR lab.seq_receipt_id;
EXEC mst.usp_mst_running_next 'RECEIPT', '2026-05-05', @no OUTPUT;
INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, location_id, line_code, equipment_id, shift_code, parent_receipt_id,
                          lot_number, qty_received, uom_id, mfg_date, receive_date, create_by)
VALUES (@fgr, @no, 'FG', @fg, @whF, N'L9', @mc, '1', @parent, N'FLC2605051', 4000, @uom, '2026-05-05', '2026-05-05', N'zt_prod');
EXEC #zt_move 'RECEIPT', @fgr, @fgr, 'FG_RECEIPT', 'CREATE', N'zt_prod';
EXEC lab.usp_lab_frequency_register @fgr;
-- the same lot again on the same machine and shift this year is refused (BR-08 duplicate)
BEGIN TRY
    SAVE TRANSACTION dup;
    INSERT lab.t_lab_receipt (receipt_number, stage_code, item_id, location_id, equipment_id, shift_code, lot_number, receive_date, create_by)
    VALUES (N'ZT-LC-DUP', 'FG', @fg, @whF, @mc, '1', N'FLC2605051', '2026-09-01', N'zt_prod');
    INSERT #fail (msg) VALUES (N'duplicate FG lot accepted');
END TRY
BEGIN CATCH
    IF XACT_STATE() = 1 ROLLBACK TRANSACTION dup;
END CATCH
EXEC #zt_lot @fgr, 'FG_RECEIPT', N'zt_prod';
DECLARE @fgpayload nvarchar(max) = (SELECT payload_json FROM intg.fn_intg_fg_to_wms_payload(@fgr));
SET @key = CONCAT('FG_TO_WMS:', @fgr);
EXEC intg.usp_intg_outbox_enqueue 'FG_TO_WMS', @fgr, @key, @fgpayload, N'zt_qmr';
EXEC intg.usp_intg_outbox_enqueue 'FG_TO_WMS', @fgr, @key, @fgpayload, N'zt_qmr';           -- retry: no second row
SET @key = CONCAT('LOT_RELEASED:', @fgr); SET @payload = CONCAT(N'{"receipt_id":', @fgr, N'}');
EXEC intg.usp_intg_outbox_enqueue 'LOT_RELEASED', @fgr, @key, @payload, N'zt_qmr';

/* ---- checks */
INSERT #fail (msg)
SELECT CONCAT(N'action log row without a defined transition: ', al.entity_type, N' ', al.action_code)
FROM wf.t_wf_action_log al
WHERE al.root_receipt_id IN (@bulk, @fgr)
  AND NOT EXISTS (SELECT 1 FROM wf.t_wf_transition t WHERE t.action_code = al.action_code AND t.to_step_id = al.to_step_id
                  AND (t.from_step_id = al.step_id OR (t.from_step_id IS NULL AND al.step_id IS NULL)));
INSERT #fail (msg)
SELECT CONCAT(N'final state wrong: ', lot_number, N' ', step_code, N' ', receipt_status, N' ', qmr_status, N' ', tests_total, N'/', tests_closed)
FROM lab.v_lab_receipt_history
WHERE receipt_id IN (@bulk, @fgr)
  AND NOT (step_code = 'RELEASED' AND receipt_status = 'RELEASED' AND qmr_status = 'APPROVE' AND analysis_status = 'PASS'
           AND tests_total = 2 AND tests_closed = 2 AND tests_failed = 0);
IF NOT EXISTS (SELECT 1 FROM lab.t_lab_receipt WHERE receipt_id = @fgr AND parent_receipt_id = @bulk AND receive_year = 2026)
    INSERT #fail (msg) VALUES (N'FG lot does not refer to its bulk lot');
IF (SELECT COUNT(*) FROM wf.t_wf_action_log WHERE root_receipt_id = @bulk) <> 13
    INSERT #fail (msg) VALUES (CONCAT(N'bulk lot history: expected 13 actions (receipt 6, PC 3, lab 4), got ', (SELECT COUNT(*) FROM wf.t_wf_action_log WHERE root_receipt_id = @bulk)));
IF NOT EXISTS (SELECT 1 FROM lab.fn_lab_frequency_state(@bulk) WHERE period_type = 'D' AND is_first = 1 AND first_received = 1 AND period_key = '2026-05-04')
    INSERT #fail (msg) VALUES (N'bulk lot should be the received first lot of its mfg date');
INSERT #fail (msg)
SELECT CONCAT(N'outbox: expected one row for ', x.k)
FROM (VALUES (CONCAT('LOT_RELEASED:', @bulk)), (CONCAT('LOT_RELEASED:', @fgr)), (CONCAT('FG_TO_WMS:', @fgr))) x (k)
WHERE (SELECT COUNT(*) FROM intg.t_intg_outbox o WHERE o.idempotency_key = x.k AND o.outbox_status = 'NEW') <> 1;
IF NOT EXISTS (SELECT 1 FROM intg.t_intg_outbox WHERE idempotency_key = CONCAT('FG_TO_WMS:', @fgr)
               AND JSON_VALUE(payload_json, '$.lot_number') = N'FLC2605051' AND JSON_VALUE(payload_json, '$.final_conclusion') = N'APPROVE')
    INSERT #fail (msg) VALUES (N'FG_TO_WMS payload does not carry the released lot');
IF EXISTS (SELECT 1 FROM lab.v_lab_queue_pc_test WHERE receipt_id IN (@bulk, @fgr) UNION ALL SELECT 1 FROM lab.v_lab_queue_pc_approval WHERE receipt_id IN (@bulk, @fgr)
           UNION ALL SELECT 1 FROM lab.v_lab_queue_fg_qmr WHERE receipt_id = @fgr UNION ALL SELECT 1 FROM lab.v_lab_queue_bulk_qmr WHERE receipt_id = @bulk)
    INSERT #fail (msg) VALUES (N'a released lot is still in a queue');

-- #fail is a temp table and takes part in the transaction: keep the findings in a table variable across the ROLLBACK
DECLARE @found TABLE (id int, msg nvarchar(400));
INSERT @found SELECT id, msg FROM #fail;
ROLLBACK TRANSACTION;
SET IDENTITY_INSERT #fail ON;
INSERT #fail (id, msg) SELECT id, msg FROM @found;
SET IDENTITY_INSERT #fail OFF;

IF EXISTS (SELECT 1 FROM #fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM #fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM #fail);
    PRINT @list;
    RAISERROR(N'prod/050_bulk_fg_lifecycle: %d violation(s) - see list above', 16, 1, @cnt);
    RETURN;
END
PRINT 'PASS prod/050_bulk_fg_lifecycle';

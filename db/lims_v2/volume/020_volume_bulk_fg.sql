/* volume/020_volume_bulk_fg.sql - DEV volume data for Bulk / FG (Reset-LimsLocalDb.ps1 -WithVolumeData).
   2,000 Bulk and 2,000 FG lots over 2024-2026 on 2 production warehouses x 3 lines, 3 lab tests and 2 process-control
   tests per lot, FG lots linked to a bulk lot; about 5 % open, spread over the BULK_RECEIPT / FG_RECEIPT steps, the
   test steps and the process-control steps. Own masters (VOL-BK*, VOL-FG*, VOL-SP, VOL-EX), deterministic, invented
   values, registered in the frequency counters. Used by tests/rm/060_queue_plans.ps1. */
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF EXISTS (SELECT 1 FROM mst.t_mst_item WHERE item_number = N'VOL-BK01')
BEGIN PRINT 'bulk / fg volume data already loaded'; RETURN; END

DECLARE @lots int = 2000;   -- per stage
BEGIN TRANSACTION;

/* ---- masters */
;WITH n AS (SELECT TOP (20) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS i FROM sys.all_objects)
INSERT mst.t_mst_item (item_number, item_name, item_type, create_by)
SELECT CONCAT(N'VOL-', CASE WHEN i <= 10 THEN N'BK' ELSE N'FG' END, RIGHT(CONCAT('0', (i - 1) % 10 + 1), 2)),
       CONCAT(N'Volume ', CASE WHEN i <= 10 THEN N'bulk ' ELSE N'FG ' END, (i - 1) % 10 + 1), CASE WHEN i <= 10 THEN 'BULK' ELSE 'FG' END, N'volume'
FROM n;
INSERT mst.t_mst_item_relation (parent_item_id, child_item_id, relation_type, create_by)
SELECT b.item_id, f.item_id, 'BULK_FG', N'volume'
FROM mst.t_mst_item b JOIN mst.t_mst_item f ON f.item_number = REPLACE(b.item_number, N'-BK', N'-FG')
WHERE b.item_number LIKE N'VOL-BK%';
INSERT mst.t_mst_location (location_type, location_code, location_name, flow_code, create_by)
VALUES ('WH', N'VOL-SP', N'Volume bulk plant', 'BULK', N'volume'), ('WH', N'VOL-EX', N'Volume FG plant', 'FG', N'volume');
INSERT lab.t_lab_test_method (method_code, test_item_name, analysis_group, result_type, legacy_method, create_by)
VALUES ('VOL_PC_1', N'Volume process control 1', 'PROCESS', 'TEXT', 'process_control', N'volume'),
       ('VOL_PC_2', N'Volume process control 2', 'PROCESS', 'TEXT', 'process_control', N'volume');
-- same shape as the ETL-loaded process controls: one text result parameter
INSERT lab.t_lab_test_parameter (test_method_id, parameter_code, parameter_name, data_type, is_result, sort_order, create_by)
SELECT test_method_id, 'result', N'Result', 'TEXT', 1, 10, N'volume' FROM lab.t_lab_test_method WHERE method_code IN ('VOL_PC_1', 'VOL_PC_2');
INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, frequency_code, effective_from, create_by)
SELECT i.item_id, m.test_method_id, CASE WHEN m.analysis_group = 'PROCESS' THEN CONCAT('PC_', i.item_type) ELSE i.item_type END,
       CASE WHEN m.analysis_group = 'PROCESS' THEN '1/L' ELSE '1/D' END, '2024-01-01', N'volume'
FROM mst.t_mst_item i
CROSS JOIN lab.t_lab_test_method m
WHERE (i.item_number LIKE N'VOL-BK%' OR i.item_number LIKE N'VOL-FG%')
  AND m.method_code IN ('CHE_LOD', 'CHE_NACL', 'MIC_TPC', 'VOL_PC_1', 'VOL_PC_2');

DECLARE @st TABLE (code varchar(60) PRIMARY KEY, step_id int);
INSERT @st SELECT CONCAT(w.workflow_code, '.', s.step_code), s.step_id FROM wf.t_wf_workflow_step s JOIN wf.t_wf_workflow w ON w.workflow_id = s.workflow_id;

/* ---- lots: k = 0..2*@lots-1, even k = bulk, odd k = FG packed from the bulk lot k-1 */
CREATE TABLE #p (k int PRIMARY KEY, receipt_id bigint, stage varchar(10) COLLATE DATABASE_DEFAULT, item_id int, location_id int,
                 line nvarchar(20) COLLATE DATABASE_DEFAULT, receive_date date, open_step varchar(30) COLLATE DATABASE_DEFAULT NULL);
;WITH n AS (SELECT TOP (@lots * 2) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS k FROM sys.all_objects a CROSS JOIN sys.all_objects b)
INSERT #p (k, receipt_id, stage, item_id, location_id, line, receive_date, open_step)
SELECT n.k, NEXT VALUE FOR lab.seq_receipt_id, CASE WHEN n.k % 2 = 0 THEN 'BULK' ELSE 'FG' END, i.item_id, l.location_id,
       CONCAT(N'L', n.k / 2 % 3 + 1), DATEADD(day, (n.k / 2) * 1095 / @lots, '2024-01-01'),
       CASE WHEN n.k / 2 >= @lots * 95 / 100 THEN CHOOSE(n.k / 2 % 5 + 1, 'PROD_RECEIVE', 'PROD_SUPERVISOR', 'QC_CENTER', 'IN_LAB', 'QMR') END
FROM n
JOIN mst.t_mst_item i ON i.item_number = CONCAT(N'VOL-', CASE WHEN n.k % 2 = 0 THEN N'BK' ELSE N'FG' END, RIGHT(CONCAT('0', n.k / 2 % 10 + 1), 2))
JOIN mst.t_mst_location l ON l.location_code = CASE WHEN n.k % 2 = 0 THEN N'VOL-SP' ELSE N'VOL-EX' END;

INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, location_id, line_code, equipment_id, shift_code, parent_receipt_id,
                          lot_number, qty_received, mfg_date, receive_date, requires_analysis, analysis_status, qmr_status, receipt_status,
                          current_step_id, create_by, create_date)
SELECT p.receipt_id, CONCAT(N'VOLP', RIGHT(CONCAT('00000', p.k), 6)), p.stage, p.item_id, p.location_id, p.line, NULL, CHOOSE(p.k % 3 + 1, '1', '2', '3'),
       CASE WHEN p.stage = 'FG' THEN b.receipt_id END,
       CONCAT(LEFT(p.stage, 1), FORMAT(p.receive_date, 'yyMMdd'), RIGHT(CONCAT('000', p.k), 4)), 1000, p.receive_date, p.receive_date, 1,
       CASE WHEN p.open_step IS NULL THEN 'PASS' WHEN p.open_step IN ('IN_LAB', 'QMR') THEN 'PROCESSING' ELSE 'PENDING' END,
       CASE WHEN p.open_step IS NULL THEN 'APPROVE' ELSE 'PENDING' END,
       CASE WHEN p.open_step IS NULL THEN 'RELEASED' ELSE 'OPEN' END,
       s.step_id, N'volume', DATEADD(hour, 7 + p.k % 10, CAST(p.receive_date AS datetime))
FROM #p p
LEFT JOIN #p b ON b.k = p.k - 1 AND p.stage = 'FG'
JOIN @st s ON s.code = CONCAT(p.stage, '_RECEIPT.', ISNULL(p.open_step, 'RELEASED'));

/* ---- tests: process control for lots past PROD_RECEIVE (open at PROD_SUPERVISOR), lab tests for lots in the lab or later */
INSERT lab.t_lab_test (receipt_id, spec_id, test_origin, judgement, current_step_id, due_date, create_by, create_date)
SELECT p.receipt_id, sp.spec_id, 'PROCESS', CASE WHEN p.open_step = 'PROD_SUPERVISOR' THEN NULL ELSE 'PASS' END, s.step_id,
       p.receive_date, N'volume', DATEADD(hour, 9, CAST(p.receive_date AS datetime))
FROM #p p
JOIN lab.t_lab_spec sp ON sp.item_id = p.item_id AND sp.stage_code = CONCAT('PC_', p.stage)
JOIN @st s ON s.code = CASE WHEN p.open_step = 'PROD_SUPERVISOR' THEN CHOOSE(p.k % 2 + 1, 'PROCESS_CONTROL.PC_TEST', 'PROCESS_CONTROL.PC_APPROVAL')
                            ELSE 'PROCESS_CONTROL.CLOSED' END
WHERE ISNULL(p.open_step, '') <> 'PROD_RECEIVE';
INSERT lab.t_lab_test (receipt_id, spec_id, test_origin, judgement, current_step_id, due_date, create_by, create_date)
SELECT p.receipt_id, sp.spec_id, 'AUTO', CASE WHEN p.open_step = 'IN_LAB' AND sp.rn > 1 THEN NULL ELSE 'PASS' END, s.step_id,
       DATEADD(day, 2, p.receive_date), N'volume', DATEADD(hour, 11, CAST(p.receive_date AS datetime))
FROM #p p
CROSS APPLY (SELECT spec_id, ROW_NUMBER() OVER (ORDER BY spec_id) AS rn FROM lab.t_lab_spec WHERE item_id = p.item_id AND stage_code = p.stage) sp
JOIN @st s ON s.code = CASE WHEN p.open_step = 'IN_LAB' AND sp.rn > 1 THEN CHOOSE(sp.rn % 3 + 1, 'TEST_ANALYSIS.TESTER', 'TEST_ANALYSIS.REVIEWER', 'TEST_ANALYSIS.SUPERVISOR')
                            ELSE 'TEST_ANALYSIS.CLOSED' END
WHERE p.open_step IS NULL OR p.open_step IN ('IN_LAB', 'QMR');

/* ---- counters in create order */
DECLARE @id bigint;
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT receipt_id FROM #p ORDER BY k;
OPEN c; FETCH NEXT FROM c INTO @id;
WHILE @@FETCH_STATUS = 0
BEGIN
    EXEC lab.usp_lab_frequency_register @id;
    FETCH NEXT FROM c INTO @id;
END
CLOSE c; DEALLOCATE c;

UPDATE STATISTICS lab.t_lab_receipt; UPDATE STATISTICS lab.t_lab_test;
DECLARE @nr int = (SELECT COUNT(*) FROM #p);
DECLARE @nt int = (SELECT COUNT(*) FROM lab.t_lab_test t JOIN #p p ON p.receipt_id = t.receipt_id);
PRINT CONCAT('volume bulk / fg: ', @nr, ' receipts, ', @nt, ' tests');
DROP TABLE #p;
COMMIT TRANSACTION;

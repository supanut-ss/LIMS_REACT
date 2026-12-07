/* volume/010_volume_rm.sql - DEV volume data for the RM flow (Reset-LimsLocalDb.ps1 -WithVolumeData).
   ~10,000 RM / PM / JP receipts over 3 years (2024-2026), 6 tests each (~60,000), a supplier COA review for half of
   them, registered in the frequency counters in create order. About 5 % of the lots are still open, spread over the
   RM_RECEIPT steps and the test steps, the rest is released / quarantined with closed tests - the shape the queue
   indexes are built for (few open rows, many closed). Own masters (VOL-*), deterministic (no RAND), invented values.
   Used by tests/rm/060_queue_plans.ps1 (actual execution plans + timing). Not loaded by a normal reset. */
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF EXISTS (SELECT 1 FROM mst.t_mst_item WHERE item_number = N'VOL-0001')
BEGIN PRINT 'volume data already loaded'; RETURN; END

DECLARE @receipts int = 10000;
BEGIN TRANSACTION;   -- all or nothing (XACT_ABORT rolls back on any error)

/* ---- masters: 50 items, 10 suppliers, 6 specs per item */
;WITH n AS (SELECT TOP (50) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS i FROM sys.all_objects)
INSERT mst.t_mst_item (item_number, item_name, item_type, create_by)
SELECT CONCAT(N'VOL-', RIGHT(CONCAT('000', i), 4)), CONCAT(N'Volume item ', i), CASE WHEN i % 5 = 0 THEN 'PM' ELSE 'RM' END, N'volume' FROM n;
;WITH n AS (SELECT TOP (10) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS i FROM sys.all_objects)
INSERT mst.t_mst_partner (partner_type, partner_code, partner_name, create_by)
SELECT 'SUPPLIER', CONCAT(N'VOL-S', RIGHT(CONCAT('0', i), 2)), CONCAT(N'Volume supplier ', i), N'volume' FROM n;

DECLARE @items TABLE (n int IDENTITY(0, 1), item_id int, item_type varchar(10));
INSERT @items (item_id, item_type) SELECT item_id, item_type FROM mst.t_mst_item WHERE item_number LIKE N'VOL-%' ORDER BY item_number;
DECLARE @sups TABLE (n int IDENTITY(0, 1), partner_id int);
INSERT @sups (partner_id) SELECT partner_id FROM mst.t_mst_partner WHERE partner_code LIKE N'VOL-S%' ORDER BY partner_code;
DECLARE @locs TABLE (n int IDENTITY(0, 1), location_id int);
INSERT @locs (location_id) SELECT location_id FROM mst.t_mst_location WHERE location_type = 'WH' AND location_code IN (N'RM', N'PM', N'JP') ORDER BY location_code;

INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, prefix_limit, limit_max, frequency_code, effective_from, create_by)
SELECT i.item_id, m.test_method_id, i.item_type, '<=', 100, '1/L', '2024-01-01', N'volume'
FROM @items i
CROSS JOIN (SELECT test_method_id FROM lab.t_lab_test_method WHERE method_code IN ('CHE_LOD', 'CHE_PH', 'MIC_TPC', 'MIC_YEAST_MOLD', 'MIC_SALMONELLA', 'SEN_GENERAL')) m;

/* ---- steps */
DECLARE @st TABLE (code varchar(60) PRIMARY KEY, step_id int);
INSERT @st SELECT CONCAT(w.workflow_code, '.', s.step_code), s.step_id
FROM wf.t_wf_workflow_step s JOIN wf.t_wf_workflow w ON w.workflow_id = s.workflow_id;

/* ---- receipts: lot k is received on day k * 1095 / @receipts of 2024; the last 5 % are open */
CREATE TABLE #r (k int PRIMARY KEY, receipt_id bigint, item_id int, partner_id int, location_id int,
                 stage varchar(10) COLLATE DATABASE_DEFAULT,                 -- temp tables take the tempdb collation otherwise
                 receive_date date, open_step varchar(60) COLLATE DATABASE_DEFAULT NULL, requires_coa bit);
;WITH n AS (SELECT TOP (@receipts) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS k FROM sys.all_objects a CROSS JOIN sys.all_objects b)
INSERT #r (k, receipt_id, item_id, partner_id, location_id, stage, receive_date, open_step, requires_coa)
SELECT n.k, NEXT VALUE FOR lab.seq_receipt_id, i.item_id, s.partner_id, l.location_id,
       CASE WHEN i.item_type = 'PM' THEN 'PM' WHEN n.k % 7 = 0 THEN 'JP' ELSE 'RM' END,
       DATEADD(day, n.k * 1095 / @receipts, '2024-01-01'),
       CASE WHEN n.k >= @receipts * 95 / 100 THEN CHOOSE(n.k % 6 + 1, 'RM_RECEIPT.WH_RECEIVE', 'RM_RECEIPT.WH_SUPERVISOR', 'RM_RECEIPT.QC_CENTER',
                                                         'RM_RECEIPT.IN_LAB', 'RM_RECEIPT.IN_LAB', 'RM_RECEIPT.QMR') END,
       CASE WHEN n.k % 2 = 0 THEN 1 ELSE 0 END
FROM n
JOIN @items i ON i.n = n.k % 50
JOIN @sups s  ON s.n = n.k % 10
JOIN @locs l  ON l.n = n.k % 3;

INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, partner_id, location_id, lot_number, qty_received,
                          receive_date, requires_coa, requires_analysis, coa_status, analysis_status, qmr_status, receipt_status,
                          current_step_id, create_by, create_date)
SELECT r.receipt_id, CONCAT(N'VOL', RIGHT(CONCAT('00000', r.k), 6)), r.stage, r.item_id, r.partner_id, r.location_id,
       CONCAT(N'V', FORMAT(r.receive_date, 'yyMMdd'), RIGHT(CONCAT('00', r.k % 100), 2)), 100, r.receive_date, r.requires_coa, 1,
       CASE WHEN r.requires_coa = 0 THEN 'N/A' WHEN r.open_step IS NULL THEN 'PASS' ELSE 'PENDING' END,
       CASE WHEN r.open_step IS NULL THEN CASE WHEN r.k % 40 = 0 THEN 'NOT PASS' ELSE 'PASS' END
            WHEN r.open_step IN ('RM_RECEIPT.IN_LAB', 'RM_RECEIPT.QMR') THEN 'PROCESSING' ELSE 'PENDING' END,
       CASE WHEN r.open_step IS NULL THEN CASE WHEN r.k % 40 = 0 THEN 'QUARANTINE N/C' ELSE 'APPROVE' END ELSE 'PENDING' END,
       CASE WHEN r.open_step IS NULL THEN CASE WHEN r.k % 40 = 0 THEN 'QUARANTINED' ELSE 'RELEASED' END ELSE 'OPEN' END,
       s.step_id, N'volume', DATEADD(hour, 8 + r.k % 9, CAST(r.receive_date AS datetime))
FROM #r r
JOIN @st s ON s.code = COALESCE(r.open_step, CASE WHEN r.k % 40 = 0 THEN 'RM_RECEIPT.QUARANTINED' ELSE 'RM_RECEIPT.RELEASED' END);

/* ---- tests: 6 per lot that reached the lab; open lots in IN_LAB / QMR keep part of their tests open */
INSERT lab.t_lab_test (receipt_id, spec_id, test_origin, judgement, current_step_id, due_date, create_by, create_date)
SELECT r.receipt_id, sp.spec_id, 'AUTO',
       CASE WHEN r.open_step = 'RM_RECEIPT.IN_LAB' AND sp.rn > 2 THEN NULL
            WHEN r.k % 40 = 0 AND sp.rn = 1 THEN 'NOT PASS' ELSE 'PASS' END,
       s.step_id, DATEADD(day, 3, r.receive_date), N'volume', DATEADD(hour, 10, CAST(r.receive_date AS datetime))
FROM #r r
CROSS APPLY (SELECT spec_id, ROW_NUMBER() OVER (ORDER BY spec_id) AS rn FROM lab.t_lab_spec WHERE item_id = r.item_id) sp
JOIN @st s ON s.code = CASE WHEN r.open_step = 'RM_RECEIPT.IN_LAB' AND sp.rn > 2
                            THEN CHOOSE(sp.rn % 3 + 1, 'TEST_ANALYSIS.TESTER', 'TEST_ANALYSIS.REVIEWER', 'TEST_ANALYSIS.SUPERVISOR')
                            ELSE 'TEST_ANALYSIS.CLOSED' END
WHERE r.open_step IS NULL OR r.open_step IN ('RM_RECEIPT.IN_LAB', 'RM_RECEIPT.QMR');

/* ---- supplier COA review (QC) for lots that need a COA */
INSERT lab.t_lab_document_review (receipt_id, review_type, review_result, current_step_id, create_by)
SELECT r.receipt_id, 'QC', CASE WHEN r.open_step IS NULL THEN 'PASS' END, s.step_id, N'volume'
FROM #r r
JOIN @st s ON s.code = CASE WHEN r.open_step IS NULL THEN 'COA_REVIEW_QC.CLOSED'
                            WHEN r.k % 2 = 0 THEN 'COA_REVIEW_QC.QC_COA' ELSE 'COA_REVIEW_QC.QC_SUPERVISOR' END
WHERE r.requires_coa = 1 AND (r.open_step IS NULL OR r.open_step IN ('RM_RECEIPT.IN_LAB', 'RM_RECEIPT.QMR', 'RM_RECEIPT.QC_CENTER'));

/* ---- frequency counters in create order (the way receipts are registered) */
DECLARE @id bigint;
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT receipt_id FROM #r ORDER BY k;
OPEN c; FETCH NEXT FROM c INTO @id;
WHILE @@FETCH_STATUS = 0
BEGIN
    EXEC lab.usp_lab_frequency_register @id;
    FETCH NEXT FROM c INTO @id;
END
CLOSE c; DEALLOCATE c;

UPDATE STATISTICS lab.t_lab_receipt; UPDATE STATISTICS lab.t_lab_test; UPDATE STATISTICS lab.t_lab_document_review;
DECLARE @nr int = (SELECT COUNT(*) FROM #r);
DECLARE @nt int = (SELECT COUNT(*) FROM lab.t_lab_test t JOIN #r r ON r.receipt_id = t.receipt_id);
PRINT CONCAT('volume: ', @nr, ' receipts, ', @nt, ' tests');
DROP TABLE #r;
COMMIT TRANSACTION;

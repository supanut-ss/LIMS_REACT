/* =====================================================================================
   tests/rm/030_rollup.sql - lab.usp_lab_rollup_receipt (design section 6.4): analysis / COA status of a lot after
   test plan, closes, a retest (QMR recheck) and the QC / QA COA reviews; results_complete. Rolled back.
   ===================================================================================== */
SET NOCOUNT ON;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);
DECLARE @o TABLE (receipt_id bigint, analysis_status varchar(10), coa_status varchar(10), is_hold bit, chk_contaminant bit,
                  tests_total smallint, tests_closed smallint, tests_failed smallint, results_complete bit);
DECLARE @step varchar(200);

BEGIN TRANSACTION;
DECLARE @item int, @wh int = (SELECT location_id FROM mst.t_mst_location WHERE location_type = 'WH' AND location_code = N'RM');
INSERT mst.t_mst_item (item_number, item_name, item_type, create_by) VALUES (N'ZT-RU-1', N'rollup', 'RM', N'zt'); SET @item = SCOPE_IDENTITY();
DECLARE @s1 int, @s2 int, @s3 int;
INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, effective_from, create_by)
SELECT @item, test_method_id, 'RM', '2026-01-01', N'zt' FROM lab.t_lab_test_method WHERE method_code IN ('CHE_LOD', 'MIC_TPC', 'CHE_PH');
SELECT @s1 = MIN(spec_id), @s3 = MAX(spec_id) FROM lab.t_lab_spec WHERE item_id = @item;
SET @s2 = (SELECT spec_id FROM lab.t_lab_spec WHERE item_id = @item AND spec_id NOT IN (@s1, @s3));

DECLARE @r bigint = NEXT VALUE FOR lab.seq_receipt_id;
INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, location_id, lot_number, receive_date, requires_coa, requires_analysis, create_by)
VALUES (@r, N'ZT-RU-1', 'RM', @item, @wh, N'RU001', '2026-04-01', 1, 1, N'zt');

DECLARE @check TABLE (seq int IDENTITY, label nvarchar(100), analysis varchar(10), coa varchar(10), total int, closed int, failed int, complete bit);

/* 1. nothing yet */
DELETE @o; INSERT @o EXEC lab.usp_lab_rollup_receipt @r;
INSERT @check (label, analysis, coa, total, closed, failed, complete) VALUES (N'no tests, no review', 'PENDING', 'PENDING', 0, 0, 0, 0);
INSERT @fail (msg) SELECT CONCAT(N'step 1: ', analysis_status, N'/', coa_status, N'/', tests_total) FROM @o
WHERE NOT (analysis_status = 'PENDING' AND coa_status = 'PENDING' AND tests_total = 0 AND results_complete = 0);

/* 2. test plan: 3 tests */
DECLARE @t1 bigint = NEXT VALUE FOR lab.seq_test_id;
DECLARE @t2 bigint = NEXT VALUE FOR lab.seq_test_id;
DECLARE @t3 bigint = NEXT VALUE FOR lab.seq_test_id;
INSERT lab.t_lab_test (test_id, receipt_id, spec_id, create_by) VALUES (@t1, @r, @s1, N'zt'), (@t2, @r, @s2, N'zt'), (@t3, @r, @s3, N'zt');
DELETE @o; INSERT @o EXEC lab.usp_lab_rollup_receipt @r;
INSERT @fail (msg) SELECT CONCAT(N'step 2: ', analysis_status, N' ', tests_total) FROM @o WHERE NOT (analysis_status = 'PROCESSING' AND tests_total = 3 AND tests_closed = 0);

/* 3. two closed (PASS, NOT PASS) -> still processing */
UPDATE lab.t_lab_test SET judgement = 'PASS' WHERE test_id = @t1;
UPDATE lab.t_lab_test SET judgement = 'NOT PASS' WHERE test_id = @t2;
DELETE @o; INSERT @o EXEC lab.usp_lab_rollup_receipt @r;
INSERT @fail (msg) SELECT CONCAT(N'step 3: ', analysis_status, N' ', tests_closed, N' ', tests_failed) FROM @o
WHERE NOT (analysis_status = 'PROCESSING' AND tests_closed = 2 AND tests_failed = 1);

/* 4. all closed, one failed -> NOT PASS */
UPDATE lab.t_lab_test SET judgement = 'PASS' WHERE test_id = @t3;
DELETE @o; INSERT @o EXEC lab.usp_lab_rollup_receipt @r;
INSERT @fail (msg) SELECT CONCAT(N'step 4: ', analysis_status) FROM @o WHERE NOT (analysis_status = 'NOT PASS' AND tests_closed = 3 AND tests_failed = 1);

/* 5. QMR recheck: retest of the failed test - the failed one no longer counts */
DECLARE @t4 bigint = NEXT VALUE FOR lab.seq_test_id;
INSERT lab.t_lab_test (test_id, receipt_id, spec_id, retest_of_id, test_origin, create_by) VALUES (@t4, @r, @s2, @t2, 'MANUAL', N'zt');
DELETE @o; INSERT @o EXEC lab.usp_lab_rollup_receipt @r;
INSERT @fail (msg) SELECT CONCAT(N'step 5: ', analysis_status, N' ', tests_total, N' ', tests_failed) FROM @o
WHERE NOT (analysis_status = 'PROCESSING' AND tests_total = 3 AND tests_closed = 2 AND tests_failed = 0);

/* 6. retest passes -> PASS; COA still pending -> not complete */
UPDATE lab.t_lab_test SET judgement = 'PASS' WHERE test_id = @t4;
DELETE @o; INSERT @o EXEC lab.usp_lab_rollup_receipt @r;
INSERT @fail (msg) SELECT CONCAT(N'step 6: ', analysis_status, N'/', coa_status, N'/', results_complete) FROM @o
WHERE NOT (analysis_status = 'PASS' AND coa_status = 'PENDING' AND results_complete = 0);

/* 7. COA: QC passed, QA open -> pending; QA passed -> PASS and complete; QA not pass -> NOT PASS */
INSERT lab.t_lab_document_review (receipt_id, review_type, review_result, create_by) VALUES (@r, 'QC', 'PASS', N'zt'), (@r, 'QA', NULL, N'zt');
DELETE @o; INSERT @o EXEC lab.usp_lab_rollup_receipt @r;
INSERT @fail (msg) SELECT CONCAT(N'step 7a: ', coa_status) FROM @o WHERE coa_status <> 'PENDING';
UPDATE lab.t_lab_document_review SET review_result = 'PASS' WHERE receipt_id = @r AND review_type = 'QA';
DELETE @o; INSERT @o EXEC lab.usp_lab_rollup_receipt @r;
INSERT @fail (msg) SELECT CONCAT(N'step 7b: ', coa_status, N'/', results_complete) FROM @o WHERE NOT (coa_status = 'PASS' AND results_complete = 1);
UPDATE lab.t_lab_document_review SET review_result = 'NOT PASS' WHERE receipt_id = @r AND review_type = 'QA';
DELETE @o; INSERT @o EXEC lab.usp_lab_rollup_receipt @r;
INSERT @fail (msg) SELECT CONCAT(N'step 7c: ', coa_status, N'/', results_complete) FROM @o WHERE NOT (coa_status = 'NOT PASS' AND results_complete = 1);

/* 8. item needs neither analysis nor COA -> N/A, complete; the receipt row holds the same values as the OUTPUT */
UPDATE lab.t_lab_receipt SET requires_analysis = 0, requires_coa = 0 WHERE receipt_id = @r;
DELETE @o; INSERT @o EXEC lab.usp_lab_rollup_receipt @r;
INSERT @fail (msg) SELECT CONCAT(N'step 8: ', analysis_status, N'/', coa_status) FROM @o
WHERE NOT (analysis_status = 'N/A' AND coa_status = 'N/A' AND results_complete = 1);
IF NOT EXISTS (SELECT 1 FROM lab.t_lab_receipt r JOIN @o o ON o.receipt_id = r.receipt_id
               WHERE r.analysis_status = o.analysis_status AND r.coa_status = o.coa_status AND r.tests_total = o.tests_total)
    INSERT @fail (msg) VALUES (N'receipt row differs from the roll-up OUTPUT');

ROLLBACK TRANSACTION;

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'rm/030_rollup: %d violation(s) - see list above', 16, 1, @cnt);
    RETURN;
END
PRINT 'PASS rm/030_rollup';
